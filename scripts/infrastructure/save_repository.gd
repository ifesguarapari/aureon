class_name SaveRepository
extends Node
## IndexedDB na Web; arquivo atômico no desktop. Sem serviços de rede.

signal loaded(payload: Variant, error: String)
signal saved(ok: bool, error: String)

const SAVE_PATH := "user://aureon-save.json"
const WEB_STORAGE := """
(() => {
  const ready = new Promise((resolve, reject) => {
    let request;
    try { request = indexedDB.open('aureon-local', 1); }
    catch (error) { reject(error); return; }
    const timer = setTimeout(() => reject(new Error('Armazenamento sem resposta.')), 30000);
    request.onupgradeneeded = () => request.result.createObjectStore('progress');
    request.onsuccess = () => { clearTimeout(timer); resolve(request.result); };
    request.onerror = () => { clearTimeout(timer); reject(request.error); };
    request.onblocked = () => {
      clearTimeout(timer); reject(new Error('Outra aba está atualizando o armazenamento.'));
    };
  });
  // Evita rejection não tratada antes da primeira chamada do Godot.
  ready.catch(() => {});
  window.AureonStore = {
    read: (callback) => ready.then(db => {
      const tx = db.transaction('progress', 'readonly');
      const get = tx.objectStore('progress').get('current');
      get.onsuccess = () => callback(JSON.stringify({ok:true, value:get.result || null}));
      get.onerror = () => callback(JSON.stringify({ok:false, error:String(get.error)}));
    }).catch(e => callback(JSON.stringify({ok:false, error:String(e)}))),
    write: (value, callback) => ready.then(db => {
      const tx = db.transaction('progress', 'readwrite');
      const store = tx.objectStore('progress');
      const current = store.get('current');
      current.onsuccess = () => {
        let previous = null;
        try { previous = current.result ? JSON.parse(current.result) : null; } catch (_) {}
        const incoming = JSON.parse(value);
        if (current.result && (!previous || previous.schema_version !== incoming.schema_version)) {
          const key = 'backup-schema-' + (previous && Number.isInteger(previous.schema_version)
            ? previous.schema_version : 'unknown');
          const backup = store.get(key);
          backup.onsuccess = () => {
            if (backup.result === undefined) store.put(current.result, key);
            store.put(value, 'current');
          };
        } else store.put(value, 'current');
      };
      tx.oncomplete = () => callback(JSON.stringify({ok:true}));
      tx.onabort = () => callback(JSON.stringify({ok:false, error:String(tx.error)}));
      tx.onerror = () => {};
    }).catch(e => callback(JSON.stringify({ok:false, error:String(e)})))
  };
})();
"""

var native_path: String = SAVE_PATH
var _bridge: JavaScriptObject
var _read_callback: JavaScriptObject
var _write_callback: JavaScriptObject
var _writing := false
var _queued: Dictionary = {}


func load_save() -> void:
	if OS.has_feature("web"):
		_read_callback = JavaScriptBridge.create_callback(_on_web_read)
		_write_callback = JavaScriptBridge.create_callback(_on_web_write)
		JavaScriptBridge.eval(WEB_STORAGE, true)
		_bridge = JavaScriptBridge.get_interface("AureonStore")
		if _bridge == null:
			loaded.emit(null, "O navegador não disponibilizou o armazenamento local.")
			return
		_bridge.read(_read_callback)
		return
	if not FileAccess.file_exists(native_path):
		loaded.emit(null, "")
		return
	var file := FileAccess.open(native_path, FileAccess.READ)
	if file == null:
		loaded.emit(null, "Não foi possível abrir o progresso local.")
		return
	var content: Variant = JSON.parse_string(file.get_as_text())
	loaded.emit(content, "" if content != null else "O progresso está corrompido.")


func write_save(payload: Dictionary) -> void:
	# Serializar gravações evita uma confirmação antiga sobrescrever a mais recente.
	if _writing:
		_queued = payload.duplicate(true)
		return
	_writing = true
	if OS.has_feature("web"):
		if _bridge == null:
			_finish_write(false, "Armazenamento indisponível; esta sessão não será salva.")
			return
		_bridge.write(JSON.stringify(payload), _write_callback)
		return
	if not _backup_legacy(payload):
		_finish_write(
			false, "O progresso anterior não pôde ser preservado. A gravação foi cancelada."
		)
		return
	var file := FileAccess.open(native_path + ".tmp", FileAccess.WRITE)
	if file == null:
		_finish_write(false, "Sem permissão para salvar neste dispositivo.")
		return
	file.store_string(JSON.stringify(payload))
	file.flush()
	var error := file.get_error()
	file.close()
	if error == OK:
		error = DirAccess.rename_absolute(native_path + ".tmp", native_path)
	_finish_write(error == OK, "" if error == OK else "A gravação local falhou.")


func _on_web_read(args: Array) -> void:
	var result: Variant = JSON.parse_string(str(args[0]))
	if not result is Dictionary or not result.get("ok", false):
		loaded.emit(null, "Armazenamento bloqueado. Permita dados locais para retomar depois.")
		return
	var value: Variant = result.get("value")
	var data: Variant = JSON.parse_string(value) if value is String else null
	loaded.emit(data, "" if value == null or data != null else "Progresso local inválido.")


func _on_web_write(args: Array) -> void:
	var result: Variant = JSON.parse_string(str(args[0]))
	var ok: bool = result is Dictionary and result.get("ok", false)
	_finish_write(ok, "" if ok else "Falha ao salvar. O progresso desta sessão pode ser perdido.")


func _finish_write(ok: bool, message: String) -> void:
	_writing = false
	saved.emit(ok, message)
	if not _queued.is_empty():
		var next := _queued
		_queued = {}
		write_save(next)


func _backup_legacy(payload: Dictionary) -> bool:
	if not FileAccess.file_exists(native_path):
		return true
	var old: Variant = JSON.parse_string(FileAccess.get_file_as_string(native_path))
	if old is Dictionary and old.get("schema_version") == payload.get("schema_version"):
		return true
	var suffix := "unknown"
	if (
		old is Dictionary
		and (old.get("schema_version") is int or old.get("schema_version") is float)
	):
		suffix = str(int(old.schema_version))
	var backup := native_path + ".schema-" + suffix + ".bak"
	return FileAccess.file_exists(backup) or DirAccess.copy_absolute(native_path, backup) == OK
