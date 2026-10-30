extends Node

class_name AudioEngine

# Prosesörel 8-bit chiptune ve SFX oluşturma için AudioStreamGenerator kullanarak bir dosya
var audio_stream_generator: AudioStreamGenerator

func _ready():
    audio_stream_generator = AudioStreamGenerator.new()
    add_child(audio_stream_generator)

func generate_chiptune(frequency: float, duration: float) -> AudioStream:
    var audio_stream = AudioStream.new()
    audio_stream_generator.generate(frequency, duration, audio_stream)
    return audio_stream

func generate_sfx(frequency: float, duration: float) -> AudioStream:
    var audio_stream = AudioStream.new()
    audio_stream_generator.generate(frequency, duration, audio_stream)
    return audio_stream
