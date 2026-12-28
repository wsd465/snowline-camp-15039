extends SceneTree
const C=preload("res://config.gd")
var a
var log=[]
var frames=0
var path=OS.get_environment("EVIDENCE")
var hz=int(OS.get_environment("HZ"))
var out=OS.get_environment("FRAMES")
var visuals=0
var action_tape=[]
func _initialize():call_deferred("execute")
func shot(n):root.get_texture().get_image().save_png(path+"/"+n+".png")
func execute():
 a=load("res://arena.tscn").instantiate()
 a.manual=true
 root.add_child(a)
 var tape=[]
 if C.CAMP:
  for n in 4:tape.append([n*12,"wood"])
  for pair in [[52,"fire"],[64,"hut"],[76,"site"],[88,"fire"],[100,"site"],[112,"fire"],[124,"night"]]:tape.append(pair)
 else:
  for n in 20:tape.append([n,"up"])
  for pair in [[24,"fire"],[34,"aim"],[42,"fire"],[51,"aim"],[59,"fire"]]:tape.append(pair)
  for n in 145:tape.append([70+n,"right"])
  if C.HARD:
   for pair in [[220,"aim"],[226,"fire"],[232,"aim"],[240,"fire"],[250,"aim"],[262,"fire"],[270,"pulse"]]:tape.append(pair)
   for n in 145:tape.append([280+n,"right"])
 for j in 3:
  await process_frame
  RenderingServer.force_draw(false)
 if hz==30:shot("start")
 var accum=0
 var index=0
 var step=0
 var limit=500 if C.CAMP else 430 if C.HARD else 220
 while step<limit:
  accum+=60
  while accum>=hz and step<limit:
   accum-=hz
   while index<tape.size() and tape[index][0]==step:
    var k=tape[index][1]
    a.act(k)
    action_tape.append(tape[index])
    index+=1
   a.game.tick()
   step+=1
   if step%10==0:log.append(a.game.s.duplicate(true))
  a.sync()
  await process_frame
  RenderingServer.force_draw(false)
  visuals+=1
  if hz==30:
   if step==100:shot("active")
   if step==180:shot("crossing")
   root.get_texture().get_image().save_png(out+"/%04d.png"%frames)
   frames+=1
 if hz==30:
  shot("win")
  a.act("review")
  await process_frame
  RenderingServer.force_draw(false)
  shot("review")
 var result={"frames":visuals,"steps":step,"hz":hz,"input":action_tape,"states":log,"final":a.game.s}
 var f=FileAccess.open(path+"/render-"+str(hz)+".json",FileAccess.WRITE)
 f.store_string(JSON.stringify(result))
 f.close()
 print("render ",hz," frames=",visuals," steps=",step," phase=",a.game.s.phase," hp=",a.game.s.hp," points=",a.game.s.score)
 quit(0 if a.game.s.phase=="won" else 1)

