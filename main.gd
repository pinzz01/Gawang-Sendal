extends Node3D
const Pemain = preload("res://player.gd")
const Pad = preload("res://pad.gd")
const L := 15.0
const W := 9.0
const G := 2.25
const DURASI := 180.0

var pemain := []
var bola: RigidBody3D
var kamera: Camera3D
var tanda: Node3D
var pad: Pad
var ui: CanvasLayer
var panel: Control
var papan: Label
var pengumuman: Label
var pemilik = null
var aktif = null
var skor := [0, 0]
var waktu := DURASI
var jeda_gol := 0.0
var kebobolan := 0

func _ready() -> void:
	_dunia()
	_hud()
	_ke_menu()

func _tembok(pos: Vector3, ukuran: Vector3) -> void:
	var s := StaticBody3D.new()
	var c := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = ukuran
	c.shape = b
	s.position = pos
	s.add_child(c)
	add_child(s)

func _dunia() -> void:
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.62, 0.8, 0.92)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.55, 0.57, 0.6)
	add_child(env)
	var matahari := DirectionalLight3D.new()
	matahari.rotation_degrees = Vector3(-55, 30, 0)
	add_child(matahari)

	Pemain.buat(self, Pemain.box(60, 0.2, 40), Color(0.33, 0.45, 0.2), Vector3(0, -0.11, 0))
	Pemain.buat(self, Pemain.box(L * 2, 0.02, W * 2), Color(0.55, 0.42, 0.26), Vector3.ZERO)
	_tembok(Vector3(0, -0.5, 0), Vector3(60, 1, 40))
	var bambu := Color(0.72, 0.62, 0.3)
	for s in [-1, 1]:
		_tembok(Vector3(0, 3, s * (W + 0.5)), Vector3(L * 2 + 2, 6, 1))
		_tembok(Vector3(s * (L + 0.5), 4, 0), Vector3(1, 4, G * 2))
		Pemain.buat(self, Pemain.box(L * 2, 0.12, 0.12), bambu, Vector3(0, 0.6, s * (W + 0.1)))
		for t in [-1, 1]:
			_tembok(Vector3(s * (L + 0.5), 3, t * (W + G) / 2), Vector3(1, 6, W - G))
			Pemain.buat(self, Pemain.box(0.6, 0.12, 0.28), Color(0.9, 0.2, 0.15), Vector3(s * L, 0.08, t * G))
			Pemain.buat(self, Pemain.box(0.55, 0.12, 0.26), Color(0.1, 0.4, 0.8), Vector3(s * L, 0.2, t * G))
	for i in 14:
		var p := Vector3(-20 + i * 3.1, 0, -W - 2.5 - i % 3)
		Pemain.buat(self, Pemain.tabung(0.25, 2.6, 0.15), Color(0.4, 0.27, 0.15), p + Vector3(0, 1.3, 0))
		Pemain.buat(self, Pemain.bulat(1.2 + 0.2 * (i % 2)), Color(0.16, 0.4 + 0.05 * (i % 3), 0.14), p + Vector3(0, 3.1, 0))
	Pemain.buat(self, Pemain.box(3, 1.8, 2), Color(0.6, 0.45, 0.28), Vector3(5, 0.9, -W - 1.6))
	var atap := PrismMesh.new()
	atap.size = Vector3(3.6, 1.1, 2.6)
	Pemain.buat(self, atap, Color(0.5, 0.2, 0.12), Vector3(5, 2.35, -W - 1.6))

	bola = RigidBody3D.new()
	bola.mass = 0.4
	bola.collision_layer = 4
	bola.collision_mask = 1
	bola.linear_damp = 0.5
	bola.angular_damp = 1.0
	bola.continuous_cd = true
	var fis := PhysicsMaterial.new()
	fis.bounce = 0.55
	fis.friction = 0.6
	bola.physics_material_override = fis
	var cs := CollisionShape3D.new()
	var sb := SphereShape3D.new()
	sb.radius = 0.25
	cs.shape = sb
	bola.add_child(cs)
	Pemain.buat(bola, Pemain.bulat(0.25), Color.WHITE, Vector3.ZERO)
	Pemain.buat(bola, Pemain.box(0.14, 0.14, 0.5), Color.BLACK, Vector3.ZERO)
	add_child(bola)

	var pos := [Vector3(-13, 0, 0), Vector3(-6, 0, -3.5), Vector3(-3, 0, 2.5)]
	for tim in 2:
		for i in 3:
			var p := Pemain.new()
			p.siapkan(Color(0.85, 0.2, 0.15) if tim == 0 else Color(0.15, 0.35, 0.85), [1.05, 0.95, 0.85][i])
			p.tim = tim
			p.kiper = i == 0
			p.rumah = pos[i] * (1.0 if tim == 0 else -1.0)
			add_child(p)
			pemain.append(p)
	tanda = Pemain.buat(self, Pemain.tabung(0.0, 0.35, 0.22), Color.YELLOW, Vector3.ZERO)
	kamera = Camera3D.new()
	kamera.fov = 52
	kamera.position = Vector3(0, 6.5, 11)
	add_child(kamera)

