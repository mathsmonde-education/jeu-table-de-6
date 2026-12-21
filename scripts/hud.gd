class_name GameHUD
extends Control
## Heads-up display heroic fantasy : badge "6" + score a gauche,
## score central avec gemmes, vies en coeurs a droite, banniere de question,
## combo. Dessine proceduralement.

var score := 0
var lives := 3
var max_lives := 3
var question_text := ""
var combo := 0

var _t := 0.0


func _ready() -> void:
	position = Vector2.ZERO
	size = Vector2(ThemeMM.VIEW_W, ThemeMM.VIEW_H)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	# Badge niveau + score (haut gauche)
	_draw_badge(Vector2(70, 60))
	_text("SCORE", Vector2(120, 52), 30, ThemeMM.OR, Color(0, 0, 0, 0.8), 5, false)
	_text("%06d" % score, Vector2(120, 92), 36, ThemeMM.BLANC, Color(0, 0, 0, 0.8), 5, false)

	_draw_center_score()
	_draw_lives()

	if question_text != "":
		_draw_question()

	if combo >= 2:
		var pulse := 1.0 + 0.08 * sin(_t * 6.0)
		_text("Combo x%d !" % combo, Vector2(ThemeMM.VIEW_W / 2.0, 196), int(30 * pulse),
			ThemeMM.OR, ThemeMM.ORANGE, 8, true)


func _draw_badge(center: Vector2) -> void:
	for i in 3:
		draw_circle(center, 32.0 + i * 5.0, Color(0.98, 0.75, 0.16, 0.12 / (i + 1)))
	draw_circle(center, 32, ThemeMM.OR)
	draw_circle(center, 26, Color("#d97706"))
	draw_arc(center, 32, 0, TAU, 40, Color("#92400e"), 3.0, true)
	_text("6", center + Vector2(0, 12), 36, ThemeMM.BLANC, Color("#92400e"), 4, true)


func _draw_center_score() -> void:
	var center := Vector2(ThemeMM.VIEW_W / 2.0, 46)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.04, 0.24, 0.75)
	style.set_border_width_all(2)
	style.border_color = ThemeMM.VIOLET_CLAIR
	style.set_corner_radius_all(12)
	draw_style_box(style, Rect2(center - Vector2(140, 26), Vector2(280, 52)))
	_draw_gem(center + Vector2(-118, 0), ThemeMM.CYAN)
	_draw_gem(center + Vector2(118, 0), ThemeMM.ROSE)
	_text("SCORE", center + Vector2(0, -4), 20, ThemeMM.OR, Color(0, 0, 0, 0.8), 4, true)
	_text(str(score), center + Vector2(0, 22), 26, ThemeMM.BLANC, Color(0, 0, 0, 0.8), 4, true)


func _draw_gem(center: Vector2, color: Color) -> void:
	draw_circle(center, 12, Color(color, 0.25))
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(0, -8), center + Vector2(7, 0),
		center + Vector2(0, 8), center + Vector2(-7, 0)]), color)


func _draw_lives() -> void:
	_text("VIES", Vector2(ThemeMM.VIEW_W - 70, 70), 30, ThemeMM.OR, Color(0, 0, 0, 0.8), 5, false)
	for i in max_lives:
		var pos := Vector2(ThemeMM.VIEW_W - 180 - i * 46, 60)
		_heart(pos, 17.0, i < lives)


func _heart(center: Vector2, s: float, full: bool) -> void:
	var points := PackedVector2Array()
	for i in 32:
		var t := TAU * float(i) / 32.0
		var x := 16.0 * pow(sin(t), 3.0)
		var y := 13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t)
		points.append(center + Vector2(x, -y) * (s / 16.0))
	if full:
		draw_circle(center, s * 1.5, Color(0.96, 0.45, 0.72, 0.18))
		draw_colored_polygon(points, ThemeMM.ROSE)
		draw_polyline(points, Color("#9d174d"), 1.5, true)
	else:
		draw_colored_polygon(points, Color(0.4, 0.4, 0.48, 0.4))


func _draw_question() -> void:
	var center := Vector2(ThemeMM.VIEW_W / 2.0, 136)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.04, 0.24, 0.88)
	style.set_border_width_all(3)
	style.border_color = ThemeMM.OR
	style.set_corner_radius_all(14)
	style.shadow_color = Color(0.98, 0.75, 0.16, 0.35)
	style.shadow_size = 14
	draw_style_box(style, Rect2(center - Vector2(175, 34), Vector2(350, 68)))
	_text(question_text, center + Vector2(0, 14), 42, ThemeMM.BLANC, ThemeMM.VIOLET_CLAIR, 8, true)


func _text(text: String, pos: Vector2, font_size: int, color: Color,
		outline_color: Color, outline_size: int, centered: bool) -> void:
	var font := ThemeMM.FONT_UI
	var p := pos
	if centered:
		var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		p.x -= w / 2.0
	if outline_size > 0:
		draw_string_outline(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1,
			font_size, outline_size, outline_color)
	draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
