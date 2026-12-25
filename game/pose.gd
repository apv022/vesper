extends RefCounted
## One state per actor. Model coordinates are Y up, +Z forward, +X anatomical left.
var _home: Transform3D
var _bound: Node3D
var _part := {}
var _base := {}
var _weapon: Node3D
var _pole := false
var _clay := false
var _jointed := false
var _previous := -1.0
var _brace := 0.0
var _fall := 0.0
var _flight := 0.0
var _pace := 0.0
var _motion := 0.0

func _bind(model: Node3D) -> void:
	_bound = model
	_home = model.transform
	_part.clear()
	_base.clear()
	_weapon = null
	for key in ["Head", "LegL", "LegR", "ArmL", "ArmR", "ForearmL", "ForearmR", "ShinL", "ShinR", "Sword", "Polearm", "Blade"]:
		var n := model.find_child(key, true, false) as Node3D
		if n != null:
			_part[key] = n
			_base[key] = n.transform
			if key in ["Sword", "Polearm", "Blade"]:
				_weapon = n
	_pole = _part.has("Polearm")
	_clay = _part.has("Blade")
	_jointed = _part.has("ShinL")

func _set_pose(key: String, angles: Vector3, offset := Vector3.ZERO) -> void:
	if _part.has(key):
		var bind: Transform3D = _base[key]
		_part[key].transform = Transform3D(Basis.from_euler(angles) * bind.basis, bind.origin + offset)

func _window(t: float, start: float, up: float, down: float, end: float) -> float:
	return smoothstep(start, up, t) * (1.0 - smoothstep(down, end, t))

