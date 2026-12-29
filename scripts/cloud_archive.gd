extends RefCounted
# Both validators use the same declarative allowlist; no arbitrary payload fields.
const Schema=preload("res://scripts/cloud_schema.gd")
const Pet=preload("res://scripts/pet_state.gd")
const MAX_BYTES:=65536

static func numeric(v:Variant) -> bool:
	return (v is int or v is float) and is_finite(float(v))

static func validate_rule(v:Variant,r:Array)->bool:
	match r[0]:
		"null": return v==null
		"bool": return v is bool
		"n": return numeric(v) and v>=r[1] and v<=r[2] and (not r[3] or float(v)==floorf(float(v)))
		"enum":
			for option in r[1]:
				if numeric(option) and numeric(v) and option==v: return true
				if option is String and v is String and option==v: return true
			return false
		"s":
			if not v is String or v.length()>r[1]: return false
			for i in v.length():
				var cp:int=v.unicode_at(i)
				if cp<32 or (cp>=127 and cp<=159): return false
			match r[2]:
				"name": return not v.strip_edges().is_empty()
				"date":
					if v=="": return true
					return matches(v,"^[0-9]{4}-[0-9]{2}-[0-9]{2}$")
				"id": return matches(v,"^[a-z0-9][a-z0-9-]*$")
			return true
		"or":
			for rule in r[1]:
				if validate_rule(v,rule): return true
			return false
		"arr":
			if not v is Array or v.size()<r[1] or v.size()>r[2]: return false
			var seen:Array=[]
			for item in v:
				if not validate_rule(item,r[3]) or (r[4] and item in seen): return false
				if r[4]: seen.append(item)
			return true
		"map":
			if not v is Dictionary or v.size()>r[1].size(): return false
			for key in v:
				if not key in r[1] or not validate_rule(v[key],r[2]): return false
			return true
		"obj":
			if not v is Dictionary: return false
			for key in r[1]:
				if not v.has(key) or not validate_rule(v[key],r[1][key]): return false
			for key in v:
				if not r[1].has(key) and (not r[2].has(key) or not validate_rule(v[key],r[2][key])): return false
			return true
	return false

static func matches(value:String,pattern:String)->bool:
	var regex:=RegEx.new()
	return regex.compile(pattern)==OK and regex.search(value)!=null

static func valid_archive(value:Variant)->bool:
	if not validate_rule(value,Schema.RULE) or (value.pet==null and value.egg==null): return false
	var p:Variant=value.pet
	var e:Variant=value.egg
	if p==null: return not e.legacy
	var pending:bool=not p.pending_legacy.is_empty()
	var loss:bool=not p.pending_loss.is_empty()
	if pending and loss: return false
	if p.born:
		if pending or loss or not p.collection.has(str(int(p.slot_id))) or p.needs[4]<=0: return false
		var current:Dictionary=p.collection[str(int(p.slot_id))]
		for key in current:
			if not p.has(key) or current[key]!=p[key]: return false
		if p.has("habits")!=current.has("habits"): return false
	elif not pending and not loss and p.collection.is_empty() and p.legacy.is_empty(): return false
	if pending and (p.collection.has(str(int(p.pending_legacy.slot))) or p.pending_legacy.species==p.pending_legacy.parent_species): return false
	if not "none" in p.wardrobe or not p.worn in p.wardrobe or not "classic" in p.decor_owned or not p.room_decor in p.decor_owned: return false
	if e!=null:
		if e.legacy!=pending or (pending and e.species!=p.pending_legacy.species): return false
		if p.born:
			for draco in p.collection.values():
				if draco.species==e.species: return false
	return true

static func parse_archive(raw:String)->Dictionary:
	if raw.to_utf8_buffer().size()>MAX_BYTES or raw.is_empty(): return {}
	var value:Variant=JSON.parse_string(raw)
	return value if valid_archive(value) else {}

static func pack(pet:PetState,egg:Variant=null)->String:
	var payload:Variant=null
	if pet.born or not pet.collection.is_empty() or not pet.legacy.is_empty() or not pet.pending_legacy.is_empty() or not pet.pending_loss.is_empty():
		payload=pet.export_snapshot()
	var archive:Dictionary={"format":1,"pet":payload,"egg":egg.duplicate(true) if egg is Dictionary else egg}
	if not valid_archive(archive): return ""
	var raw:=JSON.stringify(archive)
	return raw if raw.to_utf8_buffer().size()<=MAX_BYTES else ""

static func summary(value:Dictionary)->Dictionary:
	if not valid_archive(value): return {}
	var p:Variant=value.pet
	var e:Variant=value.egg
	return {"dracos":0 if p==null else p.collection.size(),"memories":0 if p==null else p.legacy.size(),
		"coins":0 if p==null else int(p.coins),"egg":e!=null,"name":"" if p==null else p.name,
		"growth_seconds":0.0 if p==null else float(p.growth_seconds)}

static func write_exact(path:String,raw:String)->bool:
	# Only newly created, isolated staging paths are passed here.
	var f:=FileAccess.open(path,FileAccess.WRITE)
	if f==null: return false
	f.store_string(raw)
	f.flush()
	f.close()
	return FileAccess.get_file_as_string(path)==raw

