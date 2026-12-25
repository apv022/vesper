extends Node
## Optional, session-only investigation. Mount below the dress layer after journey._ready.
const BOOK := preload("res://Book.ttf")
const SEAL := preload("res://siltroad/surfaces/stamp.png")
const SILK := preload("res://siltroad/surfaces/indigo.png")
const SUN := preload("res://siltroad/surfaces/sun.png")
const SITES := [Vector3(-5.67,0,16.31), Vector3(26,0,18), Vector3(45,0,15.54)]
const CLUES := [
	["Dyer’s hem", "A red thread joins two rings.\nThe knot is under the dye."],
	["Salt Bridge", "Two rings on the freight stamp.\nThe left rim has a nick."],
	["Silk Exchange", "A nick in the left ring. Red silk\nruns through the old holes."]
]
const NEXT := ["Find the Rose Market dyer.", "Try the Salt Bridge arch.", "Check the Silk Exchange."]
var game
var nearby := -1
var seen := 0
var reading := false
var card := PanelContainer.new()
var caption := Label.new()
var icon := TextureRect.new()
var flags: Array[MeshInstance3D] = []
var held := {}


func _ready() -> void:
	game = get_parent().get_parent()
	add_child(card)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.z_index = 72
	card.hide()
	var border := StyleBoxFlat.new()
	border.bg_color = Color("091925ee")
	border.border_color = Color("be9154")
	border.set_border_width_all(1)
	border.set_corner_radius_all(6)
	border.set_content_margin_all(10)
	card.add_theme_stylebox_override("panel",border)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",12)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(row)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(54,54)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(icon)
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.add_theme_font_override("font",BOOK)
	caption.add_theme_font_size_override("font_size",21)
	caption.add_theme_color_override("font_color",Color("ffe2ac"))
	row.add_child(caption)
	# Two cloth samples attached to the stall fronts and one below the bridge seal.
	for i in SITES.size():
		var yaw: float = [1.08,PI*.5,1.31][i]
		var anchor := Node3D.new()
		add_child(anchor)
		anchor.rotation.y = yaw
		anchor.position = SITES[i] + anchor.basis * (Vector3(-1.12,2.05,.93) if i!=1 else Vector3(0,5.24,1.54))
		var patch := MeshInstance3D.new()
		anchor.add_child(patch)
		var square := QuadMesh.new()
		var edge := .91 if i==1 else .53
		square.size = Vector2.ONE*edge
		square.center_offset = Vector3.DOWN*edge*.5
		patch.mesh = square
		patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		patch.visibility_range_end = 36
		var weave := StandardMaterial3D.new()
		weave.albedo_texture = SILK
		weave.cull_mode = BaseMaterial3D.CULL_DISABLED
		weave.roughness = .84
		patch.material_override = weave
		patch.hide()
		flags.append(patch)


func _site() -> int:
	if game.panel!="" or game.you.hp<=0 or game.story.combat_near:
		return -1
	var pos: Vector3 = game.you.body.global_position
	for i in SITES.size():
		if pos.distance_squared_to(SITES[i]) < 3.2*3.2:
			return i
	return -1


func _process(_delta: float) -> void:
	var site := _site()
	if site!=nearby:
		nearby = site
		reading = false
		_refresh()


func _refresh() -> void:
	card.visible = nearby>=0
	if nearby<0:
		return
	icon.texture = SUN if seen==7 else SEAL
	var count := 0
	var next := ""
	for i in SITES.size():
		if seen & (1<<i):
			count += 1
		elif next.is_empty():
			next = NEXT[i]
	var action := "Read" if seen & (1<<nearby) else "Inspect"
	if not reading:
		var key := "Tap" if game.mobile else "C"
		caption.text = "%s   %s   ·   %d/3\n%s" % [key,action,count,CLUES[nearby][0]]
	else:
		var end := next if seen!=7 else "One bolt, restamped.\nSun flags mark the trail."
		caption.text = "%s   ·   %d/3\n%s\n%s" % [CLUES[nearby][0],count,CLUES[nearby][1],end]
	card.position = Vector2(26,116)
	if game.mobile and game.touch_ui:
		card.position += game.touch_ui.area.position
	card.reset_size()


func _inspect() -> void:
	if nearby<0 or nearby!=_site():
		return
	reading = not reading
	if (seen & (1<<nearby)) == 0:
		seen |= 1<<nearby
		var patch := flags[nearby]
		patch.scale.y = .02
		patch.show()
		create_tween().tween_property(patch,"scale:y",1.0,.43).set_trans(Tween.TRANS_SINE)
		if seen==7:
			for flag in flags:
				flag.material_override.albedo_texture = SUN
	_refresh()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.keycode==KEY_C and event.is_pressed() and not event.echo:
		if card.visible and nearby==_site():
			_inspect()
			get_viewport().set_input_as_handled()
		return
	if not game.mobile:
		return
	var pointer := -1
	if event is InputEventScreenTouch:
		pointer = event.index
	elif not (event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.device!=-1):
		return
	var inside := card.visible and card.get_global_rect().has_point(event.position)
	if event.is_pressed() and inside:
		held[pointer] = nearby
	elif not event.is_pressed() and held.has(pointer):
		if inside and held[pointer]==nearby and not event.canceled:
			_inspect()
		held.erase(pointer)
	else:
		return
	get_viewport().set_input_as_handled()
