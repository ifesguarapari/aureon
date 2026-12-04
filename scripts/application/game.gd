extends Control
## Apresentação das quatro campanhas; economia e filas pertencem ao domínio.

const ROLE_NAMES := {
	"farmer": "Bento · fazendeiro",
	"smith": "Duarte · ferreiro",
	"tailor": "Tomás · alfaiate",
	"carpenter": "Miguel · carpinteiro",
	"courier": "Gaspar · mensageiro"
}
const MEETING_POINTS := {
	"farmer": Vector2(390, 425),
	"smith": Vector2(550, 425),
	"tailor": Vector2(540, 495),
	"carpenter": Vector2(410, 515)
}

var model := GameModel.new()
var repository := SaveRepository.new()
var sounds := SoundBank.new()
var player: VillageActor
var actors: Array[VillageActor] = []
var residents: Dictionary = {}
var _playing := false
var _has_progress := false
var _legacy_progress := false
var _session_started := false
var _nearest: VillageActor
var _pending: Dictionary = {}
var _loading_settings := false
var _toast_remaining := 0.0
var _purchase_id := ""
var _sale_id := ""

@onready var world: Node2D = $World


func _ready() -> void:
	add_child(repository)
	add_child(sounds)
	for node_name in ["Farmer", "Smith", "Tailor", "Carpenter"]:
		var actor: VillageActor = $World/Depth.get_node(node_name)
		residents[actor.role] = actor
		actor.footstep.connect(func(): sounds.play("step"))
	player = residents.carpenter
	for role in TradeCatalog.ROLES:
		%RoleSelect.add_item(TradeCatalog.ROLE_LABELS[role])
	%RoleSelect.select(3)
	repository.loaded.connect(_on_loaded)
	repository.saved.connect(_on_saved)
	%NewButton.pressed.connect(_request_new)
	%ContinueButton.pressed.connect(_continue_game)
	%NewConfirm.confirmed.connect(_new_game)
	%BuyButton.pressed.connect(func(): _confirm_trade("buy", _purchase_id))
	%SellButton.pressed.connect(func(): _confirm_trade("sell", _sale_id))
	%PurchaseSelect.item_selected.connect(_select_purchase)
	%SaleSelect.item_selected.connect(_select_sale)
	%TradeTabs.tab_changed.connect(func(_index): _refresh_details())
	%TradeConfirm.confirmed.connect(_execute_trade)
	%EndDayButton.pressed.connect(_advance_day)
	%MenuButton.pressed.connect(_show_menu)
	%NotebookButton.pressed.connect(func(): %NotebookDialog.popup_centered())
	%SettingsButton.pressed.connect(_show_settings)
	%MenuSettingsButton.pressed.connect(_show_settings)
	%VolumeSlider.value_changed.connect(_volume_changed)
	%MuteToggle.toggled.connect(_mute_changed)
	%EffectsToggle.toggled.connect(_effects_changed)
	$SaveTimer.timeout.connect(_save)
	$AutosaveTimer.timeout.connect(
		func():
			if _playing:
				_save()
	)
	%NotebookText.text = FileAccess.get_file_as_string("res://data/notebook.txt")
	resized.connect(_layout_world)
	_layout_world()
	%ContinueButton.disabled = true
	%NewButton.disabled = true
	repository.load_save()


func _process(delta: float) -> void:
	_toast_remaining -= delta
	if _toast_remaining < 0:
		%Toast.text = ""
	if not _playing:
		return
	player.enabled = not (
		%TradeConfirm.visible
		or %SettingsDialog.visible
		or (%NotebookDialog.visible or %NewsDialog.visible)
	)
	var closest: VillageActor
	var distance := 115.0
	for actor in actors:
		var current := player.position.distance_to(actor.position)
		if current < distance:
			distance = current
			closest = actor
	_nearest = closest
	%InteractionHint.text = (
		"[E] Conversar com %s" % closest.display_name
		if closest != null
		else ("Compradores aguardam no poço. Aproxime-se e pressione E.")
	)
	_update_sale_access()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and _playing and _nearest != null:
		_open_conversation(_nearest)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel") and _playing:
		_close_conversation()


