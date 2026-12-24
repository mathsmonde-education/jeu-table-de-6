class_name GameMM
extends Node2D
## Runner de la table de 6 : le chevalier court vers la droite.
## Un calcul s'affiche, 3 diamants avec reponses apparaissent :
## il faut toucher la bonne reponse et sauter par-dessus les mauvaises.
## Espace / clic / tactile pour sauter, maintenir en l'air pour planer.

signal finished(victory: bool, final_score: int)

const PLAYER_X := 300.0
const GRAVITY := 2200.0
const GLIDE_GRAVITY := 700.0
const JUMP_VY := -1100.0
const MAX_FALL := 1100.0
const GLIDE_MAX_FALL := 220.0
const DIAMOND_GAP := 300.0
const FLOAT_Y := ThemeMM.GROUND_Y - 90.0

var niveau_index := 0
var niveau: Dictionary = {}
var score := 0
var lives := 3
var combo := 0
var questions_done := 0
var state := "playing"

var player_y := ThemeMM.GROUND_Y
var player_vy := 0.0
var on_ground := true
var gliding := false
var jump_held := false
var jump_queued := false
var invincible := 0.0
var run_cycle := 0.0

var bg: FantasyBackground
var knight: Knight
var fx: MagicFX
var hud: GameHUD
var diamonds: Array[AnswerDiamond] = []
var current_question: Dictionary = {}
var wave_active := false
var spawn_timer := 0.5

var _trail_timer := 0.0
var _shake := 0.0
var _flash := 0.0
var _flash_max := 0.35
var _flash_color := Color.WHITE
var _flash_rect: ColorRect
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	niveau = ThemeMM.NIVEAUX[niveau_index]
	lives = int(niveau["lives"])

	bg = FantasyBackground.new()
	bg.scroll_speed = float(niveau["speed"])
	add_child(bg)

	knight = Knight.new()
	knight.position = Vector2(PLAYER_X, player_y)
	add_child(knight)

	fx = MagicFX.new()
	add_child(fx)

	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	hud = GameHUD.new()
	hud.max_lives = lives
	layer.add_child(hud)
	_flash_rect = ColorRect.new()
	_flash_rect.position = Vector2.ZERO
	_flash_rect.size = Vector2(ThemeMM.VIEW_W, ThemeMM.VIEW_H)
	_flash_rect.color = Color(0, 0, 0, 0)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_flash_rect)

	Audio.play_music()


func _process(delta: float) -> void:
	if state != "playing":
		return
	_update_player(delta)
	_update_waves(delta)
	_update_diamonds(delta)

	_trail_timer -= delta
	if _trail_timer <= 0.0:
		fx.trail(knight.position + Vector2(0, -50))
		_trail_timer = 0.02

	if _shake > 0.0:
		_shake = maxf(0.0, _shake - delta)
		position = Vector2(_rng.randf_range(-8, 8), _rng.randf_range(-8, 8)) * _shake * 2.0
	else:
		position = Vector2.ZERO

	if _flash > 0.0:
		_flash = maxf(0.0, _flash - delta)
		_flash_rect.color = Color(_flash_color.r, _flash_color.g, _flash_color.b,
			_flash_color.a * (_flash / _flash_max))
	else:
		_flash_rect.color = Color(0, 0, 0, 0)

	_update_hud()


# ---------- Joueur ----------

func _update_player(delta: float) -> void:
	if jump_queued and on_ground:
		player_vy = JUMP_VY
		on_ground = false
		Audio.sfx("jump")
		fx.dust(Vector2(PLAYER_X, ThemeMM.GROUND_Y), 8)
	jump_queued = false

	gliding = jump_held and not on_ground and player_vy > 0.0
	var gravity := GLIDE_GRAVITY if gliding else GRAVITY
	var max_fall := GLIDE_MAX_FALL if gliding else MAX_FALL
	player_vy = minf(player_vy + gravity * delta, max_fall)
	player_y += player_vy * delta
	if player_y >= ThemeMM.GROUND_Y:
		if not on_ground:
			fx.dust(Vector2(PLAYER_X, ThemeMM.GROUND_Y), 6)
		player_y = ThemeMM.GROUND_Y
		player_vy = 0.0
		on_ground = true
		gliding = false

	if on_ground:
		run_cycle += delta * 12.0
	if invincible > 0.0:
		invincible = maxf(0.0, invincible - delta)

	knight.position = Vector2(PLAYER_X, player_y)
	knight.on_ground = on_ground
	knight.gliding = gliding
	knight.air_phase = 0 if on_ground else (-1 if player_vy < 0.0 else 1)
	knight.run_cycle = run_cycle
	knight.invincible = invincible


func _unhandled_input(event: InputEvent) -> void:
	if state != "playing":
		return
	if event is InputEventKey:
		if event.keycode in [KEY_SPACE, KEY_UP, KEY_W]:
			if event.pressed and not event.echo:
				_press()
			elif not event.pressed:
				_release()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_press()
		else:
			_release()
	elif event is InputEventScreenTouch:
		if event.pressed:
			_press()
		else:
			_release()