func _label(induk: Node, ukuran: int, y: float) -> Label:
	var l := Label.new()
	induk.add_child(l)
	l.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	l.offset_top = y
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", ukuran)
	l.add_theme_constant_override("outline_size", 8)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	return l

func _hud() -> void:
	var lapis := CanvasLayer.new()
	add_child(lapis)
	pad = Pad.new()
	lapis.add_child(pad)
	pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.aksi.connect(_aksi)
	papan = _label(lapis, 36, 16)
	pengumuman = _label(lapis, 90, 180)
	ui = CanvasLayer.new()
	ui.layer = 2
	ui.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(ui)
	var t := Button.new()
	t.text = "II"
	t.custom_minimum_size = Vector2(90, 90)
	ui.add_child(t)
	t.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 16)
	t.pressed.connect(_pause)

func _menu(judul: String, tombol: Dictionary) -> void:
	_tutup()
	get_tree().paused = true
	pad.reset()
	pad.visible = false
	panel = ColorRect.new()
	panel.color = Color(0, 0, 0, 0.6)
	ui.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var tengah := CenterContainer.new()
	panel.add_child(tengah)
	tengah.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var v := VBoxContainer.new()
	tengah.add_child(v)
	var l := Label.new()
	l.text = judul
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 56)
	v.add_child(l)
	for nama in tombol:
		var b := Button.new()
		b.text = nama
		b.custom_minimum_size = Vector2(360, 90)
		b.add_theme_font_size_override("font_size", 36)
		b.pressed.connect(tombol[nama])
		v.add_child(b)

func _tutup() -> void:
	if panel:
		panel.queue_free()
		panel = null

func _ke_menu() -> void:
	_kickoff(0)
	papan.text = ""
	_menu("GAWANG SENDAL", {"Main": _mulai, "Keluar": get_tree().quit})

func _mulai() -> void:
	skor = [0, 0]
	waktu = DURASI
	_kickoff(0)
	_lanjut()

func _lanjut() -> void:
	_tutup()
	pad.visible = true
	get_tree().paused = false

func _pause() -> void:
	if panel == null:
		_menu("JEDA", {"Lanjut": _lanjut, "Menu Utama": _ke_menu})

func _kickoff(tim: int) -> void:
	for p in pemain:
		p.position = p.rumah
		p.velocity = Vector3.ZERO
		p.rotation.y = PI / 2 if p.tim == 0 else -PI / 2
		p.stun = 0.0
		p.cooldown = 0.0
	pemilik = pemain[tim * 3 + 2]
	pemilik.position = Vector3(-0.7 if tim == 0 else 0.7, 0, 0)
	aktif = pemain[2]
	bola.position = Vector3(0, 0.25, 0)
	bola.linear_velocity = Vector3.ZERO
	bola.angular_velocity = Vector3.ZERO
	jeda_gol = 0.0
	pengumuman.text = ""

func _process(dt: float) -> void:
	var b := bola.position
	var t := Vector3(clampf(b.x, -10, 10), 6.5, b.z * 0.5 + 11.0)
	kamera.position = kamera.position.lerp(t, minf(4.0 * dt, 1.0))
	kamera.look_at(Vector3(kamera.position.x, 0, kamera.position.z - 11.0))
	tanda.position = aktif.position + Vector3(0, 2.1, 0)
	pad.bertahan = pemilik != null and pemilik.tim == 1
	pad.queue_redraw()

