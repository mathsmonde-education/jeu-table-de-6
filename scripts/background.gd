class_name FantasyBackground
extends Node2D
## Decor heroic fantasy en parallaxe : ciel nocturne, etoiles, lune, dragon,
## nuages, volcans, montagnes, arbres, colline et rochers.
## Sprites fournis integres, animations et particules procedurales.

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
var _period_grass := 0.0
var _grass: Array = []
var _tex_mountain_far: Texture2D
var _tex_mountain_near: Texture2D
var _tex_moon: Texture2D
var _tex_dragon: Texture2D
var _tex_volcano: Texture2D
var _cloud_textures: Array[Texture2D] = []
var _rock_textures: Array[Texture2D] = []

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
	for i in 10:
		_clouds.append({
			"x": _rng.randf() * ThemeMM.VIEW_W * 2.0, "y": _rng.randf_range(60, 260),
			"s": _rng.randf_range(0.35, 0.75), "speed": _rng.randf_range(0.05, 0.15),
			"tex": i % 8,
		})
	# Moitie des rochers au sol, moitie en premier plan : repartis
	# aleatoirement entre le bas de l'ecran et la ligne de sol.
	for i in 20:
		if i < 10:
			_rocks.append({
				"x": i * 130.0 + _rng.randf_range(-30, 30),
				"s": _rng.randf_range(0.25, 0.5),
				"tex": _rng.randi() % 9, "front": false, "y": 0.0,
			})
		else:
			_rocks.append({
				"x": _rng.randf() * (ThemeMM.VIEW_W + 400.0),
				"s": _rng.randf_range(0.5, 0.9),
				"tex": _rng.randi() % 9, "front": true,
				"y": _rng.randf_range(ThemeMM.GROUND_Y + 30.0, ThemeMM.VIEW_H - 70.0),
			})
	for i in 15:
		_tree_textures.append(load("res://assets/arbres/arbre_%02d.png" % (i + 1)))
	_tex_mountain_far = load("res://assets/montagnes/montagne_loin.png")
	_tex_mountain_near = load("res://assets/montagnes/montagne_proche.png")
	_tex_moon = load("res://assets/decors/lune.png")
	_tex_dragon = load("res://assets/decors/dragon.png")
	_tex_volcano = load("res://assets/decors/volcan.png")
	for i in 8:
		_cloud_textures.append(load("res://assets/decors/nuage_%02d.png" % (i + 1)))
	for i in 9:
		_rock_textures.append(load("res://assets/decors/rocher_%02d.png" % (i + 1)))

	# Herbes : nombreux brins pointus de longueurs varyées, positions stables.
	_period_grass = ThemeMM.VIEW_W + 400.0
	for i in 220:
		_grass.append({
			"x": _rng.randf() * _period_grass,
			"h": _rng.randf_range(6.0, 26.0),
			"w": _rng.randf_range(1.5, 3.5),
			"lean": _rng.randf_range(-4.0, 4.0),
			"gold": _rng.randf() < 0.22,
		})
	# Deuxieme plan : arbres plus petits, SOMBRES (plus sombres que les
	# mountains), parallaxe intermediaire. Bases sur la ligne de sol.
	_period_back = ThemeMM.VIEW_W + 600.0
	for i in 20:
		_back_trees.append({
			"x": _rng.randf() * _period_back,
			"tex": _rng.randi() % _tree_textures.size(),
			"s": _rng.randf_range(0.30, 0.55),
			"dy": 0.0,
		})
	# Premier plan : arbres plus grands, quasi noirs, parallaxe rapide.
	# Bases sur la ligne de sol. Dessines dans le decor principal,
	# donc DERRIERE le chevalier et derriere les rochers.
	_period_front = ThemeMM.VIEW_W + 700.0
	for i in 12:
		_front_trees.append({
			"x": _rng.randf() * _period_front,
			"tex": _rng.randi() % _tree_textures.size(),
			"s": _rng.randf_range(0.65, 1.05),
			"dy": 0.0,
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
	_draw_clouds()
	# Dragon toujours devant les nuages
	_draw_dragon()
	# Montagnes lointaines (parallaxe tres lente, grosses avec base basse)
	_draw_mountain_texture_layer(_tex_mountain_far, 0.05, ThemeMM.GROUND_Y - 20.0, 160.0)
	# Montagnes proches (parallaxe reduite)
	_draw_mountain_texture_layer(_tex_mountain_near, 0.12, ThemeMM.GROUND_Y + 15.0, 240.0)
	# Volcans dessines apres les montagnes pour rester visibles
	_draw_volcanoes()
	# Arbres des deux plans : bases sur la ligne de sol, jamais en dessous.
	# Dessines avant le sol et les rochers : toujours derriere les rochers.
	_draw_tree_layer(_back_trees, _period_back, 0.38, Color("#2c1c52"),
		ThemeMM.GROUND_Y)
	_draw_tree_layer(_front_trees, _period_front, 0.60, Color("#0f0a1e"),
		ThemeMM.GROUND_Y)
	_draw_ground()
	_draw_rocks()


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


# ---------- Lune (texture fournie + halo) ----------

func _draw_moon() -> void:
	var center := Vector2(1010, 180)
	var r := 105.0
	for i in 5:
		var k := 1.0 + i * 0.28
		draw_circle(center, r * k, Color(0.75, 0.85, 1.0, 0.10 / (i + 1)))
	if _tex_moon != null:
		draw_texture_rect(_tex_moon, Rect2(center - Vector2(r, r), Vector2(r * 2, r * 2)), false)


# ---------- Dragon (texture fournie, vole vers la gauche) ----------

func _draw_dragon() -> void:
	if _tex_dragon == null:
		return
	var bob := sin(_t * 2.0) * 18.0
	var flap := 1.0 + 0.10 * sin(_t * 8.0)
	var size := _tex_dragon.get_size() * 0.55
	size.y *= flap
	# Le dragon fourni est oriente vers la droite : flip pour voler a gauche.
	draw_set_transform(Vector2(_dragon_x, _dragon_y + bob), 0.0, Vector2(-1, 1))
	draw_texture_rect(_tex_dragon, Rect2(-size.x / 2.0, -size.y / 2.0, size.x, size.y), false)
	draw_set_transform_matrix(Transform2D.IDENTITY)


# ---------- Nuages (sprites fournis) ----------

func _draw_clouds() -> void:
	for c in _clouds:
		var span := ThemeMM.VIEW_W + 400.0
		var x := fposmod(float(c["x"]) - scroll_x * float(c["speed"]), span) - 200.0
		var tex: Texture2D = _cloud_textures[int(c["tex"])]
		var size := tex.get_size() * float(c["s"])
		draw_texture_rect(tex, Rect2(x, float(c["y"]), size.x, size.y), false)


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
	if _tex_volcano == null:
		return
	var size := _tex_volcano.get_size() * s
	# Base du volcan alignee sur base_y
	draw_texture_rect(_tex_volcano, Rect2(x - size.x / 2.0, base_y - size.y, size.x, size.y), false)
	# Cratere en haut de la texture pour les particules
	var crater := Vector2(x, base_y - size.y * 0.93)
	# Eruption : petites particules (x4)
	for i in 56:
		var pt := fposmod(_t * 0.6 + i * 0.0925, 1.0)
		var px := crater.x + sin(i * 12.9) * 30.0 * pt * s
		var py := crater.y - pt * 180.0 * s
		var col := ThemeMM.OR if i % 3 == 0 else (ThemeMM.ORANGE if i % 3 == 1 else ThemeMM.VIOLET_PALE)
		draw_circle(Vector2(px, py), 4.0 * (1.0 - pt * 0.5) * s, Color(col, 1.0 - pt))
	# Fumee : nuages (x4)
	for i in 20:
		var pt := fposmod(_t * 0.25 + i * 0.05, 1.0)
		draw_circle(Vector2(crater.x + sin(i * 7.0 + _t) * 40.0 * pt * s, crater.y - 20.0 * s - pt * 200.0 * s),
			(30.0 + pt * 50.0) * s, Color(0.30, 0.11, 0.58, (1.0 - pt) * 0.25))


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
	_draw_grass()


func _draw_grass() -> void:
	# Brins d'herbe en triangles pointus, longueurs et inclinaisons variees.
	for g in _grass:
		var x := fposmod(float(g["x"]) - scroll_x, _period_grass) - 100.0
		if x < -20.0 or x > ThemeMM.VIEW_W + 20.0:
			continue
		var h := float(g["h"])
		var w := float(g["w"])
		var tip := Vector2(x + float(g["lean"]), ThemeMM.GROUND_Y - h)
		var col := Color(0.98, 0.75, 0.16, 0.35) if bool(g["gold"]) else Color("#3b0764")
		draw_colored_polygon(PackedVector2Array([
			Vector2(x - w, ThemeMM.GROUND_Y + 2.0),
			Vector2(x + w, ThemeMM.GROUND_Y + 2.0),
			tip]), col)


# ---------- Rochers (sprites fournis, sol + premier plan) ----------

func _draw_rocks() -> void:
	for r in _rocks:
		var tex: Texture2D = _rock_textures[int(r["tex"])]
		var size := tex.get_size() * float(r["s"])
		var x := 0.0
		var y := 0.0
		if bool(r["front"]):
			# Premier plan : parallaxe rapide, position verticale aleatoire
			var period := ThemeMM.VIEW_W + 400.0
			x = fposmod(float(r["x"]) - scroll_x * 1.25, period) - 200.0
			y = float(r["y"])
		else:
			var total := 10.0 * 130.0
			x = fposmod(float(r["x"]) - scroll_x + total, total) - 80.0
			y = ThemeMM.GROUND_Y + 4.0 - size.y
		if x < -size.x or x > ThemeMM.VIEW_W + 20.0:
			continue
		draw_texture_rect(tex, Rect2(x, y, size.x, size.y), false)
