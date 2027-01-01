extends RefCounted
# Meal/care Foley from real CC0 recordings (eating crunches, creature eat,
# water/splash/slime, paper — see docs/SONS-FONTES-E-LICENCAS.md), reshaped
# per food (soft foods darker/slower) and variation. No filtered-noise synth.
const RATE := 22050
const CLIPS := {
	"bite_crunch":preload("res://assets/meal/bite_crunch.wav"),
	"bite_crunch2":preload("res://assets/meal/bite_crunch2.wav"),
	"bite_soft":preload("res://assets/meal/bite_soft.wav"),
	"chew":preload("res://assets/meal/chew.wav"),
	"chew_wet":preload("res://assets/meal/chew_wet.wav"),
	"sip":preload("res://assets/meal/sip.wav"),
	"swallow":preload("res://assets/meal/swallow.wav"),
	"scrub":preload("res://assets/meal/scrub.wav"),
	"rinse":preload("res://assets/meal/rinse.wav"),
	"rustle":preload("res://assets/meal/rustle.wav"),
}
static var cache:Dictionary={}
static var pcm_cache:Dictionary={}

static func _pcm(clip:String)->PackedFloat32Array:
	if pcm_cache.has(clip): return pcm_cache[clip]
	var wav:AudioStreamWAV=CLIPS[clip]
	var out:=PackedFloat32Array()
	out.resize(wav.data.size()/2)
	for i in range(out.size()):
		out[i]=float(wav.data.decode_s16(i*2))/32768.0
	pcm_cache[clip]=out
	return out

static func sound(kind:String,food:String,variation:int)->AudioStreamWAV:
	var soft:=food in ["spring_berry","cloud_peach","moon_berry","gold_honey"]
	var key:="%s:%s:%d"%[kind,food,posmod(variation,4)]
	if cache.has(key): return cache[key]
	var clip:="rustle"
	var base_pitch:=1.0
	match kind:
		"bite": clip="bite_soft" if soft else ("bite_crunch" if posmod(variation,2)==0 else "bite_crunch2")
		"chew": clip="chew_wet" if soft else "chew"
		"sip": clip="sip"
		"swallow": clip="swallow"
		"scrub": clip="scrub"
		"rinse": clip="rinse"
		"rustle": clip="rustle"
		"refuse": clip="bite_soft"; base_pitch=.82
	var ratio:float=base_pitch*[1.0,1.06,.94,1.1][posmod(variation,4)]*(.92 if soft and kind in ["bite","chew"] else 1.0)
	var src:=_pcm(clip)
	var count:=maxi(16,int(float(src.size())/ratio))
	# Soft foods lose the crunchy top end; hard foods keep it.
	var k:=.42 if soft and kind in ["bite","chew"] else .92
	var lp:=0.0
	var peak:=0.001
	var mixed:=PackedFloat32Array()
	mixed.resize(count)
	for i in range(count):
		var pos:=float(i)*ratio
		var i0:=mini(int(pos),src.size()-1)
		var i1:=mini(i0+1,src.size()-1)
		var frac:=pos-float(i0)
		var x:=src[i0]*(1.0-frac)+src[i1]*frac
		lp+=k*(x-lp)
		var y:=lp*.65+x*.35 if k<.9 else x
		mixed[i]=y
		peak=maxf(peak,absf(y))
	var scale:=.86/peak
	var data:=PackedByteArray()
	data.resize(count*2)
	for i in range(count):
		var env:=minf(1.0,float(i)/70.0)*minf(1.0,float(count-1-i)/420.0)
		data.encode_s16(i*2,int(clampf(mixed[i]*scale*env,-1,1)*32767.0))
	var wav:=AudioStreamWAV.new()
	wav.format=AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate=RATE
	wav.data=data
	if cache.size()>=128: cache.clear()
	cache[key]=wav
	return wav
