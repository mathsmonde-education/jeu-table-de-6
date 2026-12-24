class_name FancyButton
extends Button
## Bouton heroic fantasy avec epaisseur, reflet, lumiere, ombre,
## son de clic et animation. Style de la chaine Maths Monde.

var base_color: Color = ThemeMM.VIOLET_MOIEN
var font_size := 34

var _gloss: Panel
var _t := 0.0


static func create(text: String, color: Color, pos: Vector2, size: Vector2, p_font_size := 34) -> FancyButton:
	var b := FancyButton.new()
	b.text = text
	b.base_color = color
	b.font_size = p_font_size
	b.position = pos
	b.size = size
	return b


func _ready() -> void:
	focus_mode = Control.FOCUS_NONE
	add_theme_font_override("font", ThemeMM.FONT_TITRE)
	add_theme_font_size_override("font_size", font_size)
	add_theme_color_override("font_color", ThemeMM.BLANC)
	add_theme_color_override("font_hover_color", ThemeMM.BLANC)
	add_theme_color_override("font_pressed_color", ThemeMM.BLANC)
	add_theme_color_override("font_disabled_color", Color(ThemeMM.VIOLET_PALE, 0.55))
	pivot_offset = size / 2.0

	add_theme_stylebox_override("normal", _make_style(0.0))
	add_theme_stylebox_override("hover", _make_style(0.12))
	add_theme_stylebox_override("focus", _make_style(0.12))
	var pressed_style := _make_style(-0.12)
	pressed_style.shadow_offset = Vector2(0, 1)
	pressed_style.content_margin_top += 4
	add_theme_stylebox_override("pressed", pressed_style)
	add_theme_stylebox_override("disabled", _make_style(-0.35))

	_gloss = Panel.new()
	var gloss_style := StyleBoxFlat.new()
	gloss_style.bg_color = Color(1, 1, 1, 0.14)
	gloss_style.set_corner_radius_all(12)
	_gloss.add_theme_stylebox_override("panel", gloss_style)
	_gloss.position = Vector2(22, 10)
	_gloss.size = Vector2(size.x - 44, size.y * 0.30)
	_gloss.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_gloss)

	pressed.connect(_on_pressed)


func _process(delta: float) -> void:
	_t += delta
	if is_hovered() and not disabled:
		modulate = Color(1.12, 1.12, 1.12)
	else:
		modulate = Color.WHITE


func _make_style(lighten: float) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	var c := base_color.lightened(lighten) if lighten > 0.0 else base_color.darkened(-lighten)
	style.bg_color = c
	style.set_corner_radius_all(int(size.y / 2.6))
	style.set_border_width_all(3)
	style.border_color = Color(1, 1, 1, 0.35)
	style.shadow_color = Color(0, 0, 0, 0.45)
	style.shadow_size = 10
	style.shadow_offset = Vector2(4, 6)
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	return style


func _on_pressed() -> void:
	Audio.sfx("click")
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector2(0.93, 0.93), 0.06)
	tw.tween_property(self, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
