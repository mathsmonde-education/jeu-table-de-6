class_name FantasyBackground
extends Node2D
## Decor heroic fantasy en parallaxe : ciel nocturne, etoiles, lune, dragon,
## nuages, volcans en eruption, montagnes, arbres, colline et rochers.
## Entièrement dessine proceduralement dans _draw().

var scroll_speed := 60.0
var scroll_x := 0.0

var _t := 0.0
var _stars: Array = []
var _clouds: Array = []
var _rocks: Array = []
var _rng := RandomNumberGenerator.new()
var _dragon_x := 900.0
var _dragon_y := 160.0
var _tree_textures: Array[Texture2D] = []
var _back_trees: Array = []
var _front_trees: Array = []
var _period_back := 0.0
var _period_front := 0.0
var _tex_mountain_far: Texture2D
var _tex_mountain_near: Texture2D

const SKY_STOPS := [
	{"t": 0.0, "c": ThemeMM.VIOLET_NUIT},
	{"t": 0.35, "c": ThemeMM.VIOLET},
	{"t": 0.60, "c": ThemeMM.ROSE_NUIT},
	{"t": 0.80, "c": ThemeMM.ROSE},
	{"t": 1.0, "c": ThemeMM.ORANGE},
]


func _ready() -> void:
	_rng.seed = 20261221
	for i in 90:
		_stars.append({
			"x": _rng.randf() * ThemeMM.VIEW_W, "y": _rng.randf() * 380.0,
			"r": _rng.randf_range(0.5, 2.0), "tw": _rng.randf() * TAU,
			"speed": _rng.randf_range(0.01, 0.05),
		})
	for i in 7:
		_clouds.append({
			"x": _rng.randf() * ThemeMM.VIEW_W * 2.0, "y": _rng.randf_range(60, 260),
			"s": _rng.randf_range(0.6, 1.6), "speed": _rng.randf_range(0.05, 0.15),
		})
	for i in 20:
		_rocks.append({
			"x": i * 130.0 + _rng.randf_range(-30, 30),
			"s": _rng.randf_range(0.5, 1.2), "bush": _rng.randf() < 0.5,
		})
	for i in 15:
		_tree_textures.append(load("res://assets/arbres/arbre_%02d.png" % (i + 1)))
	_tex_mountain_far = load("res://assets/montagnes/montagne_loin.png")
	_tex_mountain_near = load("res://assets/montagnes/montagne_proche.png")

	# Deuxieme plan : arbres plus petits, SOMBRES (plus sombres que les
	# mountains), parallaxe intermediaire. Bases decalees en hauteur.
	_period_back = ThemeMM.VIEW_W + 600.0
	for i in 20:
		_back_trees.append({
			"x": _rng.randf() * _period_back,
			"tex": _rng.randi() % _tree_textures.size(),
			"s": _rng.randf_range(0.30, 0.55),
			"dy": _rng.randf_range(-5.0, 25.0),
		})
	# Premier plan : arbres plus grands, quasi noirs, parallaxe rapide,
	# bases variees dans la colline. Dessines dans le decor principal,
	# donc DERRIERE le chevalier (node separe ajoute apres le background).
	_period_front = ThemeMM.VIEW_W + 700.0
	for i in 12:
		_front_trees.append({
			"x": _rng.randf() * _period_front,
			"tex": _rng.randi() % _tree_textures.size(),
			"s": _rng.randf_range(0.65, 1.05),
			"dy": _rng.randf_range(0.0, 35.0),
		})


func _process(delta: float) -> void:
	_t += delta
	scroll_x += scroll_speed * delta
	_dragon_x -= (40.0 + scroll_speed * 0.05) * delta
	if _dragon_x < -150.0:
		_dragon_x = ThemeMM.VIEW_W + 150.0
		_dragon_y = _rng.randf_range(100, 260)
	queue_redraw()


