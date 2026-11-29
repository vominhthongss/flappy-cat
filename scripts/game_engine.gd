class_name GameEngine
extends RefCounted
## Port of src/game/engine.ts (BambooCatEngine). Gameplay values are 1:1.

signal snapshot_changed(snap: Dictionary)

enum State { TITLE_MENU, READY, PLAYING, PAUSED, GAME_OVER }
enum PK { DUST, LEAF, SPARKLE, STAR, FIREFLY }

const HIGH_SCORE_KEY := "bamboo_cat_high_score_v1"
const SKIN_STORAGE_KEY := "bamboo_cat_skin_v1"

const VIRTUAL_HEIGHT := 270
const GROUND_HEIGHT := 34
const PLAYABLE_HEIGHT := VIRTUAL_HEIGHT - GROUND_HEIGHT # 236

const GRAVITY := 690.0
const JUMP_VELOCITY := -210.0
const MAX_FALL_SPEED := 320.0
const PIPE_WIDTH := 26
const CAT_HITBOX_HALF_W := 6.5
const CAT_HITBOX_HALF_H := 5.5
const PARTICLE_POOL_SIZE := 120
const MAX_REVIVES_PER_RUN := 1
const REVIVE_INVINCIBLE_DURATION := 1.5

# Original web build clamps width to [210, 660]. The lower bound is reduced so
# the playfield fills portrait phone screens without distortion.
const MIN_VIRTUAL_WIDTH := 110
const MAX_VIRTUAL_WIDTH := 660


class Cat:
	var x := 112.0
	var y := 0.0
	var vy := 0.0
	var rotation := 0.0
	var scale_x := 1.0
	var scale_y := 1.0
	var flap_timer := 0.0
	var blink_timer := 0.0
	var is_dead := false


class LeafDeco:
	var offset_y := 0
	var side := 1
	var variant := 0


class Pipe:
	var id := 0
	var x := 0.0
	var width := 26
	var gap_y := 0.0
	var base_gap_y := 0.0
	var gap_height := 0
	var passed := false
	var is_moving := false
	var move_amp := 0.0
	var move_speed := 0.0
	var move_phase := 0.0
	var top_leaves: Array = []
	var bottom_leaves: Array = []


class Fish:
	var id := 0
	var x := 0.0
	var y := 0.0
	var base_y := 0.0
	var phase := 0.0
	var collected := false


class Particle:
	var active := false
	var kind := 0
	var x := 0.0
	var y := 0.0
	var vx := 0.0
	var vy := 0.0
	var life := 0.0
	var max_life := 1.0
	var size := 2.0
	var color := Color.WHITE
	var gravity := 0.0
	var phase := 0.0


class Cloud:
	var x := 0.0
	var y := 0.0
	var width := 0.0
	var speed := 0.0
	var variant := 0


class ScorePopup:
	var x := 0.0
	var y := 0.0
	var vy := 0.0
	var text := ""
	var color := Color.WHITE
	var life := 0.0
	var max_life := 1.0


var virtual_width := 480
var virtual_height := VIRTUAL_HEIGHT

var time := 0.0
var scroll_x := 0.0

var game_state: State = State.TITLE_MENU
var cat_skin := "ginger"
var language := "en"

var score := 0
var high_score := 0
var fish_collected := 0
var pipes_cleared := 0
var is_new_best := false
var revives_used := 0
var invincible_timer := 0.0

var cat: Cat
var pipes: Array[Pipe] = []
var fishes: Array[Fish] = []
var clouds: Array[Cloud] = []
var particles: Array[Particle] = []
var popups: Array[ScorePopup] = []

var _next_pipe_id := 1
var _next_fish_id := 1
var _distance_since_last_pipe := 0.0

var hitstop_timer := 0.0
var shake_intensity := 0.0
var shake_x := 0.0
var shake_y := 0.0
var flash_alpha := 0.0
var jump_buffer_timer := 0.0
var game_over_lock_timer := 0.0
var crash_fall_timer := 0.0
var firefly_spawn_timer := 0.0


static func js_round(v: float) -> float:
	return floorf(v + 0.5)


func _init() -> void:
	language = I18n.load_saved_language()
	cat = _create_initial_cat()
	_load_persisted()
	_init_particle_pool()
	_init_clouds()
	_reset_cat_to_idle()


