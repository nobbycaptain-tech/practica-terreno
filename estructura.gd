extends Node3D

@export var tiempo_contruccion := 3.0
var t := 0.0

func _ready() -> void:
	set_process(false)

func iniciar_obra() -> void:
	scale = Vector3.ONE * 0.2
	t = 0.0
	set_process(true)
	
func _process(delta: float) -> void:
	t += delta
	var avance := t/tiempo_contruccion
	avance = clampf(avance, 0.0, 1.0)
	var crecido_tiempo = lerpf(0.2, 1.0, avance)
	scale = Vector3.ONE * crecido_tiempo
	if t >= tiempo_contruccion:
		scale = Vector3.ONE
		set_process(false)