func _draw() -> void:
	_draw_sky()
	_draw_stars()
	_draw_moon()
	_draw_dragon()
	_draw_clouds()
	# Montagnes lointaines (parallaxe lente, basses pour ne pas cacher le volcan)
	_draw_mountain_texture_layer(_tex_mountain_far, 0.10, ThemeMM.GROUND_Y - 45.0, 105.0)
	_draw_volcanoes()
	# Montagnes proches (parallaxe plus rapide)
	_draw_mountain_texture_layer(_tex_mountain_near, 0.26, ThemeMM.GROUND_Y - 2.0, 155.0)
	# Arbres du deuxieme plan (derriere la colline, plus sombres que les pics)
	_draw_tree_layer(_back_trees, _period_back, 0.38, Color("#2c1c52"),
		ThemeMM.GROUND_Y - 2.0)
	_draw_ground()
	_draw_rocks()
	# Arbres du premier plan (dans le decor principal : derriere le chevalier)
	_draw_tree_layer(_front_trees, _period_front, 0.60, Color("#0f0a1e"),
		ThemeMM.GROUND_Y + 6.0)


# ---------- Ciel ----------

func _draw_sky() -> void:
	var bands := 60
	var band_h := ThemeMM.GROUND_Y / bands
	for i in bands:
		var t := (float(i) + 0.5) / bands
		draw_rect(Rect2(0, i * band_h, ThemeMM.VIEW_W, band_h + 1),
			_sky_color(t))


func _sky_color(t: float) -> Color:
	for i in SKY_STOPS.size() - 1:
		var a: Dictionary = SKY_STOPS[i]
		var b: Dictionary = SKY_STOPS[i + 1]
		if t >= float(a["t"]) and t <= float(b["t"]):
			var k := (t - float(a["t"])) / (float(b["t"]) - float(a["t"]))
			return (a["c"] as Color).lerp(b["c"], k)
	return SKY_STOPS[SKY_STOPS.size() - 1]["c"]


func _draw_stars() -> void:
	for s in _stars:
		var x := fposmod(float(s["x"]) - scroll_x * float(s["speed"]), ThemeMM.VIEW_W)
		var tw := 0.5 + 0.5 * sin(_t * 2.0 + float(s["tw"]))
		draw_circle(Vector2(x, float(s["y"])), float(s["r"]), Color(1, 1, 1, tw * 0.8))


# ---------- Lune ----------

func _draw_moon() -> void:
	var center := Vector2(1010, 180)
	var r := 105.0
	for i in 5:
		var k := 1.0 + i * 0.28
		draw_circle(center, r * k, Color(0.99, 0.74, 0.45, 0.10 / (i + 1)))
	draw_circle(center, r, ThemeMM.LUNE)
	draw_circle(center + Vector2(-30, -30), r * 0.75, Color("#fed7aa"))
	var craters := [
		{"o": Vector2(-35, -20), "r": 18.0}, {"o": Vector2(25, 15), "r": 24.0},
		{"o": Vector2(10, -45), "r": 12.0}, {"o": Vector2(-15, 40), "r": 14.0},
		{"o": Vector2(45, -25), "r": 10.0},
	]
	for c in craters:
		draw_circle(center + (c["o"] as Vector2), float(c["r"]), Color(0.76, 0.47, 0.24, 0.35))


# ---------- Dragon ----------

func _draw_dragon() -> void:
	var flap := sin(_t * 8.0)
	var bob := sin(_t * 2.0) * 18.0
	draw_set_transform(Vector2(_dragon_x, _dragon_y + bob), 0.0, Vector2.ONE)
	var dark := Color("#1a0a2a")
	_ellipse(Vector2.ZERO, 26, 10, dark)
	_ellipse(Vector2(24, -4), 10, 7, dark)
	_poly([Vector2(-22, 0), Vector2(-45, -8 + flap * 4), Vector2(-58, 4),
		Vector2(-45, 2), Vector2(-22, 4)], dark)
	_poly([Vector2(-4, -4), Vector2(-20, -30 - flap * 14), Vector2(-34, -22 - flap * 10),
		Vector2(-20, -10), Vector2(-4, 2)], dark)
	_poly([Vector2(2, -4), Vector2(14, -28 - flap * 12), Vector2(26, -20 - flap * 8),
		Vector2(14, -8), Vector2(2, 2)], dark)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ---------- Nuages ----------