func _load_persisted() -> void:
	var hs: Variant = Storage.get_value(HIGH_SCORE_KEY, 0)
	if typeof(hs) == TYPE_INT and hs >= 0:
		high_score = hs
	var saved_skin: Variant = Storage.get_value(SKIN_STORAGE_KEY, "")
	if saved_skin == "ginger" or saved_skin == "calico" or saved_skin == "tuxedo":
		cat_skin = saved_skin


func _save_high_score(val: int) -> void:
	Storage.set_value(HIGH_SCORE_KEY, val)


func get_cat_skin() -> String:
	return cat_skin


func set_cat_skin(skin: String) -> void:
	cat_skin = skin
	Storage.set_value(SKIN_STORAGE_KEY, skin)


func set_language(lang: String) -> void:
	language = lang


func get_game_state() -> State:
	return game_state


func _create_initial_cat() -> Cat:
	var c := Cat.new()
	c.x = 112.0
	c.y = PLAYABLE_HEIGHT * 0.45
	return c


func _init_particle_pool() -> void:
	particles.clear()
	for i in PARTICLE_POOL_SIZE:
		particles.append(Particle.new())


func _init_clouds() -> void:
	clouds.clear()
	for i in 6:
		var c := Cloud.new()
		c.x = i * 95 + randf() * 40
		c.y = 22 + (i % 3) * 24 + randf() * 10
		c.width = 28 + (i % 3) * 12
		c.speed = 8 + (i % 3) * 3
		c.variant = i % 3
		clouds.append(c)


func resize(client_width: float, client_height: float) -> void:
	if client_width <= 0 or client_height <= 0:
		return
	var aspect := client_width / client_height
	virtual_height = VIRTUAL_HEIGHT
	virtual_width = int(maxf(MIN_VIRTUAL_WIDTH, minf(MAX_VIRTUAL_WIDTH, js_round(VIRTUAL_HEIGHT * aspect))))
	cat.x = _get_cat_anchor_x()


func _get_cat_anchor_x() -> float:
	if game_state == State.TITLE_MENU:
		return js_round(virtual_width * 0.24)
	return maxf(34, minf(130, js_round(virtual_width * 0.27)))


func _reset_cat_to_idle() -> void:
	cat = _create_initial_cat()
	cat.x = _get_cat_anchor_x()
	cat.y = PLAYABLE_HEIGHT * 0.46


func start_new_game() -> void:
	SoundFX.play_click()
	score = 0
	fish_collected = 0
	pipes_cleared = 0
	is_new_best = false
	revives_used = 0
	invincible_timer = 0.0
	pipes.clear()
	fishes.clear()
	popups.clear()
	_distance_since_last_pipe = 999
	hitstop_timer = 0
	shake_intensity = 0
	flash_alpha = 0
	jump_buffer_timer = 0
	crash_fall_timer = 0

	game_state = State.READY
	_reset_cat_to_idle()
	_emit_snapshot()


func return_to_title() -> void:
	SoundFX.play_click()
	score = 0
	fish_collected = 0
	pipes_cleared = 0
	is_new_best = false
	revives_used = 0
	invincible_timer = 0.0
	pipes.clear()
	fishes.clear()
	popups.clear()
	hitstop_timer = 0
	shake_intensity = 0
	flash_alpha = 0
	game_state = State.TITLE_MENU
	_reset_cat_to_idle()
	_emit_snapshot()


func can_revive() -> bool:
	return game_state == State.GAME_OVER and revives_used < MAX_REVIVES_PER_RUN and score >= 1


## Hồi sinh sau khi xem quảng cáo có thưởng: giữ nguyên điểm/chuỗi, dọn ống tre gần mèo,
## đưa mèo về trạng thái READY kèm 1.5s miễn nhiễm va chạm khi bắt đầu bay lại.
func revive_current_run() -> bool:
	if not can_revive():
		return false
	revives_used += 1
	invincible_timer = REVIVE_INVINCIBLE_DURATION

	# Dọn các ống tre đang nằm sát hoặc ngay trước mặt mèo để tránh va chạm lại ngay lập tức
	var safe_x := _get_cat_anchor_x() + 115.0
	for i in range(pipes.size() - 1, -1, -1):
		if pipes[i].x < safe_x:
			pipes.remove_at(i)
	for i in range(fishes.size() - 1, -1, -1):
		if fishes[i].x < safe_x:
			fishes.remove_at(i)

	_distance_since_last_pipe = 24.0
	hitstop_timer = 0.0
	shake_intensity = 0.0
	shake_x = 0.0
	shake_y = 0.0
	flash_alpha = 0.0
	jump_buffer_timer = 0.0
	crash_fall_timer = 0.0
	game_over_lock_timer = 0.0

	game_state = State.READY
	_reset_cat_to_idle()

	SoundFX.play_milestone()
	for i in 12:
		var angle := (i / 12.0) * PI * 2.0
		_spawn_particle(PK.STAR, cat.x, cat.y,
			cos(angle) * (32.0 + randf() * 24.0), sin(angle) * (32.0 + randf() * 24.0),
			0.45 + randf() * 0.2, 2,
			Color("#fef08a") if i % 2 == 0 else Color("#84cc16"), 20)

	_emit_snapshot()
	return true


