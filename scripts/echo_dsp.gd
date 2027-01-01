extends RefCounted
# Offline, bounded PCM processing. Original character effects; no AI service,
# files, recordings in saves, or third-party voice models.
const MAX_SECONDS:=30.0
const RATE:=24000
const STYLES:=["draco","fairy","robot"]
const STYLE_NAMES:=["Felidraco","Fadinha","Robozinho"]
const ELEMENT_LABELS:=["Fagulha vibrante","Bolhinhas suaves","Pio da floresta","Assobio das nuvens","Sininho luminoso","Ressonância lunar"]

static func profile(species:int,stage:int,style:String)->Dictionary:
	var i:=clampi(species,0,5)
	var age:float=[1.09,1.04,1.0,.95,.89][clampi(stage,0,4)]
	var pitch:float=[1.30,1.17,1.43,1.52,1.37,.84][i]*age
	var wobble:float=[.038,.030,.042,.056,.024,.027][i]
	var buzz:float=[.13,.07,.04,.05,.03,.17][i]
	var echo:float=[.08,.15,.08,.13,.10,.20][i]
	match style:
		"fairy": pitch=1.63*age+(i-2)*.023; wobble=.026; buzz=.035; echo=.14
		"robot": pitch=(.89+.055*i)*age; wobble=.012; buzz=.47; echo=.10
	return {"pitch":pitch,"wobble":wobble,"buzz":buzz,"echo":echo,"vibrato":5.2+i*.6,"carrier":55.0+i*13.0,"delay":.055+i*.011}

static func render(source:PackedFloat32Array,rate:int,species:int,stage:int,style:String="draco")->AudioStreamWAV:
	if rate<8000 or rate>192000 or source.size()<rate*.20 or not style in STYLES: return null
	var n:=mini(source.size(),floori(rate*MAX_SECONDS))
	# Filter DC and high frequencies before resampling. Trim leading/trailing silence.
	var clean:=PackedFloat32Array()
	clean.resize(n)
	var dc:=0.0
	var lp:=0.0
	var alpha:=1.0-exp(-TAU*minf(7400.0,RATE*.31)/rate)
	var dc_alpha:=1.0-exp(-TAU*45.0/rate)
	var peak:=0.0
	var squares:=0.0
	for i in range(n):
		var x:float=source[i] if is_finite(source[i]) else 0.0
		x=clampf(x,-1,1)
		dc+=(x-dc)*dc_alpha
		lp+=(x-dc-lp)*alpha
		clean[i]=lp
		peak=maxf(peak,absf(lp))
		squares+=lp*lp
	# Refuse muted or essentially empty inputs, rather than amplify noise.
	if peak<.012 or sqrt(squares/maxi(1,n))<.0018: return null
	var threshold:=maxf(.006,peak*.055)
	var first:=0
	var last:=n-1
	while first<n and absf(clean[first])<threshold: first+=1
	while last>first and absf(clean[last])<threshold: last-=1
	first=maxi(0,first-int(rate*.045))
	last=mini(n-1,last+int(rate*.075))
	if last-first<rate*.14: return null
	var p:=profile(species,stage,style)
	var increment:float=float(rate)/RATE*float(p.pitch)
	var output_size:=mini(ceili((last-first+1)/(increment*(1.0-float(p.wobble))))+int(RATE*.18),RATE*60)
	var dry:=PackedFloat32Array()
	dry.resize(output_size)
	var cursor:=float(first)
	var delay:=roundi(RATE*float(p.delay))
	var gain:=minf(5.0,.74/peak)
	var written:=0
	while cursor<float(last) and written<output_size-delay:
		var i:=floori(cursor)
		var f:=cursor-i
		var v:=lerpf(clean[i],clean[mini(i+1,last)],f)*gain
		var t:=float(written)/RATE
		var modulator:=sin(TAU*float(p.carrier)*t)
		var voice:=v*(1-float(p.buzz))+v*modulator*float(p.buzz)
		# Smooth small saturation avoids sharp digital clipping.
		dry[written]=tanh(voice*1.10)*.92
		cursor+=increment*(1+float(p.wobble)*sin(TAU*float(p.vibrato)*t))
		written+=1
	if written<RATE*.08: return null
	var length:=mini(output_size,written+delay)
	var bytes:=PackedByteArray()
	bytes.resize(length*2)
	for i in range(length):
		var v:float=dry[i] if i<written else 0.0
		if i>=delay and i-delay<written: v+=dry[i-delay]*float(p.echo)
		var envelope:=minf(1.0,minf(float(i)/(RATE*.008),float(length-1-i)/(RATE*.018)))
		bytes.encode_s16(i*2,roundi(clampf(v*envelope,-.88,.88)*32767.0))
	var wav:=AudioStreamWAV.new()
	wav.format=AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate=RATE
	wav.stereo=false
	wav.data=bytes
	return wav

static func level_at(wav:AudioStreamWAV,position:float)->float:
	if wav==null or not is_finite(position): return 0
	# Used for expressive poses and waveform only, never for recognition.
	var bytes:=wav.data
	var start:=clampi(int(position*wav.mix_rate),0,bytes.size()/2)
	var end:=mini(bytes.size()/2,start+480)
	var energy:=0.0
	for i in range(start,end,4):
		var v:=float(bytes.decode_s16(i*2))/32768.0
		energy+=v*v
	return clampf(sqrt(energy/maxf(1,(end-start)/4.0))*3,0,1)
