extends AudioStreamPlayer
# A single short, damped mechanical click. Generated once with a local seed.
func _ready() -> void:
    var wav:=AudioStreamWAV.new()
    wav.mix_rate=22050
    wav.format=AudioStreamWAV.FORMAT_16_BITS
    var noise:=RandomNumberGenerator.new()
    noise.seed=907
    var bytes:=PackedByteArray()
    bytes.resize(2400)
    var smoothed:=0.0
    for i in 1200:
        smoothed=lerpf(smoothed,noise.randf_range(-1,1),0.14)
        var transient:=exp(-float(i)/135.0)
        bytes.encode_s16(i*2,roundi(smoothed*transient*16000))
    wav.data=bytes
    stream=wav
    volume_db=-8
