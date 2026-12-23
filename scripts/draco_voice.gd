extends RefCounted
class_name DracoVoice
# Original synthesized character vocalizations. Each syllable has independent
# pitch, formants, envelope and vibrato; no recorded voices or external assets.
const RATE := 22050
const PHRASES := {
	"happy":[[520,760,.14],[720,950,.16]],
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
	"note_0":[[440,440,.23]],"note_1":[[554,554,.23]],"note_2":[[659,659,.23]],"note_3":[[880,880,.23]],
}
static var cache: Dictionary = {}

static func voice(kind: String, species: int, stage:int=1) -> AudioStreamWAV:
	var key: String = kind+":"+str(species)+":"+str(stage)
	if cache.has(key): return cache[key]
	var notes: Array = PHRASES.get(kind,PHRASES["happy"])
	var pitch: float = [1.00,1.12,1.20,1.32,1.16,.88][clampi(species,0,5)] * [1.20,1.0,.94,.84,.72][clampi(stage,0,4)]
	var samples := PackedByteArray()
	for note in notes:
		var duration:float=note[2]
		var count:=int(duration*RATE)
		var gap:=int(.035*RATE)
		var start:=samples.size()
		samples.resize(start+(count+gap)*2)
		var phase:=0.0
		for i in range(count):
			var u:=float(i)/count
			var tt:=float(i)/RATE
			var freq:=lerpf(float(note[0]),float(note[1]),smoothstep(0,1,u))*pitch*(1+.053*sin(TAU*7*tt))
			phase+=TAU*freq/RATE
			var env:=minf(1,u*15)*pow(1-u,.65)
			var rough:=.22 if kind=="angry" else .055
			var signal_value:=sin(phase)*.59+sin(phase*2)*.20+sin(phase*3)*.10+sin(phase*.49)*rough
			var tremolo:=.80+.20*sin(TAU*17*tt) if kind in ["cry","sleep","laugh"] else 1.0
			samples.encode_s16(start+i*2,int(clampf(signal_value*env*tremolo,-1,1)*14000))
	var stream:=AudioStreamWAV.new()
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate=RATE
	stream.data=samples
	cache[key]=stream
	return stream
