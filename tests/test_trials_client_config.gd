extends SceneTree
# Endpoint das Arenas: WSS publico ou loopback de teste; ws:// publico nunca.
const Client=preload("res://scripts/dragon_trials_client.gd")
var fails:=0
func _initialize()->void:call_deferred("run")
func check(ok:bool,label:String)->void:
	if ok:print("PASS: "+label)
	else:fails+=1;printerr("FAIL: "+label)
func run()->void:
	var c=Client.new();root.add_child(c)
	c.endpoint="";check(not c.configured(),"empty endpoint stays offline (shipped default)")
	c.endpoint="wss://arenas.example.com";check(c.configured(),"public WSS endpoint enables online")
	c.endpoint="ws://arenas.example.com:8791";check(not c.configured(),"public ws without TLS is rejected")
	c.endpoint="ws://127.0.0.1:8791";check(c.configured(),"loopback ws enables local test")
	c.endpoint="ws://localhost:8791";check(c.configured(),"localhost ws enables local test")
	c.endpoint="ws://192.168.0.10:8791";check(c.configured(),"private LAN ws enables same-Wi-Fi test build")
	c.endpoint="ws://203.0.113.10:8791";check(not c.configured(),"public IP ws without TLS is rejected")
	print("TRIALS CLIENT CONFIG: %d failures"%fails);quit(1 if fails else 0)
