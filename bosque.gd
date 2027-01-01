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
var pendientes := [] # cada uno: [lugar, trozo, modelo, giro, tamaño]

var ruido := FastNoiseLite.new()
var hechos := {} # trozos ya anotados

func _ready() -> void:
	ruido.seed = randi()
	ruido.frequency = 0.05

func anotar_trozo(t: Vector2i) -> void:
	if hechos.has(t):
		return # este ya está, no repetir
	var carpeta := Node3D.new()
	add_child(carpeta)
	hechos[t] = carpeta
	var azar := RandomNumberGenerator.new() # los dados de este trozo
	azar.seed = hash(Vector3i(t.x, t.y, ruido.seed))
	for x in range(t.x * TROZO, (t.x + 1) * TROZO, SEPARACION):
		for z in range(t.y * TROZO, (t.y + 1) * TROZO, SEPARACION):
			if ruido.get_noise_2d(x, z) > 0.0:
				var empujon := Vector2(azar.randf_range(-1.5, 1.5), azar.randf_range(-1.5, 1.5))
				var modelo: PackedScene = ARBOLES[azar.randi_range(0, 2)]
				var giro := azar.randf() * TAU
				var tam := azar.randf_range(0.7, 1.3)
				pendientes.append([Vector2(x, z) + empujon, t, modelo, giro, tam])
	
func borrar_lejanos(t: Vector2i) -> void:
	for otro in hechos.keys():
		if absi(otro.x - t.x) > 3 or absi(otro.y - t.y) > 3:
			hechos[otro].queue_free() # borra la carpeta y sus árboles
			hechos.erase(otro) # lo olvida
	pendientes = pendientes.filter(func(e): return hechos.has(e[1]))

func _physics_process(_delta: float) -> void:
	for i in range(pendientes.size() - 1, -1, -1): # de atrás hacia adelante
		var p: Vector2 = pendientes[i][0] # el lugar
		var trozo: Vector2i = pendientes[i][1] # su trozo
		var consulta := PhysicsRayQueryParameters3D.create(Vector3(p.x, 30, p.y), Vector3(p.x, -30, p.y))
		var golpe := get_world_3d().direct_space_state.intersect_ray(consulta)
		if golpe:
			var arbol: Node3D = pendientes[i][2].instantiate()
			arbol.position = golpe.position
			arbol.rotation.y = pendientes[i][3] # giro ya sorteado
			arbol.scale = Vector3.ONE * pendientes[i][4] # tamaño ya sorteado
			hechos[trozo].add_child(arbol) # a su carpeta
			pendientes.remove_at(i) # tachado
			
func _process(_delta: float) -> void:
	var pos := get_viewport().get_camera_3d().position
	var t := Vector2i(floori(pos.x / TROZO), floori(pos.z / TROZO))
	if t != trozo_actual:
		for dx in range(-2, 3):
			for dz in range(-2, 3):
				anotar_trozo(t + Vector2i(dx, dz))
		borrar_lejanos(t)
		trozo_actual = t
		print("Estoy en el trozo ", t)