func _layout_world() -> void:
	var zoom := minf((size.x - 359.0) / 960.0, (size.y - 85.0) / 740.0)
	world.scale = Vector2.ONE * zoom
	world.position = Vector2((size.x - 359.0 - 960 * zoom) / 2, 40)


func _on_loaded(payload: Variant, error: String) -> void:
	if payload != null:
		if model.restore(payload):
			_has_progress = not model.state.is_empty()
		else:
			model.restore_preferences(payload)
			_legacy_progress = payload is Dictionary and payload.get("schema_version") == 1
			error = (
				"As regras mudaram. Inicie uma campanha; o progresso anterior será arquivado."
				if _legacy_progress
				else "Progresso incompatível ou corrompido. Inicie outra jornada."
			)
	%NewButton.disabled = not model.catalog.error.is_empty()
	%ContinueButton.disabled = not _has_progress
	%SaveStatus.text = (
		error if not error.is_empty() else "Progresso local · sem conta · sem conexão"
	)
	%BestLabel.text = (
		"Recorde local: %d · quatro campanhas · %s"
		% [model.best_score, str(ProjectSettings.get_setting("application/config/version"))]
	)
	_load_settings_controls()
	%NewButton.grab_focus()


func _request_new() -> void:
	sounds.unlock()
	if _has_progress or _legacy_progress:
		%NewConfirm.dialog_text = (
			(
				"As regras mudaram. O progresso anterior será preservado em um backup "
				+ "local. Começar a campanha escolhida?"
			)
			if _legacy_progress
			else "Substituir a jornada atual? Seu recorde será preservado."
		)
		%NewConfirm.popup_centered()
	else:
		_new_game()


func _new_game() -> void:
	var role: String = TradeCatalog.ROLES[%RoleSelect.selected]
	if not model.new_game(role, randi_range(1, 1000000)):
		_toast("Não foi possível iniciar: " + model.catalog.error)
		return
	_has_progress = true
	_legacy_progress = false
	_begin_game()
	sounds.play("day")
	_save()
	_show_news()


func _continue_game() -> void:
	sounds.unlock()
	_begin_game()
	_toast("Jornada retomada. Escolha, filas e negociações foram preservadas.")


func _begin_game() -> void:
	actors.clear()
	for role in residents:
		var actor: VillageActor = residents[role]
		actor.reset_actor(role == model.state.role)
		if actor.is_player:
			player = actor
		else:
			actors.append(actor)
	actors.append($World/Depth/Courier)
	player.position = Vector2(float(model.state.position[0]), float(model.state.position[1]))
	_session_started = true
	%MenuShade.hide()
	%MenuPanel.hide()
	_playing = model.state.status == "active"
	_set_actor_activity(_playing)
	_close_conversation()
	_refresh()
	%EndDayButton.grab_focus()


func _show_menu() -> void:
	_save()
	_playing = false
	_set_actor_activity(false)
	%MenuShade.show()
	%MenuPanel.show()
	%ContinueButton.disabled = not _has_progress
	%ContinueButton.grab_focus()


func _set_actor_activity(active: bool) -> void:
	if player != null:
		player.enabled = active
	for actor in actors:
		actor.enabled = active


func _open_conversation(actor: VillageActor) -> void:
	%PanelTitle.text = ROLE_NAMES[actor.role]
	if actor.role == "courier":
		_show_news()
		return
	%Narrative.text = (
		"As necessidades do %s fazem parte da economia da vila."
		% TradeCatalog.ROLE_LABELS[actor.role].to_lower()
	)
	if not model.state.intentions[actor.role].is_empty():
		_sale_id = model.state.intentions[actor.role][0]
		%TradeTabs.current_tab = 1
		_refresh_offers()
	sounds.play("ui")


func _close_conversation() -> void:
	$Sidebar/Layout/Scroll.scroll_vertical = 0
	%PanelTitle.text = TradeCatalog.ROLE_LABELS.get(model.state.get("role", ""), "Seu ofício")
	%Narrative.text = ("Compras atendem suas necessidades. Os compradores esperam no poço.")


func _sync_buyers() -> void:
	for role in model.state.intentions:
		residents[role].show_intentions(model.state.intentions[role].size(), MEETING_POINTS[role])


