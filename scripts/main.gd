extends Node
## Point d'entree : menu principal (jouer, niveaux, scores),
## lancement du runner et ecrans de fin (victoire / game over).

var _screen: Control
var _panel: Control
var _game: GameMM
var _current_level := 0
var _t := 0.0
var _pulse_labels: Array = []


func _ready() -> void:
	_show_menu()


func _process(delta: float) -> void:
	_t += delta
	var i := _pulse_labels.size() - 1
	while i >= 0:
		var f: Dictionary = _pulse_labels[i]
		if not is_instance_valid(f["label"]):
			_pulse_labels.remove_at(i)
		else:
			# Leger grossissement (pulsation), pas de mouvement vertical
			var k := 1.0 + 0.05 * sin(_t * 2.2 + float(f["phase"]))
			f["label"].scale = Vector2(k, k)
		i -= 1


# ---------- Ecrans ----------

func _clear_screen() -> void:
	if is_instance_valid(_screen):
		_screen.queue_free()
	_screen = null
	_panel = null


func _make_root() -> void:
	_clear_screen()
	_screen = Control.new()
	_screen.position = Vector2.ZERO
	_screen.size = Vector2(ThemeMM.VIEW_W, ThemeMM.VIEW_H)
	_screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_screen)


func _add_background(speed: float) -> void:
	var bg := FantasyBackground.new()
	bg.scroll_speed = speed
	_screen.add_child(bg)
	var veil := ColorRect.new()
	veil.position = Vector2.ZERO
	veil.size = Vector2(ThemeMM.VIEW_W, ThemeMM.VIEW_H)
	veil.color = Color(0.04, 0.0, 0.12, 0.55)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen.add_child(veil)


func _make_label(text: String, pos: Vector2, label_size: Vector2, font_size: int,
		color: Color, outline: Color, outline_size: int) -> Label:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.size = label_size
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", ThemeMM.FONT_TITRE)
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", outline)
	l.add_theme_constant_override("outline_size", outline_size)
	return l


func _make_pulse_label(text: String, pos: Vector2, label_size: Vector2, font_size: int,
		color: Color, outline: Color, outline_size: int) -> Label:
	var l := _make_label(text, pos, label_size, font_size, color, outline, outline_size)
	l.pivot_offset = label_size / 2.0
	_pulse_labels.append({"label": l, "phase": randf() * TAU})
	return l


# ---------- Menu principal ----------

func _show_menu() -> void:
	if is_instance_valid(_game):
		_game.queue_free()
		_game = null
	Audio.stop_music()
	_make_root()
	_add_background(60.0)

	var title := _make_label("MATHS MONDE", Vector2(0, 80), Vector2(ThemeMM.VIEW_W, 110),
		86, ThemeMM.BLANC, ThemeMM.VIOLET_CLAIR, 14)
	_screen.add_child(title)
	var tw := title.create_tween()
	tw.set_loops()
	tw.tween_property(title, "modulate", Color(1.25, 1.15, 1.45), 1.2).set_trans(Tween.TRANS_SINE)
	tw.tween_property(title, "modulate", Color.WHITE, 1.2).set_trans(Tween.TRANS_SINE)

	var subtitle := _make_pulse_label("LA TABLE DE 6", Vector2(0, 195), Vector2(ThemeMM.VIEW_W, 70),
		54, ThemeMM.OR, Color("#92400e"), 10)
	_screen.add_child(subtitle)

	var btn_play := FancyButton.create("JOUER", ThemeMM.VIOLET_MOIEN, Vector2(490, 320), Vector2(300, 74))
	btn_play.pressed.connect(_on_play_pressed)
	_screen.add_child(btn_play)

	var btn_levels := FancyButton.create("NIVEAUX", ThemeMM.CYAN_FONCE, Vector2(490, 420), Vector2(300, 74))
	btn_levels.pressed.connect(_show_levels)
	_screen.add_child(btn_levels)

	var btn_scores := FancyButton.create("SCORES", ThemeMM.ORANGE, Vector2(490, 520), Vector2(300, 74))
	btn_scores.pressed.connect(_show_scores)
	_screen.add_child(btn_scores)

	_panel = Control.new()
	_panel.position = Vector2.ZERO
	_panel.size = Vector2(ThemeMM.VIEW_W, ThemeMM.VIEW_H)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen.add_child(_panel)


func _on_play_pressed() -> void:
	_start_level(mini(Store.get_unlocked(), ThemeMM.NIVEAUX.size()) - 1)


# ---------- Panneaux ----------

func _clear_panel() -> void:
	for c in _panel.get_children():
		c.queue_free()


