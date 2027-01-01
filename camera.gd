extends Camera3D

const VELOCIDAD := 8.0 #metros por segundos
const LIMITE := 60.0 # hasta dónde puede alejarse la cámara
const TORRE := preload("res://torre.tscn")
const coste_torre := 20
const TAM_TORRE := Vector2(1.2, 1.2) # ancho y largo

var fantasma: Node3D
var ocupadas := {}
var rojo := StandardMaterial3D.new()
var sin_dinero := StandardMaterial3D.new()
var radio := 2.0 # tamaño de la pala
var rejilla := 2.0
var espera := 0.0
var marcador := MeshInstance3D.new() # esfera que muestra dónde excavas
var area := MeshInstance3D.new() # cuadro bajo el fantasma
var mat_area := StandardMaterial3D.new()
var cuadros := [] # los cuadros de las torres puestas
@onready var terreno = get_parent().get_node("terreno")

func _ready() -> void:
	_preparar_camara_libre()
	fantasma = TORRE.instantiate()
	for hijo in fantasma.get_children():
		hijo.transparency = 0.6
	get_parent().add_child.call_deferred(fantasma)
	rojo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rojo.albedo_color = Color(1.0, 0.25, 0.25, 0.75)
	
	sin_dinero.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sin_dinero.albedo_color = Color(0.831, 0.628, 0.0, 0.75)
	
	var plano := PlaneMesh.new()
	plano.size = TAM_TORRE
	mat_area.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_area.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED # sin sombras, color parejo
	area.mesh = plano
	area.material_override = mat_area
	get_parent().add_child.call_deferred(area)

# Todo lo nuevo que necesita la cámara, creado por código
func _preparar_camara_libre() -> void:
	var visor := VoxelViewer.new() # el terreno carga la zona alrededor de él
	visor.view_distance = 128
	add_child(visor)

	var linterna := OmniLight3D.new() # para ver dentro de las cuevas
	linterna.omni_range = 16.0
	linterna.light_energy = 0.7
	add_child(linterna)

	var esfera := SphereMesh.new()
	esfera.radius = 1.0
	esfera.height = 2.0
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.8, 0.2, 0.25)
	esfera.material = mat
	marcador.mesh = esfera
	marcador.visible = false
	get_parent().add_child.call_deferred(marcador)

	var ayuda := Label.new()
	ayuda.text = "WASD mover | Espacio/Shift subir y bajar | Clic der: girar | Clic izq: torre\nG: excavar | H: rellenar | Z/X: tamaño de la pala"
	ayuda.position = Vector2(20, 60)
	get_parent().get_node("HUD").add_child.call_deferred(ayuda)

# Cámara libre: se mueve hacia donde mira, también por dentro de las cuevas
func _mover(delta: float) -> void:
	var dir := Vector3.ZERO
	if Input.is_key_pressed(KEY_W):
		dir -= transform.basis.z
	if Input.is_key_pressed(KEY_S):
		dir += transform.basis.z
	if Input.is_key_pressed(KEY_A):
		dir -= transform.basis.x
	if Input.is_key_pressed(KEY_D):
		dir += transform.basis.x
	if Input.is_key_pressed(KEY_SPACE):
		dir += Vector3.UP
	if Input.is_key_pressed(KEY_SHIFT):
		dir += Vector3.DOWN
	position += dir.normalized() * VELOCIDAD * delta
	position.x = clampf(position.x, -LIMITE, LIMITE)
	position.z = clampf(position.z, -LIMITE, LIMITE)
	position.y = clampf(position.y, -20.0, 40.0)

# Excavar (G) y rellenar (H) en el punto donde está el ratón
func _excavar(delta: float) -> void:
	espera -= delta
	if Input.is_key_pressed(KEY_Z):
		radio = maxf(radio - 3.0 * delta, 1.5)
	if Input.is_key_pressed(KEY_X):
		radio = minf(radio + 3.0 * delta, 6.0)
	var excavar := Input.is_key_pressed(KEY_G)
	var rellenar := Input.is_key_pressed(KEY_H)
	var golpe := rayo_raton(get_viewport().get_mouse_position())
	var usando := excavar or rellenar or Input.is_key_pressed(KEY_Z) or Input.is_key_pressed(KEY_X)
	marcador.visible = usando and not golpe.is_empty()
	if golpe.is_empty():
		return
	marcador.position = golpe.position
	marcador.scale = Vector3.ONE * radio
	if (excavar or rellenar) and espera <= 0.0:
		terreno.editar(golpe.position, radio, excavar)
		espera = 0.1

