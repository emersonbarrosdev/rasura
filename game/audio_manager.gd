extends Node
## Um par de canais para toda a campanha. Somente o áudio muda de ritmo na roda.
signal sfx_started(id: StringName, player: AudioStreamPlayer)

const WAV := preload("res://game/som_wav.gd")
const SFX_POOL_SIZE := 10
const EFFECTS := {
    "yoyo_throw":"ioio", "bat_swing":"taco", "knuckle_punch":"soco",
    "hit_flesh":"impacto", "hit_block":"bloqueio", "player_hurt":"dano",
    "dash":"barra", "skate_loop":"asfalto", "skate_jump":"pop",
    "pickup":"coleta", "repair_bench":"oficina", "boss_roar":"rugido",
    "boss_shoot":"salva", "aoe_explode":"ruptura"
}
@export_group("Trilhas sonoras")
@export var stage_music: AudioStream
@export var boss_music: AudioStream
@export var victory_music: AudioStream
@export_group("Efeitos")
@export var sfx_library: Dictionary = {}

# Nos testes acelerados sem janela, o mixer de áudio usa tempo real.
# Só o ensaio dedicado de áudio liga a saída e aguarda a liberação dos canais.
var playback_enabled := DisplayServer.get_name() != "headless"
var rolling_player: AudioStreamPlayer:
    get: return _skate_loop_player
var _music_player_a: AudioStreamPlayer
var _music_player_b: AudioStreamPlayer
var _active_music_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _skate_loop_player: AudioStreamPlayer
var _mix := Vector2.ZERO
var _wheel_amount := 0.0
var _fade: Tween
var _wheel: Tween
var _paused := false
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    _music_player_a = _channel("MusicA")
    _music_player_b = _channel("MusicB")
    _active_music_player = _music_player_a
    _skate_loop_player = _channel("Rodas")
    for i in SFX_POOL_SIZE:
        _sfx_players.append(_channel("Efeito%d" % i))
    if not stage_music: stage_music = WAV.carregar("cais",true)
    if not boss_music: boss_music = WAV.carregar("linha_87",true)
    if not victory_music: victory_music = WAV.carregar("vitoria")
    for id in EFFECTS:
        if not sfx_library.get(id) is AudioStream:
            sfx_library[id] = WAV.carregar(EFFECTS[id],id=="skate_loop")

func _channel(label: String) -> AudioStreamPlayer:
    var channel := AudioStreamPlayer.new()
    channel.name = label
    add_child(channel)
    return channel

# O volume da roda e a proporção das duas faixas são independentes.
# Assim, abrir a roda no meio de uma troca nunca disputa a mesma propriedade.
func _apply_mix() -> void:
    var gain := db_to_linear(lerpf(-4.0,-12.0,_wheel_amount))
    var pitch := lerpf(1.0,0.75,_wheel_amount)
    _music_player_a.volume_linear = gain*_mix.x
    _music_player_b.volume_linear = gain*_mix.y
    _music_player_a.pitch_scale = pitch
    _music_player_b.pitch_scale = pitch

func _set_mix(value: Vector2) -> void:
    _mix = value
    _apply_mix()

func play_music(stream: AudioStream, fade_time: float = 1.2) -> void:
    if not stream or (_active_music_player.stream == stream and (_active_music_player.playing or not playback_enabled)): return
    if _fade: _fade.kill()
    var previous := _active_music_player
    var next := _music_player_b if previous == _music_player_a else _music_player_a
    _active_music_player = next
    if next.stream != stream or not next.playing:
        next.stream = stream
        _apply_mix()
        if playback_enabled:
            next.play()
            next.stream_paused = _paused
    var target := Vector2.RIGHT if next == _music_player_a else Vector2.DOWN
    if fade_time <= 0:
        _set_mix(target)
        previous.stop()
        return
    _fade = create_tween().set_ignore_time_scale(true)
    _fade.tween_method(_set_mix,_mix,target,fade_time).set_trans(Tween.TRANS_SINE)
    _fade.tween_callback(previous.stop)
    if _paused: _fade.pause()

func play_stage_theme() -> void:
    play_music(stage_music,1.0)

func play_boss_theme() -> void:
    play_music(boss_music,0.8)

func play_victory_theme() -> void:
    play_music(victory_music,0.22)

func _set_wheel(value: float) -> void:
    _wheel_amount = value
    _apply_mix()

func set_bullet_time_audio(active: bool) -> void:
    if _wheel: _wheel.kill()
    _wheel = create_tween().set_ignore_time_scale(true)
    _wheel.tween_method(_set_wheel,_wheel_amount,1.0 if active else 0.0,0.15)

func set_paused(value: bool) -> void:
    if value == _paused: return
    _paused = value
    _music_player_a.stream_paused = value
    _music_player_b.stream_paused = value
    if _fade and _fade.is_valid():
        if value: _fade.pause()
        else: _fade.play()
    if value: _skate_loop_player.stream_paused = true

func play_sfx(sfx_name: String, pitch_variation: float = 0.08, volume_db: float = -7.0) -> void:
    var sound := sfx_library.get(sfx_name) as AudioStream
    if not sound or sfx_name == "skate_loop": return
    var variation := clampf(pitch_variation,0.0,0.95)
    play_sample(sound,volume_db,_rng.randf_range(1.0-variation,1.0+variation),sfx_name)

func play_sample(sound: AudioStream, volume: float, pitch: float, id: StringName) -> void:
    if not sound or not playback_enabled: return
    for channel in _sfx_players:
        if channel.playing: continue
        channel.stream = sound
        channel.volume_db = volume
        channel.pitch_scale = pitch
        channel.play()
        sfx_started.emit(id,channel)
        return

func play_hit(target: Node) -> void:
    play_sfx("hit_block" if target is CommonEnemy and target.ultimo_bloqueio else "hit_flesh")

func set_skate_rolling(is_rolling: bool, speed_ratio := 1.0, paused := false) -> void:
    var sound := sfx_library.get("skate_loop") as AudioStream
    if not playback_enabled or not is_rolling or not sound:
        if _skate_loop_player.playing: _skate_loop_player.stop()
        return
    if _skate_loop_player.stream != sound: _skate_loop_player.stream = sound
    var speed := clampf(speed_ratio,0.0,1.0)
    _skate_loop_player.pitch_scale = 0.64+0.68*speed
    _skate_loop_player.volume_db = -32+16*speed
    if not _skate_loop_player.playing: _skate_loop_player.play()
    _skate_loop_player.stream_paused = paused or _paused

func stop_session() -> void:
    if _fade: _fade.kill()
    if _wheel: _wheel.kill()
    _paused = false
    for channel in [_music_player_a,_music_player_b,_skate_loop_player]:
        channel.stream_paused = false
        channel.stop()
    for channel in _sfx_players: channel.stop()
    _mix = Vector2.ZERO
    _set_wheel(0.0)
