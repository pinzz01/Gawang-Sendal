extends Control
signal aksi(nama: String)

var dir := Vector2.ZERO
var lari := false
var bertahan := false
var _joy := -1
var _lari := -1
var _asal := Vector2.ZERO

func _tombol() -> Dictionary:
	var t := {"LARI": size - Vector2(150, 330)}
	if bertahan:
		t["REBUT"] = size - Vector2(170, 140)
	else:
		t["TEMBAK"] = size - Vector2(150, 140)
		t["OPER"] = size - Vector2(340, 110)
	return t

func reset() -> void:
	dir = Vector2.ZERO
	lari = false
	_joy = -1
	_lari = -1

func _input(e: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if e is InputEventScreenTouch:
		if e.pressed:
			var t := _tombol()
			for nama in t:
				if e.position.distance_to(t[nama]) < 90:
					if nama == "LARI":
						lari = true
						_lari = e.index
					else:
						aksi.emit(nama)
					return
			if e.position.x < size.x * 0.45 and e.position.y > 120:
				_joy = e.index
				_asal = e.position
		elif e.index == _joy:
			_joy = -1
			dir = Vector2.ZERO
		elif e.index == _lari:
			_lari = -1
			lari = false
	elif e is InputEventScreenDrag and e.index == _joy:
		dir = ((e.position - _asal) / 100.0).limit_length()

func _draw() -> void:
	var pusat := _asal if _joy >= 0 else Vector2(180, size.y - 180)
	draw_circle(pusat, 100, Color(1, 1, 1, 0.18))
	draw_circle(pusat + dir * 100, 45, Color(1, 1, 1, 0.5))
	var t := _tombol()
	for nama in t:
		var p: Vector2 = t[nama]
		draw_circle(p, 80, Color(0, 0, 0, 0.4))
		draw_string(ThemeDB.fallback_font, p + Vector2(-80, 9), nama, HORIZONTAL_ALIGNMENT_CENTER, 160, 26)
