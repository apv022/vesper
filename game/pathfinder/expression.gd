extends RefCounted

# No random draws from the campaign. A blink closes faster than it opens.
var effort:=0.
func animate(mesh:MeshInstance3D,game,dt:float):
 if mesh.get_blend_shape_count()!=2:return
 var t=fposmod(game.time,10.71)
 var blink=0.
 for at in [1.27,5.16,8.56]:
  blink=maxf(blink,smoothstep(at,at+.069,t)*(1.-smoothstep(at+.085,at+.20,t)))
 var f=game.you
 var exertion=clampf((f.body.velocity.length()-.5)*.109,0.,.68)
 if f.attack>=0. or f.hurt>0.:exertion=1.
 effort=lerpf(effort,exertion,1.-exp(-dt*(8. if exertion>effort else 2.2)))
 mesh.set_blend_shape_value(0,1. if f.hp<=0 else blink)
 mesh.set_blend_shape_value(1,clampf(effort+.07+.07*sin(game.time*2.7),0.,1.))
