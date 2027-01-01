extends RefCounted
class_name DracoVoice
# Original synthesized character vocalizations. Each syllable has independent
# pitch, formants, envelope and vibrato; no recorded voices or external assets.
const RATE := 22050
const Personality=preload("res://scripts/draco_personality.gd")
const PHRASES := {
	"hungry":[[315,454,.19],[460,325,.23]],
	"huff":[[295,175,.23],[240,185,.12]],
	"full":[[335,225,.23]],
	"taste_bad":[[440,265,.17],[245,180,.22]],
	"call_soft":[[380,570,.19],[510,365,.24]],
	"wobble":[[620,450,.12],[480,710,.16]],
	"fall":[[810,270,.20]],
	"dizzy":[[360,510,.17],[515,335,.22]],
	"rise":[[250,420,.23],[420,490,.12]],
	"happy":[[520,760,.14],[720,950,.16]],
	"yawn":[[290,540,.46],[510,180,.52]],
	"satisfied":[[330,410,.15],[380,210,.36]],
	"cuddle":[[430,550,.18],[540,420,.25]],
	"laugh":[[680,470,.12],[760,510,.12],[810,560,.13],[690,440,.16]],
	"angry":[[340,190,.28],[260,170,.19]],
	"sick":[[325,210,.35],[290,170,.42]],
	"cry":[[520,780,.20],[830,460,.34],[520,340,.27]],
	"tired":[[390,310,.38],[310,180,.32]],
	"sleep":[[180,125,.42],[135,190,.35]],
	"attention":[[650,1000,.22],[950,690,.28],[690,980,.20]],
	"eat":[[320,510,.10],[340,540,.10],[430,620,.15]],
	"jump":[[420,890,.18]],
	"win":[[500,700,.12],[700,900,.12],[880,1200,.18]],
	"miss":[[470,240,.18]],
	"curious":[[405,665,.17],[525,710,.12]],
	"wake":[[280,420,.25],[465,620,.18]],
	"purr":[[255,295,.35],[310,265,.27]],
	"bath":[[460,720,.11],[600,490,.16],[560,670,.13]],
	"relief":[[350,540,.27],[490,420,.25]],
	"magic":[[430,705,.14],[630,845,.21]],
	"note_0":[[440,440,.23]],"note_1":[[554,554,.23]],"note_2":[[659,659,.23]],"note_3":[[880,880,.23]],
}
static var cache: Dictionary = {}

static func voice(kind:String,species:int,stage:int=1,variant:int=0)->AudioStreamWAV:
	species=clampi(species,0,5)
	stage=clampi(stage,0,4)
	if not PHRASES.has(kind): kind="happy"
	var is_note:=kind.begins_with("note_")
	variant=0 if is_note else clampi(variant,0,2)
	var key:=kind+":"+str(species)+":"+str(stage)+":"+str(variant)
	if cache.has(key): return cache[key]
	var notes:Array=PHRASES[kind]
	# Keep the existing minigame note timing and pitch. Creature speech is
	# non-musical PCM: element changes timbre, syllable spacing and flutter.
	var character:Array=Personality.profile(species).voice
	var pitch:float=float(character[0])*[1.20,1.0,.94,.84,.72][stage]
	var pace:float=float(character[1])*[.90,1.0,1.04,1.11,1.24][stage]
	if is_note:
		pitch=[1.00,1.12,1.20,1.32,1.16,.88][species]*[1.20,1.0,.94,.84,.72][stage]
		pace=1
	var samples:=PackedByteArray()
	for note in notes:
		var duration:float=float(note[2])*pace*(1 if is_note else [.98,1.05,1.0][variant])
		var count:=maxi(1,int(duration*RATE))
		var gap:=int((.035 if is_note else .023+.018*pace+.008*variant)*RATE)
		var start:=samples.size()
		samples.resize(start+(count+gap)*2)
		var phase:=0.0
		var airy:=0.0
		for i in range(count):
			var u:=float(i)/count
			var tt:=float(i)/RATE
			var flutter:=.053 if is_note else float(character[5])
			var speed:=7.0 if is_note else float(character[4])
			var shape:=smoothstep(0,1,u)
			if not is_note:
				shape=clampf(shape+sin(u*PI)*(.06 if variant==1 else -.04 if variant==2 else 0.0),0,1)
			var freq:=lerpf(float(note[0]),float(note[1]),shape)*pitch*(1+flutter*sin(TAU*speed*tt))
			phase+=TAU*freq/RATE
			var env:=minf(1,u*15)*pow(1-u,.65)
			if is_note:
				var value:=sin(phase)*.59+sin(phase*2)*.20+sin(phase*3)*.10+sin(phase*.49)*.055
				samples.encode_s16(start+i*2,int(clampf(value*env,-1,1)*14000))
				continue
			var second:float=float(character[2])
			var third:float=float(character[3])
			var rough:=.17 if kind in ["angry","huff","taste_bad"] else .045 if species!=5 else .075
			var tremolo:=.80+.20*sin(TAU*(11.0+speed*.6)*tt) if kind in ["cry","sleep","laugh","purr"] else 1.0
			var breathiness:=.035*sin(phase*4.27+sin(tt*37.0)) if species in [1,3] else .012*sin(phase*5.13)
			var signal_value:=sin(phase)*.57+sin(phase*2)*second+sin(phase*3)*third+sin(phase*.49)*rough+breathiness
			var emphasis:=.72 if kind in ["sleep","purr","curious","call_soft","full"] else .91 if kind in ["tired","sick"] else 1.0
			if kind in ["yawn","satisfied"]:
				# Filtered breath, an airy opening and a falling voiced exhale.
				# Deterministic original non-musical Foley, with elemental timbre.
				var noise:=fposmod(sin(float(i)*12.9898+float(species)*7.31+float(variant)*31.7)*43758.5453,1.0)*2.0-1.0
				airy=lerpf(airy,noise,.19)
				var breath_mix:=.34+.26*sin(PI*u) if kind=="yawn" else .19+.26*u
				signal_value=signal_value*(1.0-breath_mix)+airy*breath_mix*1.45
				env=sin(PI*u)*pow(1.0-u,.26)
				emphasis=.86
			samples.encode_s16(start+i*2,int(clampf(signal_value*env*tremolo,-1,1)*14000*emphasis))
	var stream:=AudioStreamWAV.new()
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate=RATE
	stream.data=samples
	# Limit temporary audio cache on older phones; regenerating is deterministic.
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