func _physics_process(dt: float) -> void:
	var sisa := int(ceilf(maxf(waktu, 0.0)))
	papan.text = "MERAH %d - %d BIRU    %d:%02d" % [skor[0], skor[1], sisa / 60, sisa % 60]
	if jeda_gol > 0.0:
		jeda_gol -= dt
		if jeda_gol <= 0.0:
			_kickoff(kebobolan)
		return
	waktu -= dt
	if waktu <= 0.0:
		var hasil := "SERI"
		if skor[0] != skor[1]:
			hasil = "MENANG!" if skor[0] > skor[1] else "KALAH"
		_menu("%s\n%d - %d" % [hasil, skor[0], skor[1]], {"Main Lagi": _mulai, "Menu Utama": _ke_menu})
		return
	_cek_bola()
	_pilih_aktif()
	for p in pemain:
		if p == aktif:
			var j := (pad.dir + Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")).limit_length()
			p.jalan(Vector3(j.x, 0, j.y), 7.0 if pad.lari else 5.0, dt)
		else:
			_bot(p, dt)
	if pemilik:
		var target: Vector3 = pemilik.position + pemilik.basis.z * 0.6 + Vector3(0, 0.25, 0)
		bola.linear_velocity = (target - bola.position) * 15.0 + pemilik.velocity
	var b := bola.position
	if absf(b.x) > L and absf(b.z) < G and b.y < 2.2:
		var tim := 0 if b.x > 0 else 1
		skor[tim] += 1
		kebobolan = 1 - tim
		pemilik = null
		jeda_gol = 2.0
		pengumuman.text = "GOOOL!"

func _cek_bola() -> void:
	if pemilik:
		if _jarak(pemilik) > 1.8:
			pemilik = null
		return
	if bola.position.y > 1.5:
		return
	for p in pemain:
		var jangkau := 1.3 if p.kiper else 0.85
		var d: Vector3 = p.position - bola.position
		if p.cooldown <= 0.0 and p.stun <= 0.0 and Vector2(d.x, d.z).length() < jangkau:
			pemilik = p
			return

func _jarak(p) -> float:
	return p.position.distance_to(bola.position)

func _terdekat(tim: int):
	var hasil = null
	for p in pemain:
		if p.tim == tim and not p.kiper and (hasil == null or _jarak(p) < _jarak(hasil)):
			hasil = p
	return hasil

func _pilih_aktif() -> void:
	if pemilik and pemilik.tim == 0:
		aktif = pemilik
		return
	var dekat = _terdekat(0)
	if aktif.kiper or _jarak(dekat) + 2.0 < _jarak(aktif):
		aktif = dekat

func _bot(p, dt: float) -> void:
	var serang := 1.0 if p.tim == 0 else -1.0
	var tujuan: Vector3 = p.rumah
	if pemilik == p:
		tujuan = Vector3(serang * L, 0, 0)
		var ditekan := false
		for q in pemain:
			if q.tim != p.tim and q.position.distance_to(p.position) < 2.0:
				ditekan = true
		if absf(tujuan.x - p.position.x) < 8.0 and randf() < 1.5 * dt:
			_tembak(p)
		elif (p.kiper or ditekan) and randf() < 2.0 * dt:
			_oper(p)
	elif p.kiper:
		tujuan = Vector3(-serang * (L - 1.2), 0, clampf(bola.position.z, -G, G))
		if bola.position.distance_to(tujuan) < 4.0:
			tujuan = bola.position
	elif pemilik and pemilik.tim == p.tim:
		tujuan = Vector3(clampf(bola.position.x + serang * 5.0, -12, 12), 0, p.rumah.z * 1.5)
	elif p == _terdekat(p.tim):
		tujuan = bola.position
		if _jarak(p) < 1.6 and randf() < 1.2 * dt:
			_rebut(p)
	else:
		tujuan = Vector3(clampf(bola.position.x - serang * 4.0, -12, 12), 0, p.rumah.z)
	var beda: Vector3 = tujuan - p.position
	beda.y = 0
	p.jalan(beda.normalized() if beda.length() > 0.3 else Vector3.ZERO, 4.2, dt)

func _aksi(nama: String) -> void:
	if jeda_gol > 0.0:
		return
	if nama == "REBUT":
		_rebut(aktif)
	elif pemilik == aktif:
		if nama == "OPER":
			_oper(aktif)
		else:
			_tembak(aktif)

func _tendang(p, v: Vector3) -> void:
	pemilik = null
	p.cooldown = 0.5
	bola.linear_velocity = v

func _oper(p) -> void:
	var teman = null
	var nilai := -INF
	for q in pemain:
		if q != p and q.tim == p.tim:
			var d: Vector3 = q.position - p.position
			var n: float = p.basis.z.dot(d.normalized()) - d.length() * 0.03
			if n > nilai:
				nilai = n
				teman = q
	var arah: Vector3 = teman.position + teman.velocity * 0.4 - p.position
	_tendang(p, arah.normalized() * clampf(arah.length() * 1.5, 7.0, 16.0))

func _tembak(p) -> void:
	var z := pad.dir.y * G * 0.8 if p == aktif else randf_range(-G, G) * 1.2
	var arah: Vector3 = (Vector3((L + 1.0) * (1.0 if p.tim == 0 else -1.0), 0, z) - p.position).normalized()
	_tendang(p, arah * 17.0 + Vector3.UP * 2.5)

func _rebut(p) -> void:
	if pemilik == null or pemilik.tim == p.tim or p.cooldown > 0.0:
		return
	if p.position.distance_to(pemilik.position) < 1.6 and randf() < 0.6:
		pemilik.stun = 0.6
		pemilik = p
	else:
		p.cooldown = 0.7
		p.stun = 0.35