func toggle_pause() -> void:
	if game_state == State.PLAYING:
		SoundFX.play_click()
		game_state = State.PAUSED
		_emit_snapshot()
	elif game_state == State.PAUSED:
		SoundFX.play_click()
		game_state = State.PLAYING
		_emit_snapshot()


func pause_if_playing() -> void:
	if game_state == State.PLAYING:
		game_state = State.PAUSED
		_emit_snapshot()


## Triggered on Space / ArrowUp / W / pointer down
func trigger_jump_input() -> void:
	if game_state == State.READY:
		game_state = State.PLAYING
		_distance_since_last_pipe = 48 # First pipe arrives cleanly right after start
		_perform_cat_jump()
		_emit_snapshot()
		return

	if game_state == State.PLAYING:
		if cat.is_dead:
			return
		jump_buffer_timer = 0.1 # 100ms input buffer


func can_restart_from_game_over() -> bool:
	return game_state == State.GAME_OVER and game_over_lock_timer <= 0


func _perform_cat_jump() -> void:
	cat.vy = JUMP_VELOCITY
	cat.flap_timer = 0.16
	cat.scale_x = 1.18
	cat.scale_y = 0.84
	jump_buffer_timer = 0

	SoundFX.play_jump()

	# Puff of dust + 2 fluttering bamboo leaves
	for i in 4:
		_spawn_particle(PK.DUST, cat.x - 6, cat.y + 5,
			-25 - randf() * 28, 15 + randf() * 25, 0.28 + randf() * 0.15, 2, Color("#fefce8"), 30)
	for i in 2:
		_spawn_particle(PK.LEAF, cat.x - 4, cat.y + 3,
			-30 - randf() * 20, -10 + randf() * 30, 0.5 + randf() * 0.25, 2,
			Color("#a3e635") if i == 0 else Color("#65a30d"), 45)


func _get_current_scroll_speed() -> float:
	# Smooth ramp from 92 px/s up to 148 px/s
	var ramp := minf(1.0, score / 38.0)
	return 92 + ramp * 56


func _get_current_gap_height() -> int:
	# Generous 76px gap at start, gradually tightening to 58px
	var ramp := minf(1.0, score / 35.0)
	return int(js_round(76 - ramp * 18))


func _get_pipe_spacing() -> int:
	var ramp := minf(1.0, score / 35.0)
	return int(js_round(142 - ramp * 18))


