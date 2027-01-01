extends RefCounted
class_name DracoVoice
# Felidraco voice built from real CC0 recordings (creature cute/grunt/burble,
# cat chirp/meow/purr, yawn — see docs/SONS-FONTES-E-LICENCAS.md), sequenced
# as syllables and reshaped per species/stage/emotion with pitch, a formant-
# style EQ tilt and breath/purr layers. No sine beeps: the rhythm-game notes
# are a recorded gem/bell clip pitched to the note.
const RATE := 22050
const Personality=preload("res://scripts/draco_personality.gd")
const CLIPS := {
	"cute1":preload("res://assets/voice/cute1.wav"),"cute2":preload("res://assets/voice/cute2.wav"),
	"cute3":preload("res://assets/voice/cute3.wav"),"cute4":preload("res://assets/voice/cute4.wav"),
	"cute5":preload("res://assets/voice/cute5.wav"),"cute6":preload("res://assets/voice/cute6.wav"),
	"chirp":preload("res://assets/voice/chirp.wav"),"meow":preload("res://assets/voice/meow.wav"),
	"grunt1":preload("res://assets/voice/grunt1.wav"),"grunt2":preload("res://assets/voice/grunt2.wav"),
	"huff":preload("res://assets/voice/huff.wav"),"ooh":preload("res://assets/voice/ooh.wav"),
	"burble":preload("res://assets/voice/burble.wav"),"breath":preload("res://assets/voice/breath.wav"),
	"snore":preload("res://assets/voice/snore.wav"),"purr":preload("res://assets/voice/purr.wav"),
	"yawn":preload("res://assets/voice/yawn.wav"),"cough":preload("res://assets/voice/cough.wav"),
	"hurt":preload("res://assets/voice/hurt.wav"),"eat":preload("res://assets/voice/eat.wav"),
	"misc":preload("res://assets/voice/misc.wav"),"weird":preload("res://assets/voice/weird.wav"),
	"note":preload("res://assets/voice/note.wav"),
}
# Syllables: [clip, pitch, gap_after_seconds, gain, max_seconds]
const PHRASES := {
	"hungry":[["grunt1",1.13,.06,.95,0],["cute4",1.0,0,.8,0]],
	"huff":[["huff",1.0,.05,1,0],["grunt1",.9,0,.85,0]],
	"full":[["burble",.92,.05,.9,.55],["ooh",.9,0,.8,0]],
	"taste_bad":[["weird",1.0,.05,1,0],["huff",.95,0,.9,0]],
	"call_soft":[["chirp",1.0,.07,.85,0],["cute2",.98,0,.8,0]],
	"wobble":[["cute5",1.12,.05,.95,0],["cute1",.9,0,.9,0]],
	"fall":[["hurt",1.18,.04,1,0],["grunt1",.95,0,.8,0]],
	"dizzy":[["burble",1.06,.05,.9,.6],["cute6",.92,0,.85,0]],
	"rise":[["grunt1",1.0,.06,.85,0],["cute4",1.06,0,.85,0]],
	"happy":[["chirp",1.06,.05,.95,0],["cute1",1.09,0,.95,0]],
	"yawn":[["yawn",1.0,.04,.95,0],["breath",.92,.03,.55,0],["ooh",.85,0,.55,0]],
	"satisfied":[["ooh",.92,.05,.85,0],["purr",1.0,0,.6,.95]],
	"cuddle":[["purr",1.0,.03,.75,1.15],["cute4",.96,0,.55,0]],
	"laugh":[["cute3",1.27,.035,1,0],["cute1",1.32,.035,1,0],["cute5",1.36,.04,1,0],["chirp",1.22,0,.9,0]],
	"angry":[["grunt2",.92,.04,1,0],["grunt1",.88,.04,.95,0],["huff",1.0,0,.9,0]],
	"sick":[["cough",.95,.07,.9,0],["cute6",.82,0,.8,0]],
	"cry":[["hurt",1.09,.06,.95,0],["cute6",.9,.05,.8,0],["hurt",.95,0,.7,0]],
	"tired":[["yawn",.92,.05,.9,0],["ooh",.85,0,.7,0]],
	"sleep":[["snore",.9,.05,.7,0],["purr",.96,0,.55,1.25]],
	"attention":[["chirp",1.13,.05,1,0],["cute3",1.1,.05,.95,0],["chirp",1.19,0,.95,0]],
	"eat":[["eat",1.0,.04,.9,0],["burble",.96,0,.8,.5]],
	"jump":[["cute3",1.32,0,1,0]],
	"win":[["chirp",1.16,.04,1,0],["cute1",1.21,.04,1,0],["cute3",1.29,0,1,0]],
	"miss":[["cute4",.82,0,.9,0]],
	"curious":[["misc",1.06,.05,.9,0],["chirp",.98,0,.8,0]],
	"wake":[["yawn",1.06,.04,.85,0],["chirp",1.06,0,.9,0]],
	"purr":[["purr",1.0,0,.85,1.7]],
	"bath":[["burble",1.12,.04,.9,.5],["chirp",1.11,.04,.9,0],["cute5",1.06,0,.85,0]],
	"relief":[["breath",1.0,.04,.6,0],["ooh",1.0,.04,.85,0],["cute4",1.0,0,.75,0]],
	"magic":[["misc",1.22,.04,.9,0],["burble",1.16,0,.85,.55]],
}
const CUTE_ROTATION := ["cute1","cute2","cute3","cute4","cute5","cute6"]
# Per-species timbre: [lowpass_amount, brightness, warmth_drive]
const TIMBRE := [[.30,.55,.22],[.55,.32,.05],[.45,.42,.08],[.16,.78,.02],[.22,.70,.10],[.62,.26,.12]]
static var cache: Dictionary = {}
static var pcm_cache: Dictionary = {}

