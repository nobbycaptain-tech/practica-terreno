extends Node3D

# variables
@onready var etiqueta: Label = $HUD/Dinero
@onready var timer: Timer = $Timer
var dinero := 100

# para verificar que todo este listo
func _ready() -> void:
	actualizar_hud()
	timer.timeout.connect(on_timer)
	
# verificador de si puedes comprar o no	
func gastar(cantidad: int) -> bool:
	if dinero >= cantidad:
		dinero -= cantidad
		actualizar_hud()
		return true
	return false

func puede_pagar(cantidad: int) -> bool:
	return dinero >= cantidad

# dinero que se muestra en el panel
func actualizar_hud() -> void:
	etiqueta.text = "$" + str(dinero)
	
# cuenta atras de 2 segundos revisar el Timer node si quieres cambiar el tiempo
func on_timer() -> void:
	dinero += 100
	actualizar_hud()
	
