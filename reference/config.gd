extends RefCounted
const ID=15039
const CAMP=ID==15039
const HARD=ID==15042
const TOWER=CAMP or ID==15041
const TITLE="北岸 · 雪线营地"
const COLORS=['769eb4', 'a2d5d9', 'f09156']
const TARGETS=[]
static func initial(mode,n):
 return {"frame":0,"phase":"play","mode":mode,"stage":n,"paused":false,"note":"","score":0,"events":[],"wood":1,"temp":12,"shelter":0,"fires":[],"wind":1,"site":0,"night":false,"elapsed":0,"heat":0,"gather":0,"player":[128,274],"hp":3,"lit":[],"angle":0,"graze":0,"absorbed":0,"resolved":[],"wave":0,"flash":0,"beam":[],"shield":false,"inv":0,"bullets":[],"aim":0}