func _press() -> void:
	if not jump_held:
		jump_queued = true
	jump_held = true


func _release() -> void:
	jump_held = false


# ---------- Vagues de diamants ----------

func _update_waves(delta: float) -> void:
	if wave_active:
		return
	spawn_timer -= delta
	if spawn_timer <= 0.0:
		_spawn_wave()
		spawn_timer = float(niveau["spawn"])


func _spawn_wave() -> void:
	current_question = QuizMM.generate(niveau)
	wave_active = true
	var start_x := ThemeMM.VIEW_W + 80.0
	var answers: Array = current_question["answers"]
	for i in answers.size():
		var d := AnswerDiamond.new()
		d.answer = int(answers[i])
		d.correct = d.answer == int(current_question["answer"])
		d.position = Vector2(start_x + i * DIAMOND_GAP, FLOAT_Y)
		add_child(d)
		diamonds.append(d)
	Audio.sfx("diamond")


func _update_diamonds(delta: float) -> void:
	var speed := float(niveau["diamond_speed"])
	var missed_correct := false
	for i in range(diamonds.size() - 1, -1, -1):
		var d := diamonds[i]
		d.position.x -= speed * delta
		if invincible <= 0.0 and _collides(d):
			if d.correct:
				_on_correct(d)
				return
			_on_wrong(d)
			continue
		if d.position.x < -100.0:
			diamonds.remove_at(i)
			if d.correct and wave_active:
				missed_correct = true
			d.queue_free()
	if missed_correct and wave_active:
		_on_missed()
	if wave_active and diamonds.is_empty():
		wave_active = false
		current_question = {}


func _collides(d: AnswerDiamond) -> bool:
	var center := Vector2(PLAYER_X, player_y - 60.0)
	var hit := d.size + 30.0
	return absf(d.position.x - center.x) < hit and absf(d.position.y - center.y) < hit + 20.0


# ---------- Issues d'une question ----------

func _on_correct(d: AnswerDiamond) -> void:
	combo += 1
	score += 100 + combo * 25
	questions_done += 1
	Audio.sfx("correct")
	fx.burst(d.position, [ThemeMM.OR, Color("#fde68a"), ThemeMM.CYAN, ThemeMM.BLANC], 30, 380.0)
	# Particules deux fois plus petites en plus
	fx.burst(d.position, [ThemeMM.OR, ThemeMM.CYAN, ThemeMM.BLANC], 30, 380.0, 0.5)
	_flash = 0.25
	_flash_max = 0.25
	_flash_color = Color(0.98, 0.75, 0.16, 0.25)
	for other in diamonds:
		if other != d:
			fx.burst(other.position, [ThemeMM.VIOLET_CLAIR, ThemeMM.VIOLET_PALE], 8, 150.0)
	_clear_wave()
	if questions_done >= int(niveau["questions"]):
		_win()


func _on_wrong(d: AnswerDiamond) -> void:
	combo = 0
	lives -= 1
	invincible = 1.6
	_shake = 0.4
	_flash = 0.35
	_flash_max = 0.35
	_flash_color = Color(0.94, 0.27, 0.27, 0.35)
	Audio.sfx("wrong")
	Audio.sfx("hit")
	fx.burst(d.position, [Color("#ef4444"), Color("#f87171"), Color("#7f1d1d")], 24, 320.0)
	# Particules deux fois plus petites en plus
	fx.burst(d.position, [Color("#ef4444"), Color("#f87171")], 24, 320.0, 0.5)
	diamonds.erase(d)
	d.queue_free()
	if lives <= 0:
		_lose()


func _on_missed() -> void:
	combo = 0
	for d in diamonds:
		fx.burst(d.position, [ThemeMM.GRIS, Color("#64748b")], 6, 100.0)
		fx.burst(d.position, [ThemeMM.GRIS, Color("#64748b")], 6, 100.0, 0.5)
	_clear_wave()


func _clear_wave() -> void:
	for d in diamonds:
		d.queue_free()
	diamonds.clear()
	wave_active = false
	current_question = {}


func _lose() -> void:
	state = "over"
	Audio.sfx("gameover")
	Audio.stop_music()
	Store.save_score(niveau_index, score)
	finished.emit(false, score)


func _win() -> void:
	state = "over"
	Audio.sfx("victory")
	Audio.stop_music()
	Store.save_score(niveau_index, score)
	Store.unlock_next(niveau_index, ThemeMM.NIVEAUX.size())
	fx.confetti()
	finished.emit(true, score)


func _update_hud() -> void:
	hud.score = score
	hud.lives = lives
	hud.combo = combo
	if wave_active and not current_question.is_empty():
		hud.question_text = "6 x %d = ?" % int(current_question["mult"])
	else:
		hud.question_text = ""
