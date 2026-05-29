extends Node
## AudioManager — phát nhạc nền & SFX tập trung.
##
## Prototype: tạo sẵn một player nhạc + một nhóm player SFX dùng lại (pool).
## Sau này nối vào Audio Bus riêng (Music/SFX) để chỉnh âm lượng trong cài đặt.

const SFX_VOICES := 8     ## số SFX phát chồng cùng lúc

var _music: AudioStreamPlayer
var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_index := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	_music = AudioStreamPlayer.new()
	_music.name = "Music"
	add_child(_music)

	for i in SFX_VOICES:
		var p := AudioStreamPlayer.new()
		p.name = "Sfx%d" % i
		add_child(p)
		_sfx_pool.append(p)

## Phát một SFX (lấy voice rảnh kế tiếp trong pool).
func play_sfx(stream: AudioStream, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	if stream == null:
		return
	var p := _sfx_pool[_sfx_index]
	_sfx_index = (_sfx_index + 1) % _sfx_pool.size()
	p.stream = stream
	p.volume_db = volume_db
	p.pitch_scale = pitch
	p.play()

## Phát nhạc nền; bỏ qua nếu đang phát đúng bản đó.
func play_music(stream: AudioStream, volume_db: float = 0.0) -> void:
	if stream == null or (_music.stream == stream and _music.playing):
		return
	_music.stream = stream
	_music.volume_db = volume_db
	_music.play()

func stop_music() -> void:
	_music.stop()
