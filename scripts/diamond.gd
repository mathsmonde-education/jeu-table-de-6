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


func _ready() -> void:
	_phase = randf() * TAU


func _process(delta: float) -> void:
	_t += delta
	spawn_t = minf(1.0, spawn_t + delta * 3.0)
	queue_redraw()


func _draw() -> void:
	var appear := spawn_t
	var s := appear * (1.2 - 0.2 * appear) if appear < 1.0 else 1.0
	var bob := sin(_t * 4.0 + _phase) * 6.0
	draw_set_transform(Vector2(0, bob), 0.0, Vector2(s, s))

	# Halo magique (cercles concentriques)
	for i in 4:
		draw_circle(Vector2.ZERO, size * (1.3 + i * 0.22),
			Color(0.66, 0.33, 0.97, 0.10 / (i + 1)))

	# Diamant
	var pts := PackedVector2Array([
		Vector2(0, -size), Vector2(size * 0.75, -size * 0.3),
		Vector2(size * 0.75, size * 0.3), Vector2(0, size),
		Vector2(-size * 0.75, size * 0.3), Vector2(-size * 0.75, -size * 0.3),
	])
	draw_colored_polygon(pts, ThemeMM.VIOLET_CLAIR)
	# Moitie sombre pour le volume
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, -size), Vector2(0, size),
		Vector2(-size * 0.75, size * 0.3), Vector2(-size * 0.75, -size * 0.3),
	]), Color("#6b21a8"))
	# Facettes
	draw_polyline(PackedVector2Array([
		Vector2(0, -size), Vector2(0, size)]), Color(1, 1, 1, 0.5), 1.5, true)
	draw_line(Vector2(-size * 0.75, -size * 0.3), Vector2(size * 0.75, -size * 0.3),
		Color(1, 1, 1, 0.5), 1.5, true)
	draw_line(Vector2(-size * 0.75, size * 0.3), Vector2(size * 0.75, size * 0.3),
		Color(1, 1, 1, 0.5), 1.5, true)
	# Reflet
	draw_colored_polygon(PackedVector2Array([
		Vector2(-size * 0.4, -size * 0.55), Vector2(-size * 0.1, -size * 0.75),
		Vector2(-size * 0.05, -size * 0.35)]), Color(1, 1, 1, 0.4))

	# Texte de la reponse
	var font := ThemeMM.FONT_TITRE
	var txt := str(answer)
	var fs := 30
	var w := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string_outline(font, Vector2(-w / 2.0, 10), txt,
		HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 6, Color(0, 0, 0, 0.8))
	draw_string(font, Vector2(-w / 2.0, 10), txt,
		HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ThemeMM.BLANC)

	draw_set_transform_matrix(Transform2D.IDENTITY)
