extends RefCounted
# Original nonmusical Foley: seeded, filtered noise transients, not a beep.
static var cache:Dictionary={}
static func sound(kind:String,food:String,variation:int)->AudioStreamWAV:
	var soft:=food in ["spring_berry","cloud_peach","moon_berry","gold_honey"]
	var key:="%s:%s:%d"%[kind,food,variation%4]
	if cache.has(key): return cache[key]
	var rate:=22050
	var duration:float={"bite":.19,"chew":.11,"sip":.24,"swallow":.19,"refuse":.14,"scrub":.19,"rinse":.35,"rustle":.14}.get(kind,.14)
	var data:=PackedByteArray()
	data.resize(roundi(rate*duration)*2)
	var rng:=RandomNumberGenerator.new()
	rng.seed=abs(hash(key))+7
	var low:=0.0
	var slow:=0.0
	var previous:=0.0
	for i in range(data.size()/2):
		var t:=float(i)/rate
		var n:=rng.randf_range(-1.0,1.0)
		low=lerpf(low,n,.12)
		slow=lerpf(slow,n,.035)
		var high:=n-previous
		previous=n
		var envelope:=0.0
		var value:=0.0
		match kind:
			"bite":
				for hit in [0.006,.034,.067,.106]:
					if t>=hit:
						envelope+=exp(-(t-hit)*(65.0 if soft else 96.0))
				value=(low*.78+high*(.10 if soft else .48))*envelope*.55
			"chew":
				envelope=sin(PI*clampf(t/duration,0,1))*exp(-t*12.0)
				value=(low*.8+slow*.6+high*.035)*envelope*.58
			"sip":
				envelope=sin(PI*clampf(t/duration,0,1))
				value=(low*.55+slow*1.5)*envelope*(.65+.35*sin(TAU*t*23.0))
			"scrub":
				envelope=sin(PI*clampf(t/duration,0,1))
				value=(low*.29+high*.12)*envelope*(.55+.45*sin(TAU*t*28.0))
			"rinse":
				envelope=sin(PI*clampf(t/duration,0,1))
				value=(low*.30+slow*.75+high*.06)*envelope*(.7+.3*sin(TAU*t*17.0))
			"rustle":
				envelope=sin(PI*clampf(t/duration,0,1))*exp(-t*3)
				value=(low*.22+high*.10)*envelope
			"swallow":
				envelope=sin(PI*clampf(t/duration,0,1))*exp(-t*7.0)
				value=(slow*1.7+low*.28)*envelope
			_:
				envelope=sin(PI*clampf(t/duration,0,1))
				value=low*envelope*.25
		var fade:=minf(1.0,t/.004)*minf(1.0,(duration-t)/.018)
		data.encode_s16(i*2,roundi(clampf(value*fade,-1,1)*28000))
	var wav:=AudioStreamWAV.new()
	wav.format=AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate=rate
	wav.data=data
	if cache.size()>=128: cache.clear()
	cache[key]=wav
	return wav
