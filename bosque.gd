extends Node3D

const SEPARACION := 4 # metros entre un punto y otro
const LIMITE := 60
const ARBOLES := [
	preload("res://arboles/CommonTree_1.gltf"),
	preload("res://arboles/CommonTree_2.gltf"),
	preload("res://arboles/CommonTree_3.gltf"),
]

var pendientes: Array[Vector2] = [] # lugares donde falta plantar

func _ready() -> void:
	var ruido := FastNoiseLite.new()
	ruido.seed = randi()
	ruido.frequency = 0.05 # tamaño de las manchas
	for x in range(-LIMITE, LIMITE, SEPARACION):
		for z in range(-LIMITE, LIMITE, SEPARACION):
			if ruido.get_noise_2d(x, z) > 0.0:
				var empujon := Vector2(randf_range(-1.5, 1.5), randf_range(-1.5, 1.5))
				pendientes.append(Vector2(x, z) + empujon)
	print("Árboles por plantar: ", pendientes.size())
	
	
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
