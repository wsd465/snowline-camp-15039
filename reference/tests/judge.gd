extends Node
var a
var g
var cfg
var steps=[]
var checks=[]
var edge=[]
var tape=[]
var loss=[]
var neg=false
func check(id,actual,expected):
 checks.append({"id":id,"actual":actual,"expected":expected,"ok":actual==expected,"step":steps.size(),"frame":g.s.frame})
func hit(k,n=1):
 steps.append([k,n])
 for j in n:
  if k=="wait":g.tick()
  elif a.buttons.has(k):a.buttons[k].pressed.emit()
  else:a.act(k)
func snap():return g.s.duplicate(true)
func play(ops):
 for op in ops:hit(op[0],op[1])
func main_route():
 if cfg.CAMP:return [["wood",4],["fire",1],["hut",1],["site",1],["fire",1],["site",1],["fire",1],["night",1],["wait",360]]
 var path=[["up",20],["fire",1],["aim",1],["fire",1],["aim",1],["fire",1],["right",145]]
 if cfg.HARD:path.append_array([["aim",1],["fire",1],["aim",1],["fire",1],["aim",1],["fire",1],["right",145]])
 return path
func run():
 neg="negative" in OS.get_cmdline_user_args()
 cfg=load("res://config.gd")
 a=load("res://arena.tscn").instantiate()
 a.manual=true
 add_child(a)
 g=a.game
 tape=main_route()
 var direct=snap()
 hit("pause")
 var paused=snap()
 hit("wood" if cfg.CAMP else "right")
 hit("wait",90)
 check("R5.pause",[snap()==paused,g.s.paused],[true,true])
 hit("pause")
 hit("wait")
 check("R5.resume",g.s.frame,1)
 hit("ranked",2)
 check("R5.twice",snap(),direct)
 if cfg.CAMP:
  hit("wood")
  check("R5.single",g.s.wood,4)
  hit("wood")
  hit("fire")
  hit("hut")
  hit("site")
  hit("fire")
  check("R2.boundary",g.s.wood,2 if neg else 1)
  check("R1.cost",[g.s.fires.size(),g.s.shelter],[1,1])
  hit("site",2)
  edge.append(snap())
  hit("remove")
  edge.append(snap())
  hit("remove")
  edge.append(snap())
  check("R6.once",[edge[0].wood,edge[1].wood,edge[1].heat,edge[2].wood,edge[2].heat],[1,3,0,3,0])
  hit("site")
  hit("fire")
  check("R6.cold",g.s.heat,0)
  hit("wind")
  check("R6.turn",g.s.heat,3)
  hit("remove")
  hit("wind")
  check("R6.restore",[g.s.heat,g.s.wind,g.s.wood],[0,1,2])
  hit("ranked")
  hit("wood")
  hit("site")
  hit("wind")
  hit("fire")
  check("R6.order",g.s.heat,3)
  loss=[["ranked",1],["night",1],["wait",360]]
 else:
  hit("right")
  check("R5.single",g.s.player[0],133)
  var count=0
  for n in [4,5,6]:
   if g.contact(n):count+=1
  check("R2.boundary",count,3 if neg else 2)
  hit("ranked")
  hit("fire",2)
  check("R1.once",g.s.lit.size(),1)
  hit("aim")
  hit("fire")
  hit("up",20)
  hit("right",145)
  check("R1.lock",[g.s.lit.size(),g.s.phase,g.s.wave],[2,"play",0])
  hit("ranked")
  hit("wait",30)
  check("R1.beam",g.s.hp,2)
  if cfg.HARD:
   hit("ranked")
   hit("pulse")
   edge.append(snap())
   g.collision(300)
   edge.append(snap())
   g.collision(300)
   edge.append(snap())
   check("R6.once",[edge[1].absorbed,edge[2].absorbed,edge[2].hp],[1,1,3])
   hit("risk")
   hit("wait",30)
   play(tape)
   check("R3.trap",g.s.phase,"lost")
  loss=[["ranked",1],["wait",1200]]
 play(loss)
 check("R5.loss",g.s.phase,"lost")
 var saved=snap()
 hit("wait",30)
 hit("wood" if cfg.CAMP else "right")
 check("R5.freeze",snap(),saved)
 hit("retry")
 check("R5.reset",snap(),direct)
 play(tape)
 check("R1.win",g.s.phase,"won")
 var total=g.total
 var win=snap()
 hit("wait",150)
 check("R5.lock",[snap()==win,g.total],[true,total])
 if cfg.TOWER:
  check("R3.first",g.cleared,1)
  hit("train0")
  play(tape)
  check("R3.training",[g.cleared,g.total],[1,total])
  hit("ranked")
  play(tape)
  check("R3.repeat",g.cleared,1)
  hit("next")
  play(tape)
  check("R3.second",g.cleared,2)
  hit("next")
  play(tape)
  check("R3.final",[g.cleared,g.s.phase],[3,"won"])
 else:
  var record=g.best[0]
  check("R3.base",[record>0,g.best[1]],[true,0])
  hit("risk")
  hit("retry")
  play(tape)
  check("R3.risk",[g.best[0],g.best[1]>0,g.s.phase],[record,true,"won"])
 if not cfg.CAMP:
  hit("risk" if not cfg.TOWER else "ranked")
  var lap=-1
  var t=0
  for n in 600:
   if g.s.wave!=lap:
    t=0
    lap=g.s.wave
   if t<24:hit("up")
   if t==24:
    if lap:hit("aim")
    if cfg.HARD:hit("pulse")
    hit("fire")
   if t==26 or t==28:
    hit("aim")
    hit("fire")
   if t>=(24 if cfg.HARD else 25):hit("right")
   hit("wait")
   t+=1
   if g.s.phase!="play":break
  check("R3.timed",[g.s.phase,g.s.hp==3 or cfg.TOWER],["won",true])
 var good=simulate(30,false)
 var other=simulate(120,false)
 var bad=simulate(30,true)
 var delta=difference(good,other)
 var changed=difference(good,bad)
 check("R4.replay",[delta,good[-1].phase],[-1,"won"])
 check("R4.change",changed,0)
 hit("review")
 check("R4.inspect",a.review,0)
 var errors=checks.filter(func(x):return not x.ok)
 var path=OS.get_environment("EVIDENCE")
 var f=FileAccess.open(("user://" if not path else path+"/")+("negative.json" if neg else "results.json"),FileAccess.WRITE)
 f.store_string(JSON.stringify({"checks":checks,"inputs":steps,"success":tape,"failure":loss,"edge":edge,"replay30":good,"replay120":other,"mutated":bad,"firstDifference":delta,"firstMutation":changed},"  "))
 f.close()
 print("checks=",checks.size()," failed=",errors.size()," first=",errors[0].id if errors else "none")
 get_tree().quit(0 if errors.is_empty() else 1)
func simulate(hz,change):
 var out=[]
 hit("ranked")
 var accum=0
 for j in tape.size():
  var k=tape[j][0]
  var n=tape[j][1]
  if change and j==0:k="site" if cfg.CAMP else "left"
  for t in n:
   if k!="wait":a.act(k)
   if k=="wait" or not cfg.CAMP:
    while accum<hz:accum+=60
    accum-=hz
    g.tick()
  out.append(snap())
 return out
func difference(x,y):
 for j in x.size():
  if x[j]!=y[j]:return j
 return -1

