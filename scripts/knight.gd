class_name Knight
extends Node2D
## Chevalier (sprite fourni) : course, saut, plane.
## Ombre portee, bob de course, etincelles magiques pres de l'epée levee.

var on_ground := true
var gliding := false
var run_cycle := 0.0
var invincible := 0.0

var _t := 0.0
var _tex: Texture2D

const SPRITE_H := 132.0


func _ready() -> void:
	_tex = load("res://assets/decors/chevalier.png")


func _process(delta: float) -> void:
	_t += delta
	if invincible > 0.0:
		invincible = maxf(0.0, invincible - delta)
	queue_redraw()


func _draw() -> void:
	if invincible > 0.0 and int(invincible * 10.0) % 2 == 0:
		return
	if _tex == null:
		return

	# Ombre portee au sol
	var ground_local := ThemeMM.GROUND_Y - position.y
	var shadow_alpha := 0.35 * clampf(1.0 - (ThemeMM.GROUND_Y - position.y) / 400.0, 0.25, 1.0)
	_ellipse(Vector2(0, ground_local), 26, 7, Color(0, 0, 0, shadow_alpha))

	var running := on_ground
	var bob := absf(sin(run_cycle)) * 5.0 if running else 0.0
	var tilt := sin(run_cycle) * 0.04 if running else -0.06
	var size := _tex.get_size()
	var s := SPRITE_H / size.y
	var draw_size := size * s
	# Pieds au niveau de position.y (0 local), centre horizontalement
	var pos := Vector2(-draw_size.x / 2.0, -draw_size.y - bob)
	draw_set_transform(Vector2.ZERO, tilt, Vector2.ONE)
	draw_texture_rect(_tex, Rect2(pos, draw_size), false)
	draw_set_transform_matrix(Transform2D.IDENTITY)

	# Etincelles magiques pres de l'epée levee (a droite du sprite)
	var sword_tip := Vector2(draw_size.x * 0.42, -draw_size.y * 0.92 - bob)
	for i in 3:
		var a := _t * 5.0 + i * TAU / 3.0
		var p := sword_tip + Vector2(cos(a) * 10.0, sin(a) * 10.0)
		draw_circle(p, 5.0, Color(0.4, 0.91, 0.98, 0.25))
		draw_circle(p, 2.5, Color(0.4, 0.91, 0.98, 0.8))


func _ellipse(center: Vector2, rx: float, ry: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 24:
		var a := TAU * float(i) / 24.0
		points.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(points, color)