static func stage_restore(raw:String,root_dir:String,now:float)->Dictionary:
	# No writes to the player's current save, .egg, or profile pointer. Both
	# files are written and read back in a new directory before being offered.
	var archive:=parse_archive(raw)
	if archive.is_empty() or not root_dir.begins_with("user://") or ".." in root_dir or not is_finite(now): return {}
	var root:=ProjectSettings.globalize_path(root_dir)
	if DirAccess.make_dir_recursive_absolute(root)!=OK: return {}
	var random:=Crypto.new().generate_random_bytes(16).hex_encode()
	if random.length()!=32: return {}
	var directory:=root_dir.trim_suffix("/")+"/restore-"+random
	if DirAccess.make_dir_absolute(ProjectSettings.globalize_path(directory))!=OK: return {}
	var path:=directory+"/dracos.json"
	var ok:=true
	if archive.pet!=null:
		ok=write_exact(path,JSON.stringify(archive.pet))
		if ok:
			var probe:=Pet.new()
			probe.save_path=path
			ok=probe.load_save(now)
	if ok and archive.egg!=null: ok=write_exact(path+".egg",JSON.stringify(archive.egg))
	# Completion marker is written last. Failed stages are never offered.
	if ok: ok=write_exact(directory+"/complete.json",JSON.stringify({"format":1,"digest":raw.sha256_text()}))
	if not ok:
		for file in ["dracos.json","dracos.json.egg","complete.json"]:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(directory+"/"+file))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(directory))
		return {}
	return {"path":path,"summary":summary(archive),"digest":raw.sha256_text()}

const PROFILE_ROOT:="user://encantics-cloud-stages"
const PROFILE_POINTER:="user://encantics-cloud-profile.json"

static func staged_path_ok(path:Variant,root_dir:String)->bool:
	if not path is String or not root_dir.begins_with("user://") or ".." in root_dir: return false
	var prefix:=root_dir.trim_suffix("/")+"/restore-"
	if not path.begins_with(prefix) or not path.ends_with("/dracos.json"): return false
	return matches(path.substr(prefix.length(),path.length()-prefix.length()-"/dracos.json".length()),"^[0-9a-f]{32}$")

static func complete_marker(path:String)->Dictionary:
	var raw:=FileAccess.get_file_as_string(path.get_base_dir()+"/complete.json")
	if raw.length()>256: return {}
	var data:Variant=JSON.parse_string(raw)
	if not data is Dictionary or data.get("format")!=1 or not data.get("digest") is String or not matches(data.digest,"^[0-9a-f]{64}$"): return {}
	return data

static func usable_profile(path:Variant,root_dir:String)->bool:
	if path==Pet.SAVE_PATH: return true
	return staged_path_ok(path,root_dir) and not complete_marker(path).is_empty() and (FileAccess.file_exists(path) or FileAccess.file_exists(path+".egg"))

static func read_pointer(pointer:String,root_dir:String)->Dictionary:
	if not FileAccess.file_exists(pointer): return {"profile":Pet.SAVE_PATH,"previous":Pet.SAVE_PATH}
	var raw:=FileAccess.get_file_as_string(pointer)
	if raw.length()>1024: return {}
	var data:Variant=JSON.parse_string(raw)
	if not data is Dictionary or data.get("format")!=1 or not usable_profile(data.get("profile"),root_dir): return {}
	return data

static func active_profile(pointer:String=PROFILE_POINTER,root_dir:String=PROFILE_ROOT)->String:
	var data:=read_pointer(pointer,root_dir)
	return str(data.get("profile",Pet.SAVE_PATH))

static func write_pointer(pointer:String,profile:String,previous:String)->bool:
	var raw:=JSON.stringify({"format":1,"profile":profile,"previous":previous})
	if not write_exact(pointer+".tmp",raw): return false
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(pointer+".tmp"),ProjectSettings.globalize_path(pointer))==OK

static func activate_stage(raw:String,stage:Dictionary,confirmed:bool,pointer:String=PROFILE_POINTER,root_dir:String=PROFILE_ROOT)->bool:
	# Both files must match the validated archive before the single atomic pointer
	# switch. The previous profile stays on disk; activation is not a merge.
	if not confirmed: return false
	var archive:=parse_archive(raw)
	var path:Variant=stage.get("path")
	if archive.is_empty() or not staged_path_ok(path,root_dir): return false
	var marker:=complete_marker(path)
	if marker.get("digest")!=raw.sha256_text() or stage.get("digest")!=raw.sha256_text(): return false
	for part in ["pet","egg"]:
		var file:String=path if part=="pet" else path+".egg"
		if archive[part]==null:
			if FileAccess.file_exists(file): return false
		elif not FileAccess.file_exists(file) or FileAccess.get_file_as_string(file)!=JSON.stringify(archive[part]): return false
	var old:=read_pointer(pointer,root_dir)
	if old.is_empty() or old.profile==path: return false
	return write_pointer(pointer,path,old.profile)

static func revert_profile(confirmed:bool,pointer:String=PROFILE_POINTER,root_dir:String=PROFILE_ROOT)->bool:
	# Reversible profile selection; no save file is deleted.
	if not confirmed: return false
	var old:=read_pointer(pointer,root_dir)
	if old.is_empty() or not usable_profile(old.get("previous"),root_dir) or old.profile==old.previous: return false
	return write_pointer(pointer,old.previous,old.profile)