func _draw_clouds() -> void:
	for c in _clouds:
		var span := ThemeMM.VIEW_W + 400.0
		var x := fposmod(float(c["x"]) - scroll_x * float(c["speed"]), span) - 200.0
		_draw_cloud(Vector2(x, float(c["y"])), float(c["s"]))


func _draw_cloud(pos: Vector2, s: float) -> void:
	var col := Color(0.77, 0.71, 0.99, 0.45)
	draw_set_transform(pos, 0.0, Vector2(s, s))
	draw_circle(Vector2(-40, 0), 28, col)
	draw_circle(Vector2(0, -12), 36, col)
	draw_circle(Vector2(45, 0), 26, col)
	draw_circle(Vector2(10, 10), 30, col)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ---------- Volcans ----------

func _draw_volcanoes() -> void:
	var period := ThemeMM.VIEW_W + 900.0
	var offset := fposmod(scroll_x * 0.12, period)
	var x1 := 330.0 - offset
	if x1 < -450.0:
		x1 += period
	_draw_volcano_at(x1, ThemeMM.GROUND_Y - 40.0, 1.0)
	var x2 := x1 + period / 2.0
	if x2 > ThemeMM.VIEW_W + 450.0:
		x2 -= period
	_draw_volcano_at(x2, ThemeMM.GROUND_Y - 30.0, 0.6)


func _draw_volcano_at(x: float, base_y: float, s: float) -> void:
	draw_set_transform(Vector2(x, base_y), 0.0, Vector2(s, s))
	# Montagne
	var rock := PackedVector2Array([
		Vector2(-190, 0), Vector2(-60, -290), Vector2(-30, -300),
		Vector2(30, -300), Vector2(60, -290), Vector2(190, 0),
	])
	draw_colored_polygon(rock, ThemeMM.VIOLET_NUIT)
	# Crestere et lave
	_ellipse(Vector2(0, -298), 34, 10, Color("#2a0a4a"))
	_ellipse(Vector2(0, -298), 26, 7, ThemeMM.ORANGE)
	_ellipse(Vector2(0, -298), 14, 4, ThemeMM.OR)
	# Coulee de lave
	var lave := PackedVector2Array()
	for i in 13:
		var t := float(i) / 12.0
		lave.append(Vector2(lerpf(-10, -110, t) + sin(t * 6.0) * 12.0, lerpf(-295, 0, t)))
	draw_polyline(lave, Color("#ea580c"), 5.0, true)
	draw_polyline(lave, ThemeMM.OR, 2.0, true)
	# Eruption
	for i in 14:
		var pt := fposmod(_t * 0.6 + i * 0.37, 1.0)
		var px := sin(i * 12.9) * 30.0 * pt
		var py := -300.0 - pt * 180.0
		var col := ThemeMM.OR if i % 3 == 0 else (ThemeMM.ORANGE if i % 3 == 1 else ThemeMM.VIOLET_PALE)
		draw_circle(Vector2(px, py), 4.0 * (1.0 - pt * 0.5), Color(col, 1.0 - pt))
	# Fumee
	for i in 5:
		var pt := fposmod(_t * 0.25 + i * 0.2, 1.0)
		draw_circle(Vector2(sin(i * 7.0 + _t) * 40.0 * pt, -320.0 - pt * 200.0),
			30.0 + pt * 50.0, Color(0.30, 0.11, 0.58, (1.0 - pt) * 0.25))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ---------- Montagnes (massif fourni, tuile parallaxe) ----------

