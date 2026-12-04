extends SceneTree
## Usa um diretório isolado pelo XDG_DATA_HOME do comando de teste.

var _repository: SaveRepository
var _expected: Dictionary
var _checks := 0
var _test_path := ""


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var model := GameModel.new()
	model.new_game("farmer", 45)
	model.transact("sell", model.offers("sell")[0].id)
	model.transact("buy", model.state.purchases[0])
	model.settings.muted = true
	model.state.position = [350.0, 420.0]
	_expected = JSON.parse_string(JSON.stringify(model.snapshot()))
	_repository = SaveRepository.new()
	_test_path = "user://aureon-test-%d.json" % Time.get_ticks_usec()
	_repository.native_path = _test_path
	root.add_child(_repository)
	_repository.saved.connect(_on_saved)
	_repository.loaded.connect(_on_loaded)
	var legacy := FileAccess.open(_test_path, FileAccess.WRITE)
	legacy.store_string('{"schema_version":1,"state":{"day":3}}')
	legacy.close()
	DirAccess.remove_absolute(_test_path + ".schema-1.bak")
	_repository.write_save(model.snapshot())


func _on_saved(ok: bool, error: String) -> void:
	if not ok:
		push_error(error)
		quit(1)
		return
	_checks += 1
	_repository.load_save()


func _on_loaded(payload: Variant, error: String) -> void:
	if not error.is_empty() or payload != _expected:
		push_error("Persistência não preservou o estado: " + error)
		quit(1)
		return
	_checks += 1
	var restored := GameModel.new()
	if not restored.restore(payload):
		push_error("Save retornado não pôde ser restaurado")
		quit(1)
		return
	_checks += 1
	if restored.transact("sell", str(restored.state.completed[0])).ok:
		push_error("Retomada permitiu recompensa duplicada")
		quit(1)
		return
	_checks += 1
	var backup: Variant = JSON.parse_string(
		FileAccess.get_file_as_string(_test_path + ".schema-1.bak")
	)
	if not backup is Dictionary or backup.get("schema_version") != 1:
		push_error("Backup legado não foi preservado")
		quit(1)
		return
	_checks += 1
	print("PERSISTÊNCIA: %d verificações, 0 falhas" % _checks)
	DirAccess.remove_absolute(_test_path)
	quit(0)
