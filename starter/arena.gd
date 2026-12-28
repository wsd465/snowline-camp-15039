extends Node2D
const C=preload("res://config.gd")
var game=preload("res://model.gd").new()
var buttons={}
var manual=false
var font=SystemFont.new()
var control=Control.new()
var review=-1
var audio=AudioStreamPlayer.new()
func _ready():
 font.font_names=PackedStringArray(["Microsoft YaHei","Noto Sans CJK SC","Arial"])
 add_child(control)
 add_child(audio)
 var top=[["ranked","正式 R"],["retry","重试 T"],["pause","暂停 P"]]
 if C.TOWER:top.append_array([["next","下一段"],["train0","练 1"],["train1","练 2"],["train2","练 3"]])
 else:top.append(["risk","无伤险线"])
 var below=[["wood","采木 +3"],["fire","篝火 −3"],["hut","风棚 −3"],["site","换位置"],["remove","拆火"],["wind","转风"],["night","入夜"]] if C.CAMP else [["aim","换目标 Q"],["fire","射击 空格"]]
 if C.HARD:below.append(["pulse","护盾 E"])
 below.append(["review","回看事件"])
 for row in [top,below]:
  var above=row==top
  var width=84 if above else 111
  var x=945-row.size()*width if above else 19
  for opt in row:
   var b=Button.new()
   b.position=Vector2(x,14 if above else 446)
   b.size=Vector2(width-5,37)
   b.text=opt[1]
   b.focus_mode=Control.FOCUS_NONE
   b.add_theme_font_override("font",font)
   b.add_theme_font_size_override("font_size",15)
   b.pressed.connect(act.bind(opt[0]))
   buttons[opt[0]]=b
   control.add_child(b)
   x+=width
 act("ranked")
func _exit_tree():
 for k in buttons:
  var cb=act.bind(k)
  if buttons[k].pressed.is_connected(cb):buttons[k].pressed.disconnect(cb)
func _input(e):
 if e is InputEventKey and e.pressed and not e.echo:
  var key={KEY_R:"ranked",KEY_T:"retry",KEY_P:"pause",KEY_Q:"aim",KEY_SPACE:"fire",KEY_E:"pulse",KEY_N:"next"}.get(e.keycode,"")
  if key!="":act(key)
 if not C.CAMP and e is InputEventMouseButton and e.pressed and e.button_index==1 and e.position.y>136 and e.position.y<430:act("at:%d:%d"%[e.position.x,e.position.y])
func act(k):
 if k=="review":
  if game.s.events.size():review=(review+1)%game.s.events.size()
 else:
  review=-1
  game.command(k)
 if not manual and DisplayServer.get_name()!="headless":
  var wav=AudioStreamWAV.new()
  var data=PackedByteArray()
  for n in 850:data.append(int(sin(n*0.15)*(1.0-n/850.0)*35)&255)
  wav.format=AudioStreamWAV.FORMAT_8_BITS
  wav.mix_rate=16000
  wav.data=data
  audio.stream=wav
  audio.play()
 sync()
func sync():
 var s=game.s
 if C.TOWER:
  for j in 3:buttons["train"+str(j)].disabled=j>=game.cleared
  buttons.next.disabled=s.phase!="won" or s.stage==2 or s.mode!="ranked"
 buttons.pause.text="继续 P" if s.paused else "暂停 P"
 queue_redraw()
func _physics_process(_dt):
 if manual:return
 if not C.CAMP:
  for k in ["up","down","left","right"]:
   if Input.is_action_pressed("ui_"+k):game.command(k)
 game.tick()
 sync()
func rect(x,y,w,h,c):draw_rect(Rect2(x,y,w,h),Color(c))
func dot(x,y,r,c):draw_circle(Vector2(x,y),r,Color(c))
func line(a,b,c,w=3):draw_line(a,b,Color(c),w,true)
func txt(x,y,t,z=17,c="e4f3ed"):draw_string(font,Vector2(x,y),str(t),HORIZONTAL_ALIGNMENT_LEFT,-1,z,Color(c))
func _draw():
 var s=game.s
 rect(0,0,960,540,"101f31")
 txt(20,41,C.TITLE,23,"ffdd99")
 var stage=("训练" if s.mode=="train" else "正式")+" %d / 3"%(s.stage+1) if C.TOWER else ("无伤险线" if s.stage else "常规航道")
 var status="已暂停" if s.paused else {"play":"进行中","won":"已完成","lost":"失败 · T 重试"}[s.phase]
 txt(22,84,stage+"    "+status,21,"ffcf83")
 txt(365,83,"%.1f 秒    得分 %d    正式累计 %d    最佳 %s"%[s.frame/60.0,s.score,game.total,str(game.best)],17)
 rect(18,132,924,300,C.COLORS[0])
 if C.CAMP:camp(s)
 else:sea(s)
 if C.CAMP:
  txt(672,116,"每秒净变化 %+d °C"%(s.heat+s.shelter*2-5-s.stage),16,"ffce89")
 else:
  var max_time=((720 if s.stage else 1080) if C.HARD else (600 if s.stage else 900))
  txt(744,116,"余 %.1f 秒"%((max_time-s.frame)/60.0),16,"ffce89")
 var text=s.note
 if review>=0 and review<s.events.size():text="回看 %d / %d    第 %d 帧    %s"%[review+1,s.events.size(),s.events[review][0],s.events[review][1]]
 if text=="":text="先采木两次，选址建篝火和风棚，入夜后保持体温高于零。" if C.CAMP else "方向键躲开中线，点击三座信标或 Q 换目标、空格发射。右上角撤离。"
 txt(22,516,text,17,"ffdb98")
