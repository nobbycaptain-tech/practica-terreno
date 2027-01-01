extends MeshInstance3D
# Terreno de vóxeles. Un vóxel es un punto de una rejilla 3D que guarda si hay
# tierra o aire. Con eso se pueden hacer cuevas, cosa imposible con una malla
# que solo tiene alturas.

var terreno: VoxelTerrain
var herramienta: VoxelTool # la "pala": excava y rellena
var arbol_colocado := false

func _ready() -> void:
	mesh = null # este nodo ya no dibuja nada: el terreno es su hijo

	# 1) Ruido: números que varían suavemente, para hacer colinas
	var ruido := FastNoiseLite.new()
	ruido.frequency = 0.012
	ruido.seed = randi() # semilla al azar en cada partida

	# 2) Generador: decide qué es tierra y qué es aire al crear el mundo
	var generador := VoxelGeneratorNoise2D.new()
	generador.channel = VoxelBuffer.CHANNEL_SDF # SDF = superficie suave
	generador.noise = ruido
	generador.height_start = -4.0 # altura mínima del suelo
	generador.height_range = 10.0 # cuánto puede subir

	# 3) El terreno: el "mesher" convierte los vóxeles en triángulos visibles
	var material := ShaderMaterial.new()
	material.shader = preload("res://terreno_voxel.gdshader")
	terreno = VoxelTerrain.new()
	terreno.generator = generador
	terreno.mesher = VoxelMesherTransvoxel.new()
	terreno.material_override = material
	terreno.generate_collisions = true # para que los rayos choquen con él
	terreno.max_view_distance = 128
	add_child(terreno)

	herramienta = terreno.get_voxel_tool()
	herramienta.channel = VoxelBuffer.CHANNEL_SDF

func editar(punto: Vector3, radio: float, excavar: bool) -> void:
	herramienta.mode = VoxelTool.MODE_REMOVE if excavar else VoxelTool.MODE_ADD
	herramienta.do_sphere(punto, radio)

func _physics_process(_delta: float) -> void:
	# El terreno tarda un poco en cargar; el árbol se apoya cuando ya hay suelo
	if arbol_colocado:
		return
	var consulta := PhysicsRayQueryParameters3D.create(Vector3(-6, 30, -4), Vector3(-6, -30, -4))
	var golpe := get_world_3d().direct_space_state.intersect_ray(consulta)
	if golpe:
		(get_parent().get_node("Arbol") as Node3D).position = golpe.position
		arbol_colocado = true