func _refresh() -> void:
	%DayValue.text = "%02d / 30" % int(model.state.day)
	%ResourcesValue.text = GameModel.number(int(model.state.resources)) + "%"
	%WellbeingValue.text = GameModel.number(int(model.state.wellbeing)) + "%"
	%PrestigeValue.text = GameModel.number(int(model.state.prestige)) + "%"
	%MoneyValue.text = GameModel.number(int(model.state.money)) + " réis"
	%Chapter.text = "%02d / %s" % [int(model.state.day), _chapter()]
	%EndDayButton.disabled = model.state.status != "active"
	%DayHint.text = "Encerrar o dia mantém suas pendências."
	if model.state.status != "active":
		_playing = false
		_set_actor_activity(false)
		%PanelTitle.text = (
			"Jornada concluída" if model.state.status == "won" else "Hora de recomeçar"
		)
		%Narrative.text = (
			model.state.reason + "\nPontuação: %d. Use Menu para outra jornada." % model.score()
		)
	_sync_buyers()
	_refresh_offers()


func _chapter() -> String:
	var day := int(model.state.day)
	if day == 30:
		return "ESTRADA LIBERADA"
	if day >= 20:
		return "IMPOSTOS SOBRE NEGOCIAÇÕES"
	if day >= 15:
		return "INFLAÇÃO LOCAL"
	if day >= 10:
		return "DEPOIS DA GRANDE CHUVA"
	return "ISOLAMENTO" if day >= 2 else "APRESENTAÇÃO DA VILA"


func _refresh_offers() -> void:
	var purchases := model.offers("buy")
	var sales := model.offers("sell")
	_purchase_id = _fill_options(%PurchaseSelect, purchases, _purchase_id)
	_sale_id = _fill_options(%SaleSelect, sales, _sale_id)
	%PurchaseCount.text = "Desejos pendentes: %d / 5" % purchases.size()
	var labels: Array[String] = []
	for role in model.state.intentions:
		labels.append(
			"%s: %d/3" % [TradeCatalog.ROLE_LABELS[role], model.state.intentions[role].size()]
		)
	%SalesCount.text = "No poço · " + " · ".join(labels)
	_refresh_details()


func _fill_options(control: OptionButton, offers_list: Array, previous: String) -> String:
	control.clear()
	var index := 0
	for item in offers_list:
		control.add_item(item.title)
		control.set_item_metadata(control.item_count - 1, item.id)
		control.set_item_tooltip(control.item_count - 1, item.title + " · " + ROLE_NAMES[item.role])
		if item.id == previous:
			index = control.item_count - 1
	control.disabled = offers_list.is_empty()
	if offers_list.is_empty():
		control.add_item("Nenhuma pendência")
		return ""
	control.select(index)
	return str(control.get_item_metadata(index))


func _select_purchase(index: int) -> void:
	_purchase_id = str(%PurchaseSelect.get_item_metadata(index))
	_refresh_details()


func _select_sale(index: int) -> void:
	_sale_id = str(%SaleSelect.get_item_metadata(index))
	_refresh_details()


func _refresh_details() -> void:
	%BuyButton.visible = %TradeTabs.current_tab == 0
	%SellButton.visible = %TradeTabs.current_tab == 1
	%BuyDetails.text = _describe("buy", _purchase_id)
	%SellDetails.text = _describe("sell", _sale_id)
	%BuyButton.disabled = _purchase_id.is_empty() or model.state.status != "active"
	_update_sale_access()


func _describe(kind: String, id: String) -> String:
	if id.is_empty():
		return "Nenhuma pendência. Novos acontecimentos podem surgir no próximo dia."
	var bill := model.quote(kind, id)
	var other: String = ROLE_NAMES[bill.role]
	var effects := (
		"Bem-estar +%s p.p." % GameModel.number(int(bill.wellbeing))
		if kind == "buy"
		else ("Recursos −%s p.p." % GameModel.number(int(bill.resources)))
	)
	if int(bill.replenishment) > 0:
		effects += "\nReposição de materiais +%s p.p." % GameModel.number(int(bill.replenishment))
	return (
		"%s\n%s\n\nTabela: %s réis\nMercado: %s réis\nImposto: %s réis\n%s: %s réis\n%s"
		% [
			other,
			bill.narrative,
			GameModel.number(int(bill.base_price)),
			GameModel.number(int(bill.market_price)),
			GameModel.number(int(bill.tax)),
			"Pagar" if kind == "buy" else "Receber",
			GameModel.number(int(bill.amount)),
			effects
		]
	)


