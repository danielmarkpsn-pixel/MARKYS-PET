extends RefCounted
# Ponte de compartilhamento do Encantics.
#
# Folha nativa (Android share sheet) exige um plugin Godot: o motor nao tem
# API de ACTION_SEND. O plugin-fonte fica em android_plugin/EncanticsShare
# (Java + FileProvider + export plugin) e registra o singleton
# "EncanticsShare" com shareFile(path, mime, text, title) -> bool.
# Sem o plugin compilado no APK, esta ponte NAO finge: salva o arquivo em
# user://compartilhar/, copia a legenda e devolve method="saved" para a
# interface avisar com honestidade. Nada aqui usa rede ou servidor; o
# arquivo so sai do aparelho pelo aplicativo que a pessoa escolher na
# folha do sistema, depois do toque explicito e da confirmacao.
const SINGLETON := "EncanticsShare"
const SHARE_DIR := "user://compartilhar"

func native_available() -> bool:
	if not Engine.has_singleton(SINGLETON):
		return false
	var plugin: Object = Engine.get_singleton(SINGLETON)
	return plugin != null and plugin.has_method("shareFile")

# Nome de arquivo seguro: sem caminho, sem acento, sem dado pessoal.
static func safe_filename(raw: String, extension: String) -> String:
	var base := raw.get_file().get_basename().to_lower()
	for pair in [["á","a"],["à","a"],["â","a"],["ã","a"],["é","e"],["ê","e"],["í","i"],["ó","o"],["ô","o"],["õ","o"],["ú","u"],["ç","c"]]:
		base = base.replace(pair[0], pair[1])
	var out := ""
	for i in range(base.length()):
		var c := base[i]
		if (c >= "a" and c <= "z") or (c >= "0" and c <= "9") or c == "-" or c == "_":
			out += c
		elif c == " ":
			out += "-"
	while out.contains("--"):
		out = out.replace("--", "-")
	out = out.trim_prefix("-").trim_suffix("-")
	if out.is_empty():
		out = "encantics"
	return out.left(60) + "." + extension.trim_prefix(".")

static func ensure_share_dir() -> bool:
	if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(SHARE_DIR)):
		return true
	return DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SHARE_DIR)) == OK

# Salva a imagem do cartao; devolve o caminho user:// ou "" em falha.
func save_image(image: Image, filename: String) -> String:
	if image == null or image.is_empty() or not ensure_share_dir():
		return ""
	var path := SHARE_DIR + "/" + safe_filename(filename, "png")
	return path if image.save_png(path) == OK else ""

# Exporta o clipe do Eco (ja com a voz de fantasia) como WAV.
func save_wav(clip: AudioStreamWAV, filename: String) -> String:
	if clip == null or clip.data.is_empty() or not ensure_share_dir():
		return ""
	var path := SHARE_DIR + "/" + safe_filename(filename, "wav")
	return path if clip.save_to_wav(path) == OK else ""

# Compartilha um arquivo ja salvo. Retorna
# {ok, method: "native"|"saved"|"error", message}.
# No fallback a legenda vai para a area de transferencia para colar junto.
func share_file(path: String, mime: String, caption: String, title: String) -> Dictionary:
	if path.is_empty() or not FileAccess.file_exists(path):
		return {"ok": false, "method": "error", "message": "Não consegui preparar o arquivo."}
	if native_available():
		var plugin: Object = Engine.get_singleton(SINGLETON)
		var absolute := ProjectSettings.globalize_path(path)
		if bool(plugin.call("shareFile", absolute, mime, caption, title)):
			return {"ok": true, "method": "native", "message": "Escolha para onde enviar."}
		# Plugin presente mas recusou (ex.: sem aplicativo compativel):
		# cai para o fallback salvo, sem esconder o arquivo gerado.
	if DisplayServer.get_name() != "headless" and not caption.is_empty():
		DisplayServer.clipboard_set(caption)
	return {"ok": true, "method": "saved",
		"message": "Arquivo salvo no aparelho e legenda copiada."}
