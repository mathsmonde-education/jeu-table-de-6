class_name Knight
extends Node2D
## Chevalier : animation de course 8 frames (sprites fournis).
## Saut : frame 8 a la montee, frame 1 a la descente.

var on_ground := true
var gliding := false
var run_cycle := 0.0
var invincible := 0.0
var air_phase := 0

var _anim_t := 0.0
var _frames: Array[Texture2D] = []

## Cadrage original des fichiers (794x1123) utilise tel quel.
## Positionnement vertical cale sur les pieds de la frame de reference.
const CHAR_H := 140.0
const REF_BBOX_H := 795.0
const PIED_REF_Y := 955.0
const PIED_OFFSET := 8.0
const RUN_FPS := 12.0


func _ready() -> void:
	for i in 8:
		_frames.append(load("res://assets/decors/course_%d.png" % (i + 1)))


func _process(delta: float) -> void:
	if on_ground:
		_anim_t += delta
	if invincible > 0.0:
		invincible = maxf(0.0, invincible - delta)
	queue_redraw()


func _draw() -> void:
	if invincible > 0.0 and int(invincible * 10.0) % 2 == 0:
		return
	var frame := 0
	if not on_ground:
		frame = 7 if air_phase < 0 else 0
	else:
		frame = int(_anim_t * RUN_FPS) % _frames.size()
	var tex: Texture2D = _frames[frame]
	if tex == null:
		return

	# Ombre portee au sol
	var ground_local := ThemeMM.GROUND_Y - position.y
	var shadow_alpha := 0.35 * clampf(1.0 - (ThemeMM.GROUND_Y - position.y) / 400.0, 0.25, 1.0)
	_ellipse(Vector2(0, ground_local), 26, 7, Color(0, 0, 0, shadow_alpha))

	# Cadrage original des fichiers, echelle fixe pour toutes les frames.
	# Les pieds (repere vertical commun) sont poses sur le sol, legerement
	# enfonces dans l'herbe (PIED_OFFSET).
	var s := CHAR_H / REF_BBOX_H
	var img_size := tex.get_size() * s
	var pos := Vector2(-img_size.x / 2.0, PIED_OFFSET - PIED_REF_Y * s)
	draw_texture_rect(tex, Rect2(pos, img_size), false)


func _ellipse(center: Vector2, rx: float, ry: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 24:
		var a := TAU * float(i) / 24.0
		points.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(points, color)