func _update_sale_access() -> void:
	var available := false
	if not _sale_id.is_empty() and not model.state.is_empty() and model.state.status == "active":
		var role: String = model.quote("sell", _sale_id).role
		available = player.position.distance_to(residents[role].position) <= 115
	%SellButton.disabled = not available
	%SellButton.tooltip_text = "Aproxime-se do comprador no poço para realizar a venda."


func _confirm_trade(kind: String, id: String) -> void:
	if not _playing or id.is_empty():
		return
	_pending = model.quote(kind, id)
	%TradeConfirm.dialog_text = _describe(kind, id)
	if kind == "sell" and int(_pending.resources) == int(model.state.resources):
		%TradeConfirm.dialog_text += "\nAtenção: essa venda esgota seus recursos e encerra a partida."
	%TradeConfirm.popup_centered()
	sounds.play("ui")


func _execute_trade() -> void:
	if _pending.is_empty():
		return
	if int(_pending.day) != int(model.state.day):
		_pending = {}
		_toast("A cotação mudou. Confira a negociação novamente.")
		_refresh()
		return
	var result := model.transact(_pending.kind, _pending.id)
	if result.ok:
		sounds.play("purchase" if _pending.kind == "buy" else "delivery")
		if _pending.kind == "sell":
			player.work()
			sounds.play("wood")
		else:
			sounds.play("coins")
		_save()
	_pending = {}
	_toast(result.message)
	_refresh()


func _advance_day() -> void:
	if not _playing:
		return
	var result := model.advance_day()
	sounds.play("day")
	_close_conversation()
	_toast(result.message)
	_refresh()
	_save()
	if not result.get("news", "").is_empty():
		_show_news()


func _show_news() -> void:
	%NewsText.text = model.current_news()
	%NewsDialog.popup_centered()
	sounds.play("news")


func _save() -> void:
	if _legacy_progress:
		return
	if _session_started and not model.state.is_empty():
		model.state.position = [player.position.x, player.position.y]
	%Status.text = "Salvando neste dispositivo…"
	repository.write_save(model.snapshot())


func _on_saved(ok: bool, error: String) -> void:
	%Status.text = "Salvo localmente · WASD / setas · E conversar" if ok else error
	%SaveStatus.text = "Progresso salvo neste dispositivo" if ok else error
	if not ok:
		_toast(error, 15)


func _show_settings() -> void:
	sounds.unlock()
	%SettingsDialog.popup_centered()


func _load_settings_controls() -> void:
	_loading_settings = true
	%VolumeSlider.value = model.settings.volume
	%MuteToggle.button_pressed = model.settings.muted
	%EffectsToggle.button_pressed = model.settings.reduced_effects
	_loading_settings = false
	_apply_settings()


func _volume_changed(value: float) -> void:
	model.settings.volume = value
	_settings_changed()


func _mute_changed(value: bool) -> void:
	model.settings.muted = value
	_settings_changed()


func _effects_changed(value: bool) -> void:
	model.settings.reduced_effects = value
	_settings_changed()


func _settings_changed() -> void:
	_apply_settings()
	if not _loading_settings:
		$SaveTimer.start()


func _apply_settings() -> void:
	sounds.apply_settings(model.settings)
	var reduced: bool = model.settings.reduced_effects
	$World/EnvironmentAnimation.speed_scale = 0.0 if reduced else 1.0
	$World/Motes.visible = not reduced
	$World/ForgeSmoke.visible = not reduced
	$World/Motes.emitting = not reduced
	$World/ForgeSmoke.emitting = not reduced
	$World/ForgeLight.enabled = not reduced
	$World/River.material.set_shader_parameter("strength", 0.0 if reduced else 1.0)


func _toast(message: String, seconds: float = 7.0) -> void:
	%Toast.text = message
	_toast_remaining = seconds
