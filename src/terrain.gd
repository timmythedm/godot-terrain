extends Node3D


@export var height_scale := 8.0
@export var resolution := 100
@export var size := 20.0
@export var noise: FastNoiseLite
@export var material: ShaderMaterial
var mesh_instance: MeshInstance3D


func _ready() -> void:
	mesh_instance = MeshInstance3D.new()
	mesh_instance.material_override = material
	add_child(mesh_instance)


func _process(delta: float) -> void:
	mesh_instance.mesh = make_mesh()

func height(x: float, z: float) -> float:
	return noise.get_noise_2d(x, z) * height_scale

func point(x: float, z: float) -> Vector3:
	return Vector3(x, height(x, z), z)

func make_mesh() -> Mesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)

	for z in range(resolution):
		for x in range(resolution):
			var x0 := (float(x) / resolution - 0.5) * size
			var x1 := (float(x + 1) / resolution - 0.5) * size
			var z0 := (float(z) / resolution - 0.5) * size
			var z1 := (float(z + 1) / resolution - 0.5) * size

			var p00 := point(x0, z0)
			var p10 := point(x1, z0)
			var p01 := point(x0, z1)
			var p11 := point(x1, z1)

			surface.add_vertex(p00)
			surface.add_vertex(p01)
			surface.add_vertex(p10)

			surface.add_vertex(p10)
			surface.add_vertex(p01)
			surface.add_vertex(p11)

	surface.index()
	surface.generate_normals()
	return surface.commit()