static func _pcm(clip:String)->PackedFloat32Array:
	if pcm_cache.has(clip): return pcm_cache[clip]
	var wav:AudioStreamWAV=CLIPS[clip]
	var out:=PackedFloat32Array()
	out.resize(wav.data.size()/2)
	for i in range(out.size()):
		out[i]=float(wav.data.decode_s16(i*2))/32768.0
	pcm_cache[clip]=out
	return out

static func voice(kind:String,species:int,stage:int=1,variant:int=0)->AudioStreamWAV:
	species=clampi(species,0,5)
	stage=clampi(stage,0,4)
	var is_note:=kind.begins_with("note_")
	if not is_note and not PHRASES.has(kind): kind="happy"
	variant=0 if is_note else clampi(variant,0,2)
	var key:=kind+":"+str(species)+":"+str(stage)+":"+str(variant)
	if cache.has(key): return cache[key]
	var character:Array=Personality.profile(species).voice
	var stage_pitch:float=[1.22,1.02,.95,.86,.74][stage]
	var base_pitch:float
	var syllables:Array
	if is_note:
		var ratio:float=[1.0,1.2599,1.4983,2.0][clampi(int(kind.substr(5)),0,3)]
		base_pitch=.92*[1.00,1.12,1.20,1.32,1.16,.88][species]*stage_pitch
		syllables=[["note",ratio,0,.95,0]]
	else:
		base_pitch=float(character[0])*stage_pitch*[1.0,1.045,.955][variant]
		syllables=PHRASES[kind]
	var pace:float=float(character[1])*[.92,1.0,1.05,1.12,1.25][stage]
	var mixed:=PackedFloat32Array()
	for s in syllables:
		var clip_name:String=s[0]
		if variant>0 and clip_name in CUTE_ROTATION:
			clip_name=CUTE_ROTATION[(CUTE_ROTATION.find(clip_name)+variant)%CUTE_ROTATION.size()]
		var src:=_pcm(clip_name)
		var ratio:float=base_pitch*float(s[1])
		var count:=maxi(16,int(float(src.size())/ratio))
		var max_seconds:float=float(s[4])
		if max_seconds>0: count=mini(count,int(max_seconds*pace*RATE))
		elif clip_name not in ["yawn","purr","snore","breath","ooh"]:
			# One recorded take per syllable, trimmed to a creature-sized call.
			count=mini(count,int(.38*RATE))
		var start:=mixed.size()
		mixed.resize(start+count+int(float(s[2])*pace*RATE))
		var gain:float=float(s[3])
		for i in range(count):
			var pos:=float(i)*ratio
			var i0:=mini(int(pos),src.size()-1)
			var i1:=mini(i0+1,src.size()-1)
			var frac:=pos-float(i0)
			var u:=float(i)/float(count)
			var env:=minf(1.0,u*22.0)*minf(1.0,(1.0-u)*14.0+.12)
			mixed[start+i]+=(src[i0]*(1.0-frac)+src[i1]*frac)*gain*env
	# Species formant-style EQ: one-pole lowpass mixed back with the dry take,
	# plus a resonant band (lowpass difference) and gentle warmth saturation.
	var timbre:Array=TIMBRE[species]
	var lp_amount:float=float(timbre[0])
	var brightness:float=float(timbre[1])
	var drive:float=float(timbre[2])
	var k:=clampf(1.0-lp_amount*.82,.08,1.0)
	var lp:=0.0
	var lp2:=0.0
	var peak:=0.001
	for i in range(mixed.size()):
		var x:=mixed[i]
		lp+=k*(x-lp)
		lp2+=k*.28*(lp-lp2)
		var y:=lp*(1.0-brightness)+x*brightness+(lp-lp2)*.55
		if drive>0.01: y=tanh(y*(1.0+drive*1.6))/(1.0+drive*.55)
		mixed[i]=y
		peak=maxf(peak,absf(y))
	var scale:=.84/peak
	var samples:=PackedByteArray()
	samples.resize(mixed.size()*2)
	for i in range(mixed.size()):
		var env:=minf(1.0,float(i)/90.0)*minf(1.0,float(mixed.size()-1-i)/650.0)
		samples.encode_s16(i*2,int(clampf(mixed[i]*scale*env,-1,1)*32767.0))
	var stream:=AudioStreamWAV.new()
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate=RATE
	stream.data=samples
	if cache.size()>=96: cache.erase(cache.keys()[0])
	cache[key]=stream
	return stream

