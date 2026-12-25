extends RefCounted

const MODULES := {
	"stall": preload("stall.glb"),
	"hoist": preload("hoist.glb"),
	"reeds": preload("reeds.glb"),
	"sun": preload("sun.glb"),
}


func make(key: String) -> Node3D:
	return MODULES[key].instantiate()
