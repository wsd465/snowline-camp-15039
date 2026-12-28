extends RefCounted
const C=preload("res://config.gd")
var s={}
var cleared=0
var best=[0,0,0]
var total=0
func _init():reset("ranked",0)
func reset(mode,n):
 s=C.initial(mode,n)
func event(t):
 s.events.append([s.frame,t])
 s.note=t
func finish(won,t):
 s.phase="won" if won else "lost"
 event(t)
 if won and s.mode=="ranked":
  s.score=100+(s.temp if C.CAMP else s.hp*10+s.graze)
  best[s.stage]=maxi(best[s.stage],s.score)
  if C.TOWER:cleared=maxi(cleared,s.stage+1)
  total+=s.score
func universal(k):
 if k=="ranked" or k=="risk":
  total=0
  reset("ranked",1 if k=="risk" and not C.TOWER else 0)
  return true
 if k=="retry":
  if s.phase=="won":total-=s.score
  reset(s.mode,s.stage)
  return true
 if k=="next":
  if C.TOWER and s.mode=="ranked" and s.phase=="won" and s.stage<2:reset("ranked",s.stage+1)
  return true
 if k.begins_with("train"):
  var n=int(k.right(1))
  if n<cleared:reset("train",n)
  return true
 if s.phase!="play":return true
 if k=="pause":s.paused=not s.paused;return true
 return s.paused

func warm():
 var heat=0
 for x in s.fires:
  if x==0:heat+=2
  elif x==-s.wind:heat+=3
 s.heat=heat
func command(k):
 if universal(k):return
 if s.night:return
 match k:
  "wood":
   if s.gather>=4:s.note="天色已晚，不能再采";return
   s.gather+=1
   s.wood+=3
   event("采集 +3")
  "site":
   s.site=1 if s.site==0 else -1 if s.site==1 else 0
  "fire","hut":
   if s.wood<3:s.note="至少需要 3 木材";return
   if k=="fire" and s.site in s.fires:s.note="此处已有篝火";return
   if k=="hut" and s.shelter:s.note="已有风棚";return
   s.wood-=3
   if k=="fire":
    s.fires.append(s.site)
    warm()
    event("篝火落位")
   else:
    s.shelter=1
    event("建成风棚")
  "remove":
   if not s.site in s.fires:s.note="此处没有篝火";return
   s.fires.erase(s.site)
   s.wood+=2
   warm()
   event("拆解返还 2")
  "wind":
   s.wind=-s.wind
   warm()
   event("风向改变")
  "night":
   s.night=true
   event("进入夜晚")
func tick():
 if s.paused or s.phase!="play":return
 s.frame+=1
 if not s.night:return
 s.elapsed+=1
 if s.elapsed%60:return
 if s.elapsed==180 and s.stage==2:
  s.wind=-s.wind
  warm()
  event("暴风转向")
 s.temp+=s.heat+s.shelter*2-5-s.stage
 event("温度 %d"%s.temp)
 if s.temp<=0:finish(false,"失温")
 elif s.elapsed==360:finish(true,"平安过夜")