func _draw_mountain_texture_layer(tex: Texture2D, parallax: float, base_y: float, height: float) -> void:
	if tex == null:
		return
	var s := height / tex.get_height()
	var tw := tex.get_width() * s
	var gap := 90.0
	var period := tw + gap
	var offset := fposmod(scroll_x * parallax, period)
	var x := -offset - tw
	var tile := 0
	while x < ThemeMM.VIEW_W + tw:
		# Flip horizontal alterne pour varier l'apparence des massifs
		if tile % 2 == 0:
			draw_set_transform(Vector2(x + tw, 0), 0.0, Vector2(-1, 1))
			draw_texture_rect(tex, Rect2(0, base_y - height, tw, height), false)
			draw_set_transform_matrix(Transform2D.IDENTITY)
		else:
			draw_texture_rect(tex, Rect2(x, base_y - height, tw, height), false)
		x += period
		tile += 1


# ---------- Arbres (sprites extraits du SVG fourni) ----------

func _draw_tree_layer(trees: Array, period: float, parallax: float, color: Color, base_y: float) -> void:
	for t in trees:
		var x := fposmod(float(t["x"]) - scroll_x * parallax, period) - 300.0
		var tex: Texture2D = _tree_textures[int(t["tex"])]
		var s := float(t["s"])
		var size := tex.get_size() * s
		if x < -size.x - 50.0 or x > ThemeMM.VIEW_W + 50.0:
			continue
		var pos := Vector2(x, base_y + float(t["dy"]) - size.y)
		draw_texture_rect(tex, Rect2(pos, size), false, color)


# ---------- Sol ----------

func _draw_ground() -> void:
	draw_rect(Rect2(0, ThemeMM.GROUND_Y, ThemeMM.VIEW_W, ThemeMM.VIEW_H - ThemeMM.GROUND_Y), ThemeMM.SOL)
	var offset := fposmod(scroll_x, 24.0)
	var grass := PackedVector2Array()
	var gold := PackedVector2Array()
	var x := -24.0
	while x < ThemeMM.VIEW_W + 24.0:
		var h := 8.0 + sin((x + offset) * 0.3) * 4.0
		grass.append(Vector2(x - offset, ThemeMM.GROUND_Y))
		grass.append(Vector2(x - offset + 4, ThemeMM.GROUND_Y - h))
		var h2 := 14.0 + sin((x + offset) * 0.2) * 6.0
		gold.append(Vector2(x - offset + 12, ThemeMM.GROUND_Y))
		gold.append(Vector2(x - offset + 16, ThemeMM.GROUND_Y - h2))
		x += 24.0
	# Segments independants : on dessine ligne par ligne
	for i in range(0, grass.size(), 2):
		draw_line(grass[i], grass[i + 1], Color("#3b0764"), 3.0, true)
	for i in range(0, gold.size(), 2):
		draw_line(gold[i], gold[i + 1], Color(0.98, 0.75, 0.16, 0.25), 2.0, true)


# ---------- Rochers et buissons ----------

func _draw_rocks() -> void:
	var total := 20.0 * 130.0
	for r in _rocks:
		var x := fposmod(float(r["x"]) - scroll_x + total, total) - 80.0
		var pos := Vector2(x, ThemeMM.GROUND_Y)
		var s := float(r["s"])
		if bool(r["bush"]):
			draw_set_transform(pos, 0.0, Vector2(s, s))
			var bush_col := Color("#14202e")
			draw_circle(Vector2(-10, -8), 12, bush_col)
			draw_circle(Vector2(6, -12), 14, bush_col)
			draw_circle(Vector2(16, -6), 10, bush_col)
		else:
			draw_set_transform(pos, 0.0, Vector2(s, s))
			draw_colored_polygon(PackedVector2Array([
				Vector2(-20, 0), Vector2(-14, -16), Vector2(0, -22),
				Vector2(14, -14), Vector2(20, 0)]), Color("#2a1a3e"))
			draw_colored_polygon(PackedVector2Array([
				Vector2(-14, -16), Vector2(0, -22), Vector2(4, -12)]),
				Color(0.66, 0.33, 0.97, 0.25))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ---------- Helpers ----------

func _ellipse(center: Vector2, rx: float, ry: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 32:
		var a := TAU * float(i) / 32.0
		points.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(points, color)


func _poly(points: Array, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array(points), color)
