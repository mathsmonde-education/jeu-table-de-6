class_name Knight
extends Node2D
## Chevalier enfant du runner : course, saut, plane.
## Cape rouge au vent, epee magique cyan, ecuson "6". Dessine proceduralement.

var on_ground := true
var gliding := false
var run_cycle := 0.0
var invincible := 0.0

var _t := 0.0


func _process(delta: float) -> void:
	_t += delta
	if invincible > 0.0:
		invincible = maxf(0.0, invincible - delta)
	queue_redraw()


func _draw() -> void:
	if invincible > 0.0 and int(invincible * 10.0) % 2 == 0:
		return

	# Ombre portee au sol
	var ground_local := ThemeMM.GROUND_Y - position.y
	var shadow_alpha := 0.35 * clampf(1.0 - (ThemeMM.GROUND_Y - position.y) / 400.0, 0.25, 1.0)
	_ellipse(Vector2(0, ground_local), 30, 8, Color(0, 0, 0, shadow_alpha))

	var running := on_ground
	var bob := absf(sin(run_cycle)) * 4.0 if running else 0.0
	var base := Transform2D(0.0, Vector2(0, -bob))
	var leg_a := sin(run_cycle) * 0.9 if running else 0.0
	var leg_b := sin(run_cycle + PI) * 0.9 if running else 0.0

	# Jambe arriere
	if running:
		_draw_leg(base * Transform2D(leg_b * 0.5, Vector2(0, -45)), ThemeMM.ARMURE_FONCE, Color("#0f172a"))
	else:
		_draw_leg_tucked(base * Transform2D(0.0, Vector2(0, -45)), ThemeMM.ARMURE_FONCE, Color("#0f172a"), true)
	# Cape
	_draw_cape(base)
	# Corps
	_draw_body(base)
	# Jambe avant
	if running:
		_draw_leg(base * Transform2D(leg_a * 0.5, Vector2(0, -45)), ThemeMM.ARMURE, ThemeMM.ARMURE_FONCE)
	else:
		_draw_leg_tucked(base * Transform2D(0.0, Vector2(0, -45)), ThemeMM.ARMURE, ThemeMM.ARMURE_FONCE, false)
	# Tete
	_draw_head(base)
	# Bras + epee magique
	_draw_arm_sword(base)

	draw_set_transform_matrix(Transform2D.IDENTITY)


func _draw_leg(xform: Transform2D, color: Color, dark: Color) -> void:
	draw_set_transform_matrix(xform)
	draw_rect(Rect2(-7, 0, 14, 42), color)
	draw_rect(Rect2(-9, 36, 18, 10), dark)


func _draw_leg_tucked(xform: Transform2D, color: Color, dark: Color, back: bool) -> void:
	# Posture de saut : cuisse vers l'avant, mollet replie sous le genou.
	var thigh_angle := -0.85 if back else -1.15
	var thigh := xform * Transform2D(thigh_angle, Vector2.ZERO)
	draw_set_transform_matrix(thigh)
	draw_rect(Rect2(-7, 0, 14, 26), color)
	var shin := thigh * Transform2D(2.0, Vector2(0, 24))
	draw_set_transform_matrix(shin)
	draw_rect(Rect2(-6, 0, 12, 22), color.darkened(0.12))
	draw_rect(Rect2(-8, 18, 16, 9), dark)


func _draw_cape(base: Transform2D) -> void:
	var wave := sin(run_cycle * 0.8 + _t * 3.0) * 6.0
	var wave2 := sin(run_cycle * 0.8 + _t * 3.0 + 1.0) * 8.0
	var lift := -20.0 if gliding else (-6.0 if on_ground else -14.0)
	var att := Vector2(-12, -78)
	var pts := PackedVector2Array()
	pts.append(att)
	pts.append_array(_quad(att, att + Vector2(-40 + wave, 10 + lift),
		att + Vector2(-62 + wave2, 48 + lift)))
	pts.append_array(_quad(att + Vector2(-62 + wave2, 48 + lift),
		att + Vector2(-40 + wave, 40 + lift), att + Vector2(-30, 56 + lift * 0.5)))
	pts.append_array(_quad(att + Vector2(-30, 56 + lift * 0.5),
		att + Vector2(-16, 40), att + Vector2(0, 30)))
	draw_set_transform_matrix(base)
	draw_colored_polygon(pts, ThemeMM.CAPE)
	var edge := PackedVector2Array()
	for i in range(1, pts.size()):
		edge.append(pts[i])
	draw_polyline(edge, ThemeMM.OR, 2.0, true)