func _show_levels() -> void:
	_clear_panel()
	var shade := ColorRect.new()
	shade.position = Vector2.ZERO
	shade.size = Vector2(ThemeMM.VIEW_W, ThemeMM.VIEW_H)
	shade.color = Color(0.04, 0.0, 0.12, 0.82)
	_panel.add_child(shade)
	_panel.add_child(_make_pulse_label("CHOISIS TON NIVEAU", Vector2(0, 50), Vector2(ThemeMM.VIEW_W, 60),
		46, ThemeMM.OR, Color("#92400e"), 8))
	var unlocked := Store.get_unlocked()
	var y := 140.0
	for i in ThemeMM.NIVEAUX.size():
		var niveau: Dictionary = ThemeMM.NIVEAUX[i]
		var locked := i >= unlocked
		var best := Store.get_best(i)
		var txt := str(niveau["nom"])
		if locked:
			txt += "  (verrouille)"
		elif best > 0:
			txt += "   -   record : %d" % best
		var b := FancyButton.create(txt, ThemeMM.VIOLET if not locked else ThemeMM.VIOLET_NUIT,
			Vector2(340, y), Vector2(600, 64), 30)
		b.disabled = locked
		if not locked:
			b.pressed.connect(_start_level.bind(i))
		_panel.add_child(b)
		y += 80.0
	var back := FancyButton.create("RETOUR", ThemeMM.ROSE, Vector2(540, y + 6), Vector2(200, 58), 28)
	back.pressed.connect(_clear_panel)
	_panel.add_child(back)


func _show_scores() -> void:
	_clear_panel()
	var shade := ColorRect.new()
	shade.position = Vector2.ZERO
	shade.size = Vector2(ThemeMM.VIEW_W, ThemeMM.VIEW_H)
	shade.color = Color(0.04, 0.0, 0.12, 0.82)
	_panel.add_child(shade)
	_panel.add_child(_make_pulse_label("MEILLEURS SCORES", Vector2(0, 50), Vector2(ThemeMM.VIEW_W, 60),
		46, ThemeMM.OR, Color("#92400e"), 8))
	var y := 150.0
	for i in ThemeMM.NIVEAUX.size():
		var niveau: Dictionary = ThemeMM.NIVEAUX[i]
		var best := Store.get_best(i)
		var row := _make_label("%s   :   %s" % [str(niveau["nom"]), str(best) if best > 0 else "-"],
			Vector2(340, y), Vector2(600, 54), 32, ThemeMM.BLANC, ThemeMM.VIOLET, 6)
		_panel.add_child(row)
		y += 72.0
	var back := FancyButton.create("RETOUR", ThemeMM.ROSE, Vector2(540, y + 10), Vector2(200, 58), 28)
	back.pressed.connect(_clear_panel)
	_panel.add_child(back)


# ---------- Partie ----------

func _start_level(i: int) -> void:
	_clear_screen()
	if is_instance_valid(_game):
		_game.queue_free()
	_current_level = i
	_game = GameMM.new()
	_game.niveau_index = i
	_game.finished.connect(_on_finished)
	add_child(_game)


func _on_finished(victory: bool, final_score: int) -> void:
	await get_tree().create_timer(1.4 if victory else 0.9).timeout
	_show_end(victory, final_score)


func _show_end(victory: bool, final_score: int) -> void:
	if is_instance_valid(_game):
		_game.hud.visible = false
	_make_root()
	var veil := ColorRect.new()
	veil.position = Vector2.ZERO
	veil.size = Vector2(ThemeMM.VIEW_W, ThemeMM.VIEW_H)
	veil.color = Color(0.04, 0.0, 0.12, 0.72)
	_screen.add_child(veil)

	var title := _make_pulse_label("VICTOIRE !" if victory else "GAME OVER",
		Vector2(0, 160), Vector2(ThemeMM.VIEW_W, 110), 90,
		ThemeMM.OR if victory else Color("#ef4444"),
		Color("#92400e") if victory else Color("#7f1d1d"), 14)
	_screen.add_child(title)
	if victory:
		_screen.add_child(_make_pulse_label("Table de 6 maitrisee !", Vector2(0, 272),
			Vector2(ThemeMM.VIEW_W, 50), 36, ThemeMM.VIOLET_PALE, ThemeMM.VIOLET, 6))
	_screen.add_child(_make_label("Score : %d" % final_score, Vector2(0, 330),
		Vector2(ThemeMM.VIEW_W, 60), 44, ThemeMM.BLANC, ThemeMM.VIOLET, 8))

	var y := 440.0
	if victory and _current_level < ThemeMM.NIVEAUX.size() - 1:
		var next := FancyButton.create("NIVEAU SUIVANT", ThemeMM.VIOLET_MOIEN, Vector2(490, y), Vector2(300, 74))
		next.pressed.connect(_start_level.bind(_current_level + 1))
		_screen.add_child(next)
	else:
		var retry := FancyButton.create("REESSAYER", ThemeMM.VIOLET_MOIEN, Vector2(490, y), Vector2(300, 74))
		retry.pressed.connect(_start_level.bind(_current_level))
		_screen.add_child(retry)
	y += 100.0
	var menu := FancyButton.create("MENU", ThemeMM.ROSE, Vector2(490, y), Vector2(300, 74))
	menu.pressed.connect(_show_menu)
	_screen.add_child(menu)
