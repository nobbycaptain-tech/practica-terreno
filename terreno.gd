extends MeshInstance3D

const N := 41  # vertices por lado de la rejilla
const LADO := 20.0 # ancho total en metros

func hash2(ix: int, iz: int) -> float:
	# "Aleatorio" 0..1 a partir de dos enteros: mismo punto → mismo valor siempre
	return fposmod(sin(float(ix) * 12.9898 + float(iz) * 78.233) * 43758.5453, 1.0)
 
func ruido(x: float, z: float) -> float:
	# Valores aleatorios en un tablero de 1 m, mezclados suavemente
	var ix := floori(x)
	var iz := floori(z)
	var fx := x - floorf(x)
	var fz := z - floorf(z)
	var ux := fx * fx * (3.0 - 2.0 * fx)
	var uz := fz * fz * (3.0 - 2.0 * fz)
	var a := hash2(ix, iz)
	var b := hash2(ix + 1, iz)
	var c := hash2(ix, iz + 1)
	var d := hash2(ix + 1, iz + 1)
	return lerpf(lerpf(a, b, ux), lerpf(c, d, ux), uz)
 
func fbm(x: float, z: float) -> float:
	var v := 0.0
	var amp := 0.5
	var f := 1.0
	for i in range(4):
		v += amp * ruido(x * f, z * f)
		f *= 2.0
		amp *= 0.5
	return v

func altura(x: float, z: float) -> float:
	var h := 3.2 * exp(-((x + 2.0) * (x + 2.0) + z * z) / 60.0)                    # colina principal
	h += 1.8 * exp(-((x - 5.0) * (x - 5.0) + (z + 3.0) * (z + 3.0)) / 28.0)        # colina secundaria
	h += 0.9 * (fbm(x * 0.12 + 5.0, z * 0.12 + 2.0) - 0.47)                         # relieve irregular
	return h
	
func _ready() -> void:
		var verts := PackedVector3Array()
		var norms := PackedVector3Array()
		var inds := PackedInt32Array()
		var cima := Vector3.ZERO
		var arbol := get_parent().get_node("Arbol") as Node3D
		var cols := PackedColorArray()
		
		# 1) vertices y normales
		for fil in range(N):
			for col in range(N):
				var x := -LADO * 0.5 + LADO * float(col) / float(N - 1)
				var z := -LADO * 0.5 + LADO * float(fil) / float(N - 1)
				var y := altura(x, z)
				verts.append(Vector3(x, y, z))
				var t := smoothstep(0.4, 1.6, y)
				cols.append(Color(0.25, 0.55, 0.20).lerp(Color(0.378, 0.378, 0.378, 1.0), t))
				
				if y > cima.y:
					cima = Vector3(x, y, z) 
					
				var e := 0.2
				var dhdx := (altura(x + e, z) - altura(x - e, z)) / (2.0 * e)
				var dhdz := (altura(x, z + e) - altura(x, z - e)) / (2.0 * e)
				norms.append(Vector3(-dhdx, 1.0, -dhdz).normalized())
				
		# 2) Índices: dos triángulos por celda
		for fil in range(N - 1):
			for col in range(N - 1):
				var a := fil * N + col
				var b := a + 1
				var c := a + N
				var d := c + 1
				inds.append(a)
				inds.append(b)
				inds.append(c)
				inds.append(b)
				inds.append(d)
				inds.append(c)
	
	
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = verts
		arrays[Mesh.ARRAY_NORMAL] = norms
		arrays[Mesh.ARRAY_INDEX] = inds
		arrays[Mesh.ARRAY_COLOR] = cols
		
		var malla := ArrayMesh.new()
		malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		mesh = malla
		create_trimesh_collision()
	 
		var mat := ShaderMaterial.new()
		mat.shader = load("res://terreno.gdshader")
		material_override = mat
		mat.set_shader_parameter("tinte_calido", Vector3(1.35, 1.05, 0.68))
		mat.set_shader_parameter("escala", 0.2)
		arbol.position = cima