func _draw_body(base: Transform2D) -> void:
	draw_set_transform_matrix(base)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-14, -80), Vector2(14, -80), Vector2(12, -42), Vector2(-12, -42),
	]), ThemeMM.ARMURE)
	draw_rect(Rect2(-13, -52, 26, 5), ThemeMM.OR)
	draw_circle(Vector2(0, -66), 7, ThemeMM.VIOLET_CLAIR)
	_draw_text_centered("6", Vector2(0, -65), 10, ThemeMM.OR)


func _draw_head(base: Transform2D) -> void:
	draw_set_transform_matrix(base)
	draw_circle(Vector2(2, -94), 13, ThemeMM.PEAU)
	# Cheveux
	draw_arc(Vector2(2, -94), 12, PI * 0.85, PI * 2.15, 20, ThemeMM.CHEVEUX, 7.0, true)
	draw_circle(Vector2(-8, -96), 6, ThemeMM.CHEVEUX)
	# OEil
	draw_circle(Vector2(8, -94), 2, ThemeMM.ARMURE_FONCE)
	# Bandeau magique
	draw_arc(Vector2(2, -94), 13, PI * 1.1, PI * 1.9, 16, ThemeMM.VIOLET_CLAIR, 3.0, true)


func _draw_arm_sword(base: Transform2D) -> void:
	var arm_swing := sin(run_cycle + PI) * 0.3 if on_ground else -0.5
	var arm := base * Transform2D(arm_swing, Vector2(10, -70))
	draw_set_transform_matrix(arm)
	draw_rect(Rect2(-5, 0, 10, 26), ThemeMM.ARMURE)
	draw_circle(Vector2(0, 28), 6, ThemeMM.PEAU)

	var glow := 0.7 + 0.3 * sin(_t * 6.0)
	var sword := arm * Transform2D(-0.9, Vector2(0, 28))
	draw_set_transform_matrix(sword)
	# Halo de l'epee magique
	draw_colored_polygon(PackedVector2Array([
		Vector2(-9, 0), Vector2(-7, -62), Vector2(0, -78),
		Vector2(7, -62), Vector2(9, 0)]), Color(0.4, 0.91, 0.98, 0.25 * glow))
	# Lame
	draw_colored_polygon(PackedVector2Array([
		Vector2(-4, 0), Vector2(-3, -62), Vector2(0, -72),
		Vector2(3, -62), Vector2(4, 0)]), ThemeMM.CYAN)
	draw_line(Vector2(0, -4), Vector2(0, -66), ThemeMM.CYAN_PALE, 2.0, true)
	# Garde, poignee, pommelle
	draw_rect(Rect2(-10, -4, 20, 5), ThemeMM.OR)
	draw_rect(Rect2(-3, 0, 6, 12), ThemeMM.CHEVEUX)
	draw_circle(Vector2(0, 14), 4, ThemeMM.OR)


func _draw_text_centered(text: String, pos: Vector2, font_size: int, color: Color) -> void:
	var font := ThemeMM.FONT_TITRE
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_string(font, pos + Vector2(-w / 2.0, font_size * 0.35), text,
		HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


func _quad(p0: Vector2, p1: Vector2, p2: Vector2, steps: int = 8) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in range(steps + 1):
		var t := float(i) / float(steps)
		out.append(p0 * (1.0 - t) * (1.0 - t) + p1 * 2.0 * (1.0 - t) * t + p2 * t * t)
	return out


func _ellipse(center: Vector2, rx: float, ry: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 24:
		var a := TAU * float(i) / 24.0
		points.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(points, color)