func update(dt: float) -> void:
	time += dt

	# Decay flash & camera shake even during hitstop
	if flash_alpha > 0:
		flash_alpha = maxf(0, flash_alpha - dt * 3.2)
	if shake_intensity > 0.05:
		shake_x = (randf() * 2 - 1) * shake_intensity
		shake_y = (randf() * 2 - 1) * shake_intensity
		shake_intensity *= pow(0.015, dt)
	else:
		shake_intensity = 0
		shake_x = 0
		shake_y = 0

	if game_state == State.PAUSED:
		return

	if game_over_lock_timer > 0:
		game_over_lock_timer = maxf(0, game_over_lock_timer - dt)

	# Brief 55ms impact freeze frame
	if hitstop_timer > 0:
		hitstop_timer = maxf(0, hitstop_timer - dt)
		return

	# Random cute blinking
	if cat.blink_timer > 0:
		cat.blink_timer = maxf(0, cat.blink_timer - dt)
	elif randf() < dt * 0.4:
		cat.blink_timer = 0.13

	# Ambient fireflies / sunlit motes
	firefly_spawn_timer -= dt
	if firefly_spawn_timer <= 0:
		firefly_spawn_timer = 0.38
		_spawn_particle(PK.FIREFLY, virtual_width + 6, 28 + randf() * (PLAYABLE_HEIGHT - 48),
			-14 - randf() * 14, (randf() - 0.5) * 10, 6 + randf() * 4,
			2 if randf() > 0.5 else 1,
			Color("#fef08a") if score >= 24 else Color("#ecfccb"), 0)

	# Update clouds
	for c in clouds:
		c.x -= c.speed * dt
		if c.x + c.width < -10:
			c.x = virtual_width + 12 + randf() * 35
			c.y = 18 + randf() * 72

	_update_particles(dt)
	_update_popups(dt)

	# State-specific simulation
	if game_state == State.TITLE_MENU or game_state == State.READY:
		var idle_speed := 38.0 if game_state == State.TITLE_MENU else 68.0
		scroll_x += idle_speed * dt
		cat.x = _get_cat_anchor_x()
		cat.y = PLAYABLE_HEIGHT * 0.45 + sin(time * 4.2) * 5.5
		cat.rotation = sin(time * 4.2) * 0.08
		cat.scale_x += (1 - cat.scale_x) * minf(1, dt * 12)
		cat.scale_y += (1 - cat.scale_y) * minf(1, dt * 12)
		return

	if game_state == State.PLAYING:
		if cat.is_dead:
			# Cat tumbles down after impact before Game Over card appears
			crash_fall_timer += dt
			cat.vy = minf(MAX_FALL_SPEED, cat.vy + GRAVITY * dt)
			cat.y += cat.vy * dt
			cat.rotation = minf(1.4, cat.rotation + dt * 5.5)

			if cat.y >= PLAYABLE_HEIGHT - 7:
				cat.y = PLAYABLE_HEIGHT - 7
				_finish_game_over()
			elif crash_fall_timer > 0.75:
				_finish_game_over()
			return

		# Consume buffered jump
		if jump_buffer_timer > 0:
			jump_buffer_timer = maxf(0, jump_buffer_timer - dt)
			_perform_cat_jump()

		if invincible_timer > 0.0:
			invincible_timer = maxf(0.0, invincible_timer - dt)

		var speed := _get_current_scroll_speed()
		scroll_x += speed * dt

		# Cat physics
		cat.vy = minf(MAX_FALL_SPEED, cat.vy + GRAVITY * dt)
		cat.y += cat.vy * dt

		if cat.flap_timer > 0:
			cat.flap_timer = maxf(0, cat.flap_timer - dt)

		# Recover squash-and-stretch smoothly
		cat.scale_x += (1 - cat.scale_x) * minf(1, dt * 14)
		cat.scale_y += (1 - cat.scale_y) * minf(1, dt * 14)

		# Pitch tilt synced to vertical velocity
		var target_rot := -0.38 if cat.vy < 0 else minf(0.95, ((cat.vy - 30) / MAX_FALL_SPEED) * 1.15)
		cat.rotation += (target_rot - cat.rotation) * minf(1, dt * 11)

		# Ceiling gentle clamp
		if cat.y < 8:
			cat.y = 8
			if cat.vy < 0:
				cat.vy = 0

		# Ground collision (gentle bounce during brief post-revive invincibility)
		if cat.y + CAT_HITBOX_HALF_H >= PLAYABLE_HEIGHT:
			cat.y = PLAYABLE_HEIGHT - CAT_HITBOX_HALF_H
			if invincible_timer > 0.0:
				cat.vy = -135.0
			else:
				_trigger_collision(true)
				return

		# Spawn bamboo pipes
		_distance_since_last_pipe += speed * dt
		var spacing := _get_pipe_spacing()
		if _distance_since_last_pipe >= spacing:
			_distance_since_last_pipe = 0
			_spawn_bamboo_pipe()

		# Move pipes & check scoring / collisions
		for i in range(pipes.size() - 1, -1, -1):
			var pipe := pipes[i]
			pipe.x -= speed * dt

			if pipe.is_moving:
				pipe.move_phase += pipe.move_speed * dt
				pipe.gap_y = pipe.base_gap_y + sin(pipe.move_phase) * pipe.move_amp

			if not pipe.passed and pipe.x + pipe.width / 2.0 < cat.x:
				pipe.passed = true
				pipes_cleared += 1
				_award_points(1, cat.x, cat.y - 14, Color("#fef08a"))

			if invincible_timer <= 0.0 and _check_pipe_collision(pipe):
				_trigger_collision(false)
				return

			if pipe.x + pipe.width < -24:
				pipes.remove_at(i)

		# Move & collect Golden Fish
		for i in range(fishes.size() - 1, -1, -1):
			var fish := fishes[i]
			fish.x -= speed * dt
			fish.phase += dt * 4.5
			fish.y = fish.base_y + sin(fish.phase) * 4

			if not fish.collected:
				var dx := cat.x - fish.x
				var dy := cat.y - fish.y
				if dx * dx + dy * dy < 15 * 15:
					fish.collected = true
					fish_collected += 1
					SoundFX.play_fish_bonus()
					_award_points(2, fish.x, fish.y - 8, Color("#fde047"), I18n.t(language, "fishPopup"))
					for k in 10:
						var angle := (k / 10.0) * PI * 2
						_spawn_particle(PK.STAR, fish.x, fish.y,
							cos(angle) * (35 + randf() * 25), sin(angle) * (35 + randf() * 25),
							0.45 + randf() * 0.2, 2,
							Color("#fef08a") if k % 2 == 0 else Color("#fb923c"), 25)

			if fish.x < -20:
				fishes.remove_at(i)


