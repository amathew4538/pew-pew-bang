@tool
extends MeshInstance3D

@export_category("Dimensions")
@export var size: float = 256:
	set(new_size):
		size = new_size;
		update_mesh();

@export_range(4.0, 128.0, 4.0) var height: float = 64.0:
	set(new_height):
		height = new_height;
		material_override.set_shader_parameter("height", height * 2);
		update_mesh();

@export_category("Terrain Settings")
@export_range(4, 256, 4) var resolution: int = 32:
	set(new_resolution):
		resolution = new_resolution;
		update_mesh(); 
	
@export var noise: FastNoiseLite:
	set(new_noise):
		noise = new_noise;
		update_mesh();
		
		if (noise):
			var noise_texture: NoiseTexture2D = NoiseTexture2D.new();
			noise_texture.width = 1024;
			noise_texture.height = 1024;
			noise_texture.noise = noise;
			noise_texture.seamless = true;
			noise_texture.as_normal_map = true;
			
			material_override.set_shader_parameter("normal_map", noise_texture);
			noise.changed.connect(update_mesh);

func _enter_tree() -> void:
	noise.seed = randi();

func get_height(x: float, y: float) -> float:
	return noise.get_noise_2d(x, y) * height;
	
func get_normal(x: float, y: float) -> Vector3:
	var epsilon: float = size / resolution;

	var normal: Vector3 = Vector3(
		(
			(get_height(x + epsilon, y) - get_height(x - epsilon, y))
			/ (2.0 * epsilon)
		),
		1.0,
		(
			(get_height(x, y + epsilon) - get_height(x, y - epsilon))
			/ (2.0 * epsilon)
		) 
	);
	
	return normal.normalized();
 
func update_mesh() -> void:
	var plane: PlaneMesh = PlaneMesh.new();
	
	plane.subdivide_depth = resolution;
	plane.subdivide_width = resolution;
	
	plane.size = Vector2(size, size);
	
	var plane_arrays: Array = plane.get_mesh_arrays();
	
	var vertex_array: PackedVector3Array = plane_arrays[ArrayMesh.ARRAY_VERTEX];
	var normal_array: PackedVector3Array = plane_arrays[ArrayMesh.ARRAY_NORMAL];
	var tangent_array: PackedFloat32Array = plane_arrays[ArrayMesh.ARRAY_TANGENT];
	
	for i: int in vertex_array.size():
		var vertex: Vector3 = vertex_array[i];
		var normal: Vector3 = Vector3.UP;
		var tangent: Vector3 = Vector3.RIGHT;
		
		if noise:
			vertex.y = get_height(vertex.x, vertex.z);
			normal =  get_normal(vertex.x, vertex.z);
			tangent = normal.cross(Vector3.UP);
			
		vertex_array[i] = vertex;
		normal_array[i] = normal;
		tangent_array[4 * i] = tangent.x;
		tangent_array[(4 * i) + 1] = tangent.x;
		tangent_array[(4 * i) + 2] = tangent.x;
	
	var array_mesh: ArrayMesh = ArrayMesh.new();
	
	array_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, plane_arrays);
	
	mesh = array_mesh;
	
	for child in get_children():
		if child is StaticBody3D:
			child.queue_free();

	create_trimesh_collision();