func camp(s):
 txt(22,116,"库存 %d 木　温度 %d °C　热量 %d　风棚 %d　风向 %s　夜晚 %d / 6 秒"%[s.wood,s.temp,s.heat,s.shelter,"→" if s.wind==1 else "←",s.elapsed/60])
 if s.night:rect(18,132,924,300,"263851")
 dot(792,190,36,"f8db9e")
 for j in 23:
  var x=29+j*40
  var h=60+j*17%70
  draw_colored_polygon(PackedVector2Array([Vector2(x-85,335),Vector2(x,332-h),Vector2(x+90,335)]),Color("5b8092"))
 for j in 19:
  var x=35+j*48
  line(Vector2(x,296),Vector2(x,355),"214753",8)
  for n in 3:draw_colored_polygon(PackedVector2Array([Vector2(x-26,310+n*15),Vector2(x,262+n*15),Vector2(x+26,310+n*15)]),Color("23565d"))
 rect(18,352,924,80,"e1eee9")
 if s.shelter:
  rect(740,287,130,79,"915e4a")
  draw_colored_polygon(PackedVector2Array([Vector2(715,289),Vector2(801,221),Vector2(892,289)]),Color("e98b56"))
  rect(784,313,39,53,"433d41")
 for n in [-1,0,1]:
  var x=404+n*208
  rect(x-63,380,126,6,"e56b3b" if n==s.site else "82a6ad")
  txt(x-38,413,["西侧","营心","东侧"][n+1],18,"153d51")
  if n in s.fires:
   dot(x,339,34,"df6445")
   dot(x,345,22,"ffcc56")
   line(Vector2(x-28,374),Vector2(x+28,360),"794931",10)
   line(Vector2(x-28,360),Vector2(x+28,374),"794931",10)
func sea(s):
 txt(22,116,"耐久 %d　信标 %d / 3　目标 %d　擦边 %d　%s"%[s.hp,s.lit.size(),s.aim+1,s.graze,("轮次 %d / 2　吸收 %d　护盾 %s"%[s.wave+1,s.absorbed,"开" if s.shield else "关"]) if C.HARD else "避开旋转弹幕，留意横向光束"])
 for j in 12:
  for l in 6:
   var x=34+j*76+(l%2)*21
   line(Vector2(x,157+l*45),Vector2(x+30,157+l*45),C.COLORS[1],2)
 rect(852,139,83,73,"2b877d" if s.lit.size()==3 else "773e55")
 txt(868,181,"出口",19)
 if s.frame<31 or s.frame%180>148:rect(30,248,890,52,"d8665055")
 dot(480,292,34,"13283c")
 dot(480,292,25,C.COLORS[2])
 for j in 4:line(Vector2(480,292),Vector2(480,292)+Vector2.from_angle(s.angle+j*PI/2)*54,"ffe1a6",5)
 for j in 3:
  var x=C.TARGETS[j][0]
  var y=C.TARGETS[j][1]
  if j==s.aim:dot(x,y,30,"fff1ae")
  dot(x,y,25,"163644")
  dot(x,y,21,"65e4be" if j in s.lit else C.COLORS[2])
  txt(x-6,y+7,j+1,20,"142a38")
 for b in s.bullets:dot(b[1],b[2],4,"ffbc78")
 var p=Vector2(s.player[0],s.player[1])
 if s.flash:line(p,Vector2(s.beam[0],s.beam[1]),"fff8b3",3)
 if s.shield:draw_arc(p,25,0,TAU,36,Color("a5fcff"),3)
 draw_colored_polygon(PackedVector2Array([p+Vector2(-20,-13),p+Vector2(24,0),p+Vector2(-20,13),p+Vector2(-11,0)]),Color("ff6e5c" if s.inv else "b5f6e1"))
 dot(p.x,p.y,4,"1c3351")

