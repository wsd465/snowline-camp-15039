extends RefCounted
const C=preload("res://config.gd")
var s=C.initial("ranked",0)
var cleared=0
var best=[0,0,0]
var total=0
func contact(_d):return false
func collision(_id):pass
func command(k):
 if k in ["ranked","retry","risk"]:s=C.initial("ranked",0)
 elif k=="wood":s.wood+=3
 elif k=="right":s.player[0]=mini(893,s.player[0]+5)
 elif k=="left":s.player[0]=maxi(64,s.player[0]-5)
 else:s.note="已收到输入 · "+k
func tick():s.frame+=1