func _spawn_bamboo_pipe() -> void:
	var gap_height := _get_current_gap_height()
	var min_margin := 34 + gap_height / 2.0
	var max_margin := PLAYABLE_HEIGHT - 34 - gap_height / 2.0
	var gap_y := min_margin + randf() * maxf(10, max_margin - min_margin)

	# Moving pipes unlock at score >= 6
	var moving_chance := minf(0.5, 0.2 + (score - 6) * 0.018) if score >= 6 else 0.0
	var is_moving := randf() < moving_chance
	var move_amp := 12.0 + minf(12, floorf(score / 5.0)) if is_moving else 0.0
	var clamped_base_gap_y := maxf(min_margin + move_amp, minf(max_margin - move_amp, gap_y)) if is_moving else gap_y

	var top_leaves: Array = []
	var bottom_leaves: Array = []

	if randf() < 0.75:
		var l := LeafDeco.new()
		l.offset_y = 20 + int(floorf(randf() * 28))
		l.side = -1 if randf() < 0.5 else 1
		l.variant = 0 if randf() < 0.5 else 1
		top_leaves.append(l)
	if randf() < 0.75:
		var l2 := LeafDeco.new()
		l2.offset_y = 18 + int(floorf(randf() * 32))
		l2.side = -1 if randf() < 0.5 else 1
		l2.variant = 0 if randf() < 0.5 else 1
		bottom_leaves.append(l2)

	var pipe_x := float(virtual_width + 16)
	var pipe := Pipe.new()
	pipe.id = _next_pipe_id
	_next_pipe_id += 1
	pipe.x = pipe_x
	pipe.width = PIPE_WIDTH
	pipe.gap_y = clamped_base_gap_y
	pipe.base_gap_y = clamped_base_gap_y
	pipe.gap_height = gap_height
	pipe.passed = false
	pipe.is_moving = is_moving
	pipe.move_amp = move_amp
	pipe.move_speed = 1.5 + randf() * 0.7
	pipe.move_phase = randf() * PI * 2
	pipe.top_leaves = top_leaves
	pipe.bottom_leaves = bottom_leaves
	pipes.append(pipe)

	# Golden Fish bonus inside gap (~35% chance once score >= 2)
	if score >= 2 and randf() < 0.35:
		var offset_y := (randf() - 0.5) * (gap_height * 0.38)
		var fish := Fish.new()
		fish.id = _next_fish_id
		_next_fish_id += 1
		fish.x = pipe_x + PIPE_WIDTH / 2.0
		fish.y = clamped_base_gap_y + offset_y
		fish.base_y = clamped_base_gap_y + offset_y
		fish.phase = randf() * PI * 2
		fishes.append(fish)


func _check_pipe_collision(pipe: Pipe) -> bool:
	var cat_left := cat.x - CAT_HITBOX_HALF_W
	var cat_right := cat.x + CAT_HITBOX_HALF_W
	var cat_top := cat.y - CAT_HITBOX_HALF_H
	var cat_bottom := cat.y + CAT_HITBOX_HALF_H

	var pipe_left := pipe.x + 1
	var pipe_right := pipe.x + pipe.width - 1

	if cat_right <= pipe_left or cat_left >= pipe_right:
		return false

	var gap_top := pipe.gap_y - pipe.gap_height / 2.0
	var gap_bottom := pipe.gap_y + pipe.gap_height / 2.0
	return cat_top < gap_top or cat_bottom > gap_bottom