func apply(rig: Node3D, clock: float, stride: float, speed: float, attack: float, guard: bool, dodge: float, hit: float, airborne: bool, dead: bool) -> void:
	if rig != _bound:
		_bind(rig)
	var dt := clampf(clock - _previous, 0.0, .1) if _previous >= 0.0 else .033
	_previous = clock
	_brace = move_toward(_brace, 1.0 if guard and not dead else 0.0, dt * 8.5)
	_flight = move_toward(_flight, 1.0 if airborne and not dead else 0.0, dt * 8.0)
	_fall = move_toward(_fall, 1.0 if dead else 0.0, dt * 1.75)
	_motion = move_toward(_motion, clampf(speed / 3.0, 0.0, 1.0), dt * 9.0)
	var collapse := smoothstep(0.0, 1.0, _fall)
	var tuck := _window(dodge, 0, .21, .76, 1.0)
	var spin := TAU * smoothstep(.085, .89, dodge)
	var wind := _window(attack, 0, .19 if _clay else .245, .318 if _clay else .265, .43)
	var blow := _window(attack, .31 if _clay else .248, .43, .448, .655)
	var after := _window(attack, .448, .655, .735, 1)
	var action := minf(1.0, wind + blow + after)
	var block := _brace * (1.0 - action) * (1.0 - tuck)
	_pace = lerpf(_pace, speed, 1.0 - exp(-11.0 * dt))
	var run := smoothstep(2.6, 6.8, _pace)
	var gait := _motion * (1.0 - _flight) * (1.0 - tuck) * (1.0 - collapse)
	var walk := gait * (1.0 - .52 * action - .33 * block)
	var phase := cos(stride)
	var breath := sin(clock * 2.45) * (1.0 - gait) * (1.0 - collapse)
	var recoil := smoothstep(0, 1, hit) * (1.0 - collapse)
	var catch := _window(attack, .645, .76, .795, 1.0)
	var lean := .036 + .16 * run * walk + .14 * block + .24 * blow + .18 * after - .073 * catch - .18 * recoil + .42 * tuck
	var twist := -.116 * phase * walk - .63 * wind + .27 * blow + .58 * after + .23 * block + .18 * recoil
	var bank := .052 * sin(stride) * walk + .10 * wind - .13 * after + .17 * recoil
	var bob := .005 * breath - .059 * block - .065 * wind - .033 * after - .07 * recoil
	bob += (.038 * sin(2 * stride) + .021 * run) * gait
	# Rotate around the pelvis. Ground travel belongs to the game controller.
	var centre := Vector3(0, .92, 0)
	var rotation := Basis.from_euler(Vector3(lean + spin - 1.60 * collapse, twist * (1.0 - tuck), bank))
	var shift := Vector3(.026 * sin(stride) * walk, bob - .31 * tuck - .77 * collapse, .12 * blow - .052 * wind - .04 * block)
	rig.transform = _home * Transform3D(rotation, centre - rotation * centre + shift)
	_set_pose("Head", Vector3(-.72 * lean + .046 * breath + .64 * tuck - .22 * recoil, -.79 * twist + .05 * sin(clock * 1.12), -.56 * bank + .29 * collapse))
	var shoulder := Basis.IDENTITY
	var elbow := Basis.IDENTITY
	for i in [1.0, -1.0]:
		var left: bool = i > 0.0
		var side := "L" if left else "R"
		var step: float = i * phase
		var swing: float = maxf(0.0, -sin(stride) * i)
		var knee := (.43 + .95 * run) * swing * gait + .14 * gait + (.12 - .11 * step) * gait * run + .38 * block
		var thigh := -step * (.40 + .31 * run) * walk - .59 * knee - lean
		thigh += (.26 if left else -.3) * (wind + block) + (-.28 if left else .27) * (blow + after)
		thigh += (-.83 if left else .34) * _flight
		knee += (.57 if left else 1.09) * _flight
		if not _jointed:
			thigh += .45 * knee
		thigh = lerpf(thigh, -2.30 if _jointed else -.89, tuck)
		knee = lerpf(knee, 2.05, tuck)
		thigh = lerpf(thigh, .10 if left else -.08, collapse)
		knee *= 1.0 - collapse
		if not _jointed:
			thigh -= .07 * swing * gait
		var spread: float = i * (.024 + .105 * block + .097 * action + .13 * collapse)
		_set_pose("Leg" + side, Vector3(thigh, -.89 * twist, spread - bank))
		_set_pose("Shin" + side, Vector3(knee, 0, 0))
		var curl := -.07 - .99 * run * walk - .14 * walk - .49 * _flight
		var arm := Vector3(step * (.44 + .36 * run) * walk - .37 * curl + .016 * breath, 0, i * (.034 + .046 * walk + .52 * _flight))
		if left:
			arm = arm.lerp(Vector3(-.83, -.45, .14), wind)
			arm = arm.lerp(Vector3(.57, -.38, .51), blow + after)
			arm = arm.lerp(Vector3(-.81, -.59, .12), block)
			curl = lerpf(curl, -1.24, block + wind)
		else:
			arm.x *= .58
			arm = arm.lerp(Vector3(-1.43, -.98, -.43), wind)
			arm = arm.lerp(Vector3(-1.42, .07, -.13), blow)
			arm = arm.lerp(Vector3(-.93, .85, -.15), after)
			arm = arm.lerp(Vector3(-.58, .18, -.19), block)
			curl = lerpf(curl, -.96, wind)
			curl = lerpf(curl, -.11, blow + after)
			curl = lerpf(curl, -1.41, block)
		arm.x += .36 * recoil
		arm.z += i * .26 * recoil
		if not _jointed:
			arm.x += curl * .39
		arm = arm.lerp(Vector3(-1.53, .15 * i, i * .32), tuck)
		curl = lerpf(curl, -1.03, tuck)
		arm = arm.lerp(Vector3(.05, 0, .47 * i), collapse)
		curl *= 1.0 - collapse
		_set_pose("Arm" + side, arm, Vector3(0, .006 * breath, 0))
		_set_pose("Forearm" + side, Vector3(curl, 0, 0))
		if not left:
			shoulder = Basis.from_euler(arm)
			elbow = Basis.from_euler(Vector3(curl, 0, 0)) if _jointed else Basis.IDENTITY
	# Aim the weapon from the palm in model space, regardless of the blade's rest angle.
	if _weapon != null:
		var hand := rotation * shoulder * elbow
		var rest := Vector3(-.157, -.484, .861).normalized()
		if _clay:
			rest = Vector3(-.294, -.479, .553).normalized()
		if _pole:
			rest = Vector3(-.07, 1, .052).normalized()
		var aim := Vector3(-.22, -.43 - .057 * phase * walk, .81)
		if _pole:
			aim = Vector3(-.17, 1, .22 + .35 * walk)
		aim = aim.lerp(Vector3(-.79, .69, -.21), wind)
		aim = aim.lerp(Vector3(.07, -.045, 1), blow)
		aim = aim.lerp(Vector3(.93, -.39, .36), after)
		aim = aim.lerp(Vector3(.53, .89, .18), block)
		aim = aim.lerp(Vector3(-1, .04, .07), tuck)
		aim = aim.lerp(Vector3(-.93, 0, .35), collapse)
		var target := hand.transposed() * aim.normalized()
		_weapon.basis = Basis(Quaternion(rest, target))
	# Keep the planted heel or toe at ground level, allowing a running flight phase.
	var local := _home.affine_inverse() * rig.transform
	var ground := 10.0
	for side in ["L", "R"]:
		var leg: Node3D = _part.get("Leg" + side)
		if leg == null:
			return
		var foot := local * leg.transform
		if _jointed:
			var shin: Node3D = _part["Shin" + side]
			foot *= shin.transform
		var sole := .51 if _jointed else (.941 if _pole else .895)
		var toe := foot * Vector3(0, -sole, .20)
		var heel := foot * Vector3(0, -sole, -.09)
		ground = minf(ground, minf(toe.y, heel.y))
		if tuck > 0.0:
			ground = minf(ground, (foot * Vector3(0, .02 if _jointed else -.41, 0)).y - .07)
	var prone := maxf(tuck, collapse)
	if prone > 0.0:
		var skull: Node3D = _part["Head"]
		var crown := local * skull.transform
		ground = minf(ground, (crown * Vector3(0, .13, 0)).y - (.19 if _pole else .128))
		if _pole:
			ground = minf(ground, (crown * Vector3(0, .18, -.22)).y)
		if _clay:
			ground = minf(ground, (local * Vector3(0, 1.56, -.08)).y - .04)
		if not _jointed:
			ground = minf(ground, (local * Vector3(0, .75, -.132)).y - .039)
		ground = minf(ground, (local * Vector3(0, 1.34, -.09 if _jointed else 0)).y - .193)
		ground = minf(ground, (local * Vector3(0, .92, 0)).y - .14)
		for side in ["L", "R"]:
			var arm: Node3D = _part["Arm" + side]
			var palm := local * arm.transform
			if _jointed:
				var fore: Node3D = _part["Forearm" + side]
				palm *= fore.transform
			ground = minf(ground, (palm * Vector3(0, -.312 if _jointed else -.63, .08)).y - .065)
			if _pole and side == "R":
				var staff: Transform3D = palm * _weapon.transform
				ground = minf(ground, (staff * Vector3(-.13, 1.24, .04)).y - .127)
	var balance := maxf(prone, 1.0 - smoothstep(2.3, 5.8, speed))
	rig.position.y -= minf(ground, maxf(0, ground) * balance) * (1.0 - _flight)
