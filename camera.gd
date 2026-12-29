extends Camera3D

const VELOCIDAD := 8.0 #metros por segundos
const LIMITE := 14.0
const TORRE := preload("res://torre.tscn")
const coste_torre := 20

var fantasma: Node3D
var ocupadas := {}
var rojo := StandardMaterial3D.new()
var sin_dinero := StandardMaterial3D.new()

func _ready() -> void:
	fantasma = TORRE.instantiate()
	for hijo in fantasma.get_children():
		hijo.transparency = 0.6
	get_parent().add_child.call_deferred(fantasma)
	rojo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rojo.albedo_color = Color(1.0, 0.25, 0.25, 0.75)
	
	sin_dinero.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sin_dinero.albedo_color = Color(0.831, 0.628, 0.0, 0.75)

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
	var casilla = casilla_bajo(get_viewport().get_mouse_position())
	fantasma.visible = casilla != null
	if casilla != null:
		fantasma.position = casilla
		for hijo in fantasma.get_children():
			if ocupadas.has(casilla):
				hijo.material_override = rojo
			elif not get_parent().puede_pagar(coste_torre):
				hijo.material_override = sin_dinero
			else:
				hijo.material_override = null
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
		
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if fantasma.visible and not ocupadas.has(fantasma.position):
			if get_parent().gastar(coste_torre):
				var torre := TORRE.instantiate()
				torre.position = fantasma.position
				ocupadas[fantasma.position] = true
				get_parent().add_child(torre)
				torre.iniciar_obra()
				
func casilla_bajo(raton: Vector2) -> Variant:
	var origen := project_ray_origin(raton)
	var destino := origen + project_ray_normal(raton) * 100.0
	var consulta := PhysicsRayQueryParameters3D.create(origen, destino)
	var golpe := get_world_3d().direct_space_state.intersect_ray(consulta)
	if not golpe:
		return null
	var cx := roundf(golpe.position.x / 2.0) * 2.0
	var cz := roundf(golpe.position.z / 2.0) * 2.0
	var abajo := PhysicsRayQueryParameters3D.create(Vector3(cx, 20.0, cz), Vector3(cx, -20.0, cz))
	var piso := get_world_3d().direct_space_state.intersect_ray(abajo)
	if not piso:
		return null
	return Vector3(cx, piso.position.y, cz)