func _award_points(delta: int, popup_x: float, popup_y: float, color: Color, custom_label := "") -> void:
	var prev_ten := score / 10
	score += delta
	var next_ten := score / 10

	if score > high_score:
		high_score = score
		is_new_best = true
		_save_high_score(high_score)

	if next_ten > prev_ten:
		SoundFX.play_milestone()
		var p := ScorePopup.new()
		p.x = popup_x
		p.y = popup_y - 6
		p.vy = -24
		p.text = I18n.milestone_popup(language, score)
		p.color = Color("#a3e635")
		p.life = 0.9
		p.max_life = 0.9
		popups.append(p)
	elif custom_label == "":
		SoundFX.play_score(score)

	if custom_label != "":
		var p2 := ScorePopup.new()
		p2.x = popup_x
		p2.y = popup_y
		p2.vy = -22
		p2.text = custom_label
		p2.color = color
		p2.life = 0.85
		p2.max_life = 0.85
		popups.append(p2)

	# Sparkle celebration around cat
	for i in 4:
		_spawn_particle(PK.SPARKLE, cat.x + 4, cat.y - 4,
			(randf() - 0.5) * 45, -20 - randf() * 30, 0.35 + randf() * 0.2, 2,
			Color("#fef08a") if i % 2 == 0 else Color("#bef264"), 50)

	_emit_snapshot()


func _trigger_collision(hit_ground_immediately: bool) -> void:
	cat.is_dead = true
	hitstop_timer = 0.055 # 55ms crisp impact freeze
	shake_intensity = 5.5
	flash_alpha = 0.55
	crash_fall_timer = 0
	cat.vy = 0.0 if hit_ground_immediately else -110.0 # Small bounce before tumbling down

	SoundFX.play_crash()

	# Crash burst particles (stars & bamboo chips)
	for i in 14:
		var angle := (i / 14.0) * PI * 2
		var spd := 40 + randf() * 55
		var col := Color("#fef08a")
		if i % 3 == 1:
			col = Color("#fb7185")
		elif i % 3 == 2:
			col = Color("#a3e635")
		_spawn_particle(PK.STAR if i % 2 == 0 else PK.LEAF, cat.x, cat.y,
			cos(angle) * spd, sin(angle) * spd - 20, 0.55 + randf() * 0.25, 2, col, 160)

	if hit_ground_immediately:
		_finish_game_over()


func _finish_game_over() -> void:
	if game_state == State.GAME_OVER:
		return
	game_state = State.GAME_OVER
	game_over_lock_timer = 0.35 # Prevent accidental instant restart
	_emit_snapshot()


func _spawn_particle(kind: int, x: float, y: float, vx: float, vy: float, life: float,
		size: float, color: Color, gravity: float) -> void:
	for p in particles:
		if not p.active:
			p.active = true
			p.kind = kind
			p.x = x
			p.y = y
			p.vx = vx
			p.vy = vy
			p.life = life
			p.max_life = life
			p.size = size
			p.color = color
			p.gravity = gravity
			p.phase = randf() * PI * 2
			return


func _update_particles(dt: float) -> void:
	for p in particles:
		if not p.active:
			continue
		p.life -= dt
		if p.life <= 0 or p.x < -20:
			p.active = false
			continue
		p.vy += p.gravity * dt
		if p.kind == PK.FIREFLY:
			p.phase += dt * 4
			p.y += sin(p.phase) * 8 * dt
		p.x += p.vx * dt
		p.y += p.vy * dt


func _update_popups(dt: float) -> void:
	for i in range(popups.size() - 1, -1, -1):
		var pop := popups[i]
		pop.life -= dt
		pop.y += pop.vy * dt
		if pop.life <= 0:
			popups.remove_at(i)


func get_snapshot() -> Dictionary:
	return {
		"gameState": game_state,
		"score": score,
		"highScore": high_score,
		"fishCollected": fish_collected,
		"pipesCleared": pipes_cleared,
		"isNewBest": is_new_best,
		"canRevive": can_revive(),
		"revivesUsed": revives_used,
	}


func _emit_snapshot() -> void:
	snapshot_changed.emit(get_snapshot())