# Original recorded creature Foley, with element/age-specific playback rate.
# Musical note generation remains independent of the creature samples.
const SAMPLE_IDS:={"hatch":"hatch","hungry":"hungry","cry":"hungry","angry":"angry","huff":"angry","dizzy":"dizzy","fall":"dizzy","wobble":"dizzy","yawn":"yawn","tired":"yawn","happy":"happy","laugh":"happy","attention":"happy","curious":"hatch"}
static func creature_sample(kind:String,species:int,stage:int,variant:int)->AudioStreamWAV:
	if not SAMPLE_IDS.has(kind):return null
	var key:="sample:%s:%d:%d:%d"%[kind,species,stage,variant]
	if cache.has(key):return cache[key]
	var path:="res://assets/foley/draco/"+str(SAMPLE_IDS[kind])+".wav"
	if not ResourceLoader.exists(path):return null
	var original:AudioStreamWAV=load(path)
	var stream:AudioStreamWAV=original.duplicate()
	var ratio:float=[1.01,1.12,.90,1.18,1.07,.82][clampi(species,0,5)]*[1.11,1.0,.95,.88,.78][clampi(stage,0,4)]*[.97,1.0,1.04][clampi(variant,0,2)]
	stream.mix_rate=roundi(original.mix_rate*ratio)
	cache[key]=stream
	return stream
