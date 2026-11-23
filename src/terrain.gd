extends Node3D


@export var height_scale := 8.0
@export var resolution := 200
@export var size := 20.0
@export var movement_speed := 10.0
@export var noise: FastNoiseLite
@export var material: ShaderMaterial
var mesh_instance: MeshInstance3D
var terrain_offset := Vector2.ZERO


func _ready() -> void:
	mesh_instance = MeshInstance3D.new()
	mesh_instance.material_override = material
	add_child(mesh_instance)


func _process(delta: float) -> void:
	var movement := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if movement != Vector2.ZERO:
		terrain_offset += movement * movement_speed * delta

	if mesh_instance.mesh == null or movement != Vector2.ZERO:
		mesh_instance.mesh = make_mesh()

func height(x: float, z: float) -> float:
	return noise.get_noise_2d(x + terrain_offset.x, z + terrain_offset.y) * height_scale

func point(x: float, z: float) -> Vector3:
	return Vector3(x, height(x, z), z)

func uv(x: float, z: float) -> Vector2:
	return Vector2(x + terrain_offset.x, z + terrain_offset.y) / 10.0

func add_vertex(surface: SurfaceTool, x: float, z: float) -> void:
	surface.set_uv(uv(x, z))
	surface.add_vertex(point(x, z))

func make_mesh() -> Mesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)

	for z in range(resolution):
		for x in range(resolution):
			var x0 := (float(x) / resolution - 0.5) * size
			var x1 := (float(x + 1) / resolution - 0.5) * size
			var z0 := (float(z) / resolution - 0.5) * size
			var z1 := (float(z + 1) / resolution - 0.5) * size
			
			add_vertex(surface, x0, z0)
			add_vertex(surface, x0, z1)
			add_vertex(surface, x1, z0)
			
			add_vertex(surface, x1, z0)
			add_vertex(surface, x0, z1)
			add_vertex(surface, x1, z1)

	surface.index()
	surface.generate_normals()
	return surface.commit()
