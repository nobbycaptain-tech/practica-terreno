extends Camera3D

const VELOCIDAD := 8.0 #metros por segundos
const LIMITE := 14.0

func _process(delta: float) -> void:
	var adelante := -transform.basis.z
	adelante.y = 0.0
	adelante = adelante.normalized()
	var derecha := transform.basis.x
	derecha.y = 0.0
	derecha = derecha.normalized()
	var dir := Vector3.ZERO
	if Input.is_key_pressed(KEY_W):
		dir += adelante
	if Input.is_key_pressed(KEY_S):
		dir -= adelante
	if Input.is_key_pressed(KEY_A):
		dir -= derecha
	if Input.is_key_pressed(KEY_D):
		dir += derecha
	position += dir * VELOCIDAD * delta
	position.x = clampf(position.x, -LIMITE, LIMITE)
	position.z = clampf(position.z, -LIMITE, LIMITE)
	position.y = clampf(position.y, 5.0, 25.0)
	
func  _unhandled_input(event: InputEvent) -> void:
	# para alejar y acercar
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			position -= transform.basis.z * 1.5
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			position += transform.basis.z * 1.5
	# para mover en diferenctes direcciones		
	if event is InputEventMouseMotion and (event.button_mask & MOUSE_BUTTON_MASK_RIGHT) != 0:
		rotation.y -= event.relative.x * 0.005
		rotation.x = clampf(rotation.x - event.relative.y * 0.005, -1.2, -0.15)
