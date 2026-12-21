class_name AnswerDiamond
extends Node2D
## Diamant magique portant une reponse. Apparition en scale, flottement,
## halo violet. La couleur ne revealing pas la bonne reponse.

var answer := 0
var correct := false
var size := 34.0
var spawn_t := 0.0

var _t := 0.0
var _phase := 0.0
var _tex: Texture2D


func _ready() -> void:
	_phase = randf() * TAU
	_tex = load("res://assets/decors/diamant.png")


func _process(delta: float) -> void:
	_t += delta
	spawn_t = minf(1.0, spawn_t + delta * 5.0)
	queue_redraw()


func _draw() -> void:
	var appear := spawn_t
	var s := appear * (1.2 - 0.2 * appear) if appear < 1.0 else 1.0
	var bob := sin(_t * 4.0 + _phase) * 6.0
	draw_set_transform(Vector2(0, bob), 0.0, Vector2(s, s))

	# Halo magique (cercles concentriques)
	for i in 4:
		draw_circle(Vector2(0, 8), size * (1.3 + i * 0.22),
			Color(0.66, 0.33, 0.97, 0.10 / (i + 1)))

	# Diamant fourni (texture avec etincelles en haut, corps en bas)
	if _tex != null:
		var tex_size := _tex.get_size()
		var draw_h := size * 2.8
		var draw_w := tex_size.x / tex_size.y * draw_h
		var img_y := 8.0 - draw_h * 0.63
		draw_texture_rect(_tex, Rect2(-draw_w / 2.0, img_y, draw_w, draw_h), false)

	# Texte de la reponse, centre sur le corps du diamant
	var font := ThemeMM.FONT_TITRE
	var txt := str(answer)
	var fs := 28
	var w := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(font, Vector2(-w / 2.0, 20), txt,
		HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 6, Color(0, 0, 0, 0.8))
	draw_string(font, Vector2(-w / 2.0, 20), txt,
		HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ThemeMM.BLANC)

	draw_set_transform_matrix(Transform2D.IDENTITY)
