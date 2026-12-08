extends RefCounted

var game: Node2D
var bass: AudioStreamPlayer
var edge: AudioStreamPlayer
var ambience: AudioStreamPlayer
var district := -1
var beds: Array[AudioStreamWAV] = []

func _init(owner: Node2D) -> void:
	game = owner

func setup(track: AudioStream) -> void:
	bass = player(track, filter_bus("Breakline Bass", true))
	edge = player(track, filter_bus("Breakline Edge", false))
	ambience = player(null, "Master")
	for index in 4: beds.append(create_bed(index))

func filter_bus(id: String, low: bool) -> String:
	if AudioServer.get_bus_index(id) >= 0: return id
	AudioServer.add_bus()
	var index := AudioServer.bus_count - 1
	AudioServer.set_bus_name(index, id)
	var filter: AudioEffectFilter
	if low:
		filter = AudioEffectLowPassFilter.new()
		filter.cutoff_hz = 155.0
	else:
		filter = AudioEffectHighPassFilter.new()
		filter.cutoff_hz = 1500.0
	AudioServer.add_bus_effect(index, filter)
	return id

func player(stream: AudioStream, bus: String) -> AudioStreamPlayer:
	var layer := AudioStreamPlayer.new()
	layer.stream = stream
	layer.bus = bus
	layer.volume_db = -80
	game.add_child(layer)
	return layer

func create_bed(index: int) -> AudioStreamWAV:
	const RATE := 8000
	var samples := PackedByteArray()
	samples.resize(RATE * 4)
	var rng := RandomNumberGenerator.new()
	rng.seed = 19231 + index
	var low_noise := 0.0
	for tick in RATE * 2:
		var phase := float(tick) * TAU / (RATE * 2)
		low_noise = lerpf(low_noise, rng.randf_range(-1, 1), [0.09, 0.025, 0.055, 0.14][index])
		var breath := 0.65 + 0.35 * sin(phase * (index + 1))
		var machinery: float = sin(phase * [84, 106, 140, 62][index]) * [0.05, 0.24, 0.08, 0.10][index]
		samples.encode_s16(tick * 2, roundi((low_noise * breath + machinery) * 9500))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = RATE * 2
	stream.data = samples
	return stream

func mix(dt: float, base: AudioStreamPlayer, area: int, volume: float) -> void:
	var playing: bool = game.state == "running"
	var pressure := 0.0
	if playing:
		pressure = clampf((225.0 - game.lead) / 150.0, 0.0, 1.0) if not game.combat_mode else clampf((3.0 - game.gunplay.health) / 2.0, 0.0, 1.0)
		if game.warden.active: pressure = 1.0 if game.warden.phase == 2 else maxf(pressure, 0.62)
		if game.campaign.active and game.campaign.operation_id == "freightline" and game.campaign.transport.boss_active:
			pressure = 1.0 if game.campaign.transport.health <= 3 else maxf(pressure, 0.62)
	var flow := clampf(game.progress.combo / 16.0, 0.0, 1.0) if playing else 0.0
	var layers := [bass, edge]
	var amounts := [pressure, flow]
	for index in layers.size():
		var layer: AudioStreamPlayer = layers[index]
		layer.pitch_scale = base.pitch_scale
		if not base.playing or (amounts[index] < 0.02 and layer.volume_db <= -60.0 + volume):
			if layer.playing: layer.stop()
		elif not layer.playing and amounts[index] >= 0.02:
			layer.play(base.get_playback_position())
	var response := 1.0 - exp(-4.0 * dt)
	bass.volume_db = lerpf(bass.volume_db, lerpf(-65.0, -23.0, pressure) + volume, response)
	edge.volume_db = lerpf(edge.volume_db, lerpf(-65.0, -26.0, flow) + volume, response)
	if not playing or not game.sound_enabled or game.controls.master_volume * game.controls.effects_volume <= 0.0:
		if ambience.playing: ambience.stop()
		return
	if area != district or not ambience.playing:
		district = area
		ambience.stream = beds[posmod(area, beds.size())]
		ambience.volume_db = -70
		ambience.play()
	var ambient_volume := -33.0 + linear_to_db(maxf(0.0001, game.controls.master_volume * game.controls.effects_volume))
	ambience.volume_db = lerpf(ambience.volume_db, ambient_volume, response)

func stop() -> void:
	for layer in [bass, edge, ambience]:
		if is_instance_valid(layer):
			layer.stop()
			layer.stream = null
