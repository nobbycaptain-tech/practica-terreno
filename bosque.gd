extends Node3D

const SEPARACION := 4 # metros entre un punto y otro
const LIMITE := 60
const ARBOLES := [
	preload("res://arboles/CommonTree_1.gltf"),
	preload("res://arboles/CommonTree_2.gltf"),
	preload("res://arboles/CommonTree_3.gltf"),
]
const TROZO := 24

var trozo_actual := Vector2i(999999, 999999) # ninguno todavía
var pendientes: Array[Vector2] = [] # lugares donde falta plantar

var ruido := FastNoiseLite.new()
var hechos := {} # trozos ya anotados

func _ready() -> void:
	ruido.seed = randi()
	ruido.frequency = 0.05

func anotar_trozo(t: Vector2i) -> void:
	if hechos.has(t):
		return # este ya está, no repetir
	hechos[t] = true
	for x in range(t.x * TROZO, (t.x + 1) * TROZO, SEPARACION):
		for z in range(t.y * TROZO, (t.y + 1) * TROZO, SEPARACION):
			if ruido.get_noise_2d(x, z) > 0.0:
				var empujon := Vector2(randf_range(-1.5, 1.5), randf_range(-1.5, 1.5))
				pendientes.append(Vector2(x, z) + empujon)
	
	
func _physics_process(_delta: float) -> void:
	for i in range(pendientes.size() - 1, -1, -1): # de atrás hacia adelante
		var p := pendientes[i]
		var consulta := PhysicsRayQueryParameters3D.create(Vector3(p.x, 30, p.y), Vector3(p.x, -30, p.y))
		var golpe := get_world_3d().direct_space_state.intersect_ray(consulta)
		if golpe:
			var arbol: Node3D = ARBOLES.pick_random().instantiate()
			arbol.position = golpe.position
			arbol.rotation.y = randf() * TAU # girado al azar
			arbol.scale = Vector3.ONE * randf_range(0.7, 1.3) # más chico o más grande
			add_child(arbol)
			pendientes.remove_at(i) # tachado
			
func _process(_delta: float) -> void:
	var pos := get_viewport().get_camera_3d().position
	var t := Vector2i(floori(pos.x / TROZO), floori(pos.z / TROZO))
	if t != trozo_actual:
		for dx in range(-2, 3):
			for dz in range(-2, 3):
				anotar_trozo(t + Vector2i(dx, dz))
				# tu línea
		trozo_actual = t
		print("Estoy en el trozo ", t)
