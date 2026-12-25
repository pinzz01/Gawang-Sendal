extends CharacterBody3D

var tim := 0
var kiper := false
var rumah := Vector3.ZERO
var stun := 0.0
var cooldown := 0.0
var kaki := []
var _fase := 0.0

static func buat(induk: Node, mesh: Mesh, warna: Color, pos: Vector3) -> MeshInstance3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = warna
	m.roughness = 1.0
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = m
	n.position = pos
	induk.add_child(n)
	return n

static func box(x: float, y: float, z: float) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = Vector3(x, y, z)
	return b

static func bulat(r: float) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2
	s.radial_segments = 10
	s.rings = 6
	return s

static func tabung(bawah: float, tinggi: float, atas: float) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.bottom_radius = bawah
	c.top_radius = atas
	c.height = tinggi
	c.radial_segments = 8
	c.rings = 1
	return c

func siapkan(baju: Color, besar: float) -> void:
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	collision_layer = 2
	collision_mask = 3
	var cs := CollisionShape3D.new()
	var k := CapsuleShape3D.new()
	k.radius = 0.35
	k.height = 1.3
	cs.shape = k
	cs.position.y = 0.75
	add_child(cs)
	var badan := Node3D.new()
	badan.scale = Vector3.ONE * besar
	add_child(badan)
	var kulit := Color(0.62, 0.43, 0.3)
	buat(badan, box(0.5, 0.55, 0.3), baju, Vector3(0, 0.95, 0))
	buat(badan, bulat(0.23), kulit, Vector3(0, 1.45, 0))
	buat(badan, bulat(0.22), Color(0.08, 0.06, 0.05), Vector3(0, 1.54, -0.06))
	for sisi in [-0.14, 0.14]:
		var engsel := Node3D.new()
		engsel.position = Vector3(sisi, 0.68, 0)
		badan.add_child(engsel)
		buat(engsel, box(0.2, 0.25, 0.22), Color(0.2, 0.2, 0.25), Vector3(0, -0.1, 0))
		buat(engsel, box(0.14, 0.45, 0.16), kulit, Vector3(0, -0.45, 0))
		kaki.append(engsel)
	buat(self, tabung(0.4, 0.02, 0.4), Color(0.25, 0.19, 0.11), Vector3(0, 0.02, 0))

func jalan(arah: Vector3, laju: float, dt: float) -> void:
	stun = maxf(stun - dt, 0.0)
	cooldown = maxf(cooldown - dt, 0.0)
	if stun > 0.0:
		arah = Vector3.ZERO
	velocity = velocity.move_toward(arah.limit_length() * laju, 35.0 * dt)
	move_and_slide()
	position.x = clampf(position.x, -14.8, 14.8)
	position.y = 0.0
	var v := velocity.length()
	if v > 0.3:
		rotation.y = lerp_angle(rotation.y, atan2(velocity.x, velocity.z), 12.0 * dt)
	_fase += v * dt * 2.5
	var ayun := sin(_fase) * minf(v / 5.0, 1.0) * 0.8
	kaki[0].rotation.x = ayun
	kaki[1].rotation.x = -ayun