# Lanza un rayo desde la cámara a través del ratón y dice con qué choca
func rayo_raton(raton: Vector2) -> Dictionary:
	var origen := project_ray_origin(raton)
	var destino := origen + project_ray_normal(raton) * 100.0
	var consulta := PhysicsRayQueryParameters3D.create(origen, destino)
	return get_world_3d().direct_space_state.intersect_ray(consulta)

# Ya no basta comparar posiciones exactas: el suelo puede estar a varias alturas
func esta_ocupada(casilla: Vector3, tam: Vector2 = TAM_TORRE) -> bool:
	for otra in ocupadas:
		var minimo: Vector2 = (tam + ocupadas[otra]) / 2.0
		if absf(otra.x - casilla.x) < minimo.x and absf(otra.z - casilla.z) < minimo.y and absf(otra.y - casilla.y) < 1.5:
			return true
	return false

func _process(delta: float) -> void:
	_mover(delta)
	_excavar(delta)
	var casilla = casilla_bajo(get_viewport().get_mouse_position())
	fantasma.visible = casilla != null
	area.visible = fantasma.visible
	if casilla != null:
		fantasma.position = casilla
		area.position = Vector3(0, 0.1, 0) + casilla
		mat_area.albedo_color = Color(1, 0, 0, 0.4) if esta_ocupada(casilla) else Color(0, 1, 0, 0.4)
		for hijo in fantasma.get_children():
			if esta_ocupada(casilla):
				hijo.material_override = rojo
			elif not get_parent().puede_pagar(coste_torre):
				hijo.material_override = sin_dinero
			else:
				hijo.material_override = null
	for cuadro in cuadros:
		cuadro.visible = area.visible and cuadro.position.distance_to(area.position) < 5.0
		
func  _unhandled_input(event: InputEvent) -> void:
	
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode >= KEY_1 and event.keycode <= KEY_5:
			rejilla = float(event.keycode - KEY_0)
	
	# para alejar y acercar
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			position -= transform.basis.z * 1.5
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			position += transform.basis.z * 1.5
			
	# para mover en diferenctes direcciones		
	if event is InputEventMouseMotion and (event.button_mask & MOUSE_BUTTON_MASK_RIGHT) != 0:
		rotation.y -= event.relative.x * 0.005
		rotation.x = clampf(rotation.x - event.relative.y * 0.005, -1.5, 1.5)
		
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if fantasma.visible and not esta_ocupada(fantasma.position):
			if get_parent().gastar(coste_torre):
				var torre := TORRE.instantiate()
				torre.position = fantasma.position
				ocupadas[fantasma.position] = TAM_TORRE
				get_parent().add_child(torre)
				torre.iniciar_obra()
				
				var cuadro: MeshInstance3D = area.duplicate() # copia del cuadro
				cuadro.material_override = mat_area.duplicate() # con su propio color
				get_parent().add_child(cuadro)
				cuadros.append(cuadro)
				
# Devuelve la casilla donde se puede construir bajo el ratón, o null
func casilla_bajo(raton: Vector2) -> Variant:
	var golpe := rayo_raton(raton)
	if not golpe or golpe.normal.y < 0.7: # paredes y techos no valen
		return null
	var cx := roundf(golpe.position.x / rejilla) * rejilla
	var cz := roundf(golpe.position.z / rejilla) * rejilla
	# El rayo hacia abajo empieza cerca del golpe (antes desde y = 20,
	# que dentro de una cueva chocaría con el techo)
	var y: float = golpe.position.y
	var abajo := PhysicsRayQueryParameters3D.create(Vector3(cx, y + 1.5, cz), Vector3(cx, y - 2.5, cz))
	var piso := get_world_3d().direct_space_state.intersect_ray(abajo)
	if not piso:
		return null
	return Vector3(cx, piso.position.y, cz)
