class_name MagicFX
extends Node2D
## Particules magiques : trainee de l'epee, dust du saut,
## explosions de reussite / echec, confettis de victoire.

var _particles: Array = []
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()


func _process(delta: float) -> void:
	for i in range(_particles.size() - 1, -1, -1):
		var p: Dictionary = _particles[i]
		p["life"] = float(p["life"]) - delta
		if float(p["life"]) <= 0.0:
			_particles.remove_at(i)
			continue
		p["vel"] = (p["vel"] as Vector2) + Vector2(0, float(p["gravity"])) * delta
		p["pos"] = (p["pos"] as Vector2) + (p["vel"] as Vector2) * delta
		p["rot"] = float(p["rot"]) + float(p["vr"]) * delta
	queue_redraw()


func _draw() -> void:
	for p in _particles:
		var alpha: float = clampf(float(p["life"]) / float(p["max_life"]), 0.0, 1.0)
		var col: Color = p["color"]
		col.a *= alpha
		var pos: Vector2 = p["pos"]
		var sz: float = p["size"]
		match String(p["shape"]):
			"star":
				_star(pos, sz, float(p["rot"]), col)
			"rect":
				draw_set_transform(pos, float(p["rot"]), Vector2.ONE)
				draw_rect(Rect2(-sz / 2.0, -sz / 4.0, sz, sz / 2.0), col)
				draw_set_transform_matrix(Transform2D.IDENTITY)
			"spark":
				draw_circle(pos, sz * 2.0, Color(col, col.a * 0.25))
				draw_circle(pos, sz, col)
			_:
				draw_circle(pos, sz, col)


func _star(pos: Vector2, r: float, rot: float, col: Color) -> void:
	var points := PackedVector2Array()
	for i in 10:
		var radius := r if i % 2 == 0 else r * 0.45
		var a := float(i) * PI / 5.0 - PI / 2.0 + rot
		points.append(pos + Vector2(cos(a), sin(a)) * radius)
	draw_colored_polygon(points, col)


# ---------- Spawns ----------

func _add(p: Dictionary) -> void:
	p["max_life"] = p["life"]
	_particles.append(p)


func dust(pos: Vector2, count: int) -> void:
	for i in count:
		_add({
			"pos": pos + Vector2(_rng.randf_range(-15, 15), _rng.randf_range(-10, 0)),
			"vel": Vector2(_rng.randf_range(-120, -40), _rng.randf_range(-160, -40)),
			"life": _rng.randf_range(0.3, 0.6), "size": _rng.randf_range(3, 7),
			"color": Color(0.71, 0.63, 0.80, 0.7), "gravity": 200.0,
			"shape": "circle", "rot": 0.0, "vr": 0.0,
		})


func trail(pos: Vector2) -> void:
	var col := ThemeMM.CYAN if _rng.randf() < 0.5 else Color("#a5f3fc")
	_add({
		"pos": pos + Vector2(_rng.randf_range(-50, -20), _rng.randf_range(-80, -30)),
		"vel": Vector2(_rng.randf_range(-260, -120), _rng.randf_range(-60, 60)),
		"life": _rng.randf_range(0.4, 0.8), "size": _rng.randf_range(1, 2.5),
		"color": col, "gravity": 60.0, "shape": "spark", "rot": 0.0, "vr": 0.0,
	})


func burst(pos: Vector2, colors: Array, count: int, speed: float, size_scale := 1.0) -> void:
	for i in count:
		var a := _rng.randf() * TAU
		var s := _rng.randf_range(speed * 0.3, speed)
		_add({
			"pos": pos,
			"vel": Vector2(cos(a), sin(a)) * s + Vector2(0, -100),
			"life": _rng.randf_range(0.5, 1.1), "size": _rng.randf_range(3, 7) * size_scale,
			"color": colors[_rng.randi() % colors.size()], "gravity": 400.0,
			"shape": "star" if _rng.randf() < 0.4 else "circle",
			"rot": _rng.randf() * TAU, "vr": _rng.randf_range(-6, 6),
		})


func confetti() -> void:
	var colors := [ThemeMM.OR, ThemeMM.ROSE, ThemeMM.CYAN, ThemeMM.VIOLET_CLAIR, ThemeMM.BLANC]
	for i in 80:
		_add({
			"pos": Vector2(_rng.randf() * ThemeMM.VIEW_W, _rng.randf_range(-200, -10)),
			"vel": Vector2(_rng.randf_range(-60, 60), _rng.randf_range(40, 160)),
			"life": _rng.randf_range(2.0, 4.0), "size": _rng.randf_range(4, 9),
			"color": colors[_rng.randi() % colors.size()], "gravity": 120.0,
			"shape": "rect", "rot": _rng.randf() * TAU, "vr": _rng.randf_range(-4, 4),
		})
