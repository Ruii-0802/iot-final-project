import { S, VOLS, TITLES, ENDINGS, chapter, ending } from '../game/Story'
import { Session } from '../game/Session'
import { notes, logPages, hint, solution } from '../game/Script'
import { Frame, W, H, MILK, GOLD, INK, SOFT, OLD, PRINT, BRUSH, CELL, CLEAR, FADE, RED, TEAL, PALE, RUST } from './Layout'
import { bubbles } from './Threads'

function topline(b: Frame,s: string,t: string = ''): void {
  b.pic('@crest',34,16,62,25)
  b.text(106,8,310,42,s,25,MILK,BRUSH)
  if (t) b.text(300,13,421,34,t,13,SOFT,PRINT,2)
  b.rule(36,55,748)
  b.small('close','close','返回',749,9)
}
function link(b: Frame,action: string,icon: string,s: string,x: number,y: number,w: number = 78): void {
  b.icon(icon,x+3,y+10,18)
  b.text(x+29,y,w-27,38,s,15,MILK,PRINT)
  b.hit(action,s,x-3,y,w+4,40,5)
}
export function title(b: Frame,g: Session): void {
  const v=g.book.volume
  const started=g.book.current[v]!==''
  const ended=g.run.stage===S.End
  b.base='hero'
  b.rain()
  b.shade(0,0,515,H,'#DD091925',FADE,90)
  b.shade(0,258,W,122,FADE,'#AE081823')
  b.pic('@crest',63,50,63,25)
  b.text(139,50,235,26,'雨 夜 互 动 小 说',13.2,OLD,PRINT)
  const x=[56,129,203,278]
  const y=[79,86,78,90]
  for (let i=0;i<4;i++) {
    b.center(x[i]+2,y[i]+3,82,90,'桥头楼上'.charAt(i),75,'#A806131C',BRUSH)
    b.center(x[i],y[i],82,90,'桥头楼上'.charAt(i),75,MILK,BRUSH).motion='ink'+i
  }
  b.badge(362,140,VOLS[v])
  b.pic('@ribbon',56,159,334,32)
  b.text(65,196,62,22,['第一篇','第二篇'][v],13,GOLD)
  b.box(118,201,1,12,'#99ECD2A4')
  b.text(132,195,263,24,TITLES[v]+(started ? '  ·  '+(ended ? '已读完' : chapter(g.run.stage,v)) : ''),14,MILK)
  b.button('start',ended ? '回看篇末' : started ? '继续阅读' : '开始故事',63,231,178,46,true,true)
  b.button('books','选择篇目',254,231,119,46)
  link(b,'collection','album','结尾收藏',63,288,102)
  b.text(162,289,50,36,g.book.unlocked()+' / 2',13,TEAL,CELL)
  b.box(216,302,.8,12,'#77D1BD9D')
  link(b,'settings','cog','设置',236,288,83)
  b.text(63,342,435,24,'故事涉及家庭伤害、失联与自伤念头，请按自己的节奏阅读。',11.8,'#C2CFD0',CELL)
}
function books(b: Frame,g: Session): void {
  b.overlay('#ED0B1C28')
  topline(b,'选择篇目','两篇共用开场与线索，各自保存进度')
  const names=['room','lookup']
  const desc=['水漫过门缝。桌上放着一本旧日记，\n最后一页却翻不开了。','同一间卧室。雨声停了一会儿，\n楼上有谁吹了一声口哨。']
  for (let i=0;i<2;i++) {
    const x=37+i*383
    const a=g.book.current[i]
    const p=g.book.file(i).stage
    const on=i===g.book.volume
    b.box(x,73,363,280,'#18303E',8,on ? GOLD : '#86BBC5C8',on ? 1.2 : .72)
    b.pic(names[i],x+1,74,361,151,7)
    b.shade(x+1,124,361,103,FADE,'#FF18303E')
    b.badge(x+19,93,VOLS[i])
    b.text(x+20,174,314,43,TITLES[i],27,MILK,BRUSH)
    b.text(x+21,223,320,57,desc[i],15,SOFT,PRINT,0,24)
    b.rule(x+20,294,322,'#629BC2CD')
    const status=a ? (p===S.End ? '已读完   ·   回看篇末' : '继续   ·   '+chapter(p,i)) : '从头阅读'
    b.text(x+20,301,273,44,status,15,GOLD)
    b.icon('arrow',x+317,313,20)
    b.hit('vol'+i,TITLES[i]+'，'+status,x,73,363,280,7)
  }
}
function collection(b: Frame,g: Session): void {
  b.overlay('#F00C1D2A')
  topline(b,'结尾收藏','已读到  '+g.book.unlocked()+' / 2     ·     回放不会更改进度')
  const art=['place2','lookup']
  for (let i=0;i<2;i++) {
    const x=37+i*383
    const unlocked=g.book.keepsakes[i]!==''
    b.box(x,79,363,260,'#1C3241',7,'#96DBC79B')
    b.pic(art[i],x+1,80,361,217,6,unlocked ? 1 : .21)
    b.shade(x+1,142,361,155,FADE,'#FF1C3241')
    b.badge(x+18,98,VOLS[i],unlocked)
    if (unlocked) {
      b.center(x+8,210,347,50,ENDINGS[i],29,MILK,BRUSH)
      b.center(x+8,279,347,45,'重温这一幕',15,GOLD)
      b.hit('end'+i,'回放'+ENDINGS[i],x,79,363,260,7)
    } else {
      b.icon('lock',x+166,147,31)
      b.center(x+8,213,347,42,'尚未读到',17,SOFT)
      b.center(x+8,279,347,45,'读完第'+['一','二'][i]+'篇',14,OLD)
    }
  }
}
function paperPanel(b: Frame,t: string,sub: string=''): void {
  b.overlay()
  b.box(189,29,442,322,'#FB122B39',8,'#A5D3BD94',1)
  b.box(195,35,430,310,CLEAR,5,'#45D9C394',.65)
  b.text(221,47,331,40,t,26,MILK,BRUSH)
  b.small('close','close','返回',569,43)
  b.rule(221,92,377)
  if (sub) b.text(222,103,376,31,sub,14,SOFT)
}
function pause(b: Frame,g: Session): void {
  paperPanel(b,g.memory ? '回放暂停' : '暂停阅读','第'+['一','二'][g.run.volume]+'篇  ·  '+TITLES[g.run.volume]+'    /    '+chapter(g.run.stage,g.run.volume))
  b.button('close','继续阅读',221,149,377,45,true,true)
  b.button('settings','声音与阅读',221,207,182,44)
  b.button('home',g.memory ? '返回收藏' : '回到书封',416,207,182,44)
  if (!g.memory) {
    b.button('forks','回到分岔',221,264,182,44)
    b.button('restart','本篇重读',416,264,182,44)
  } else b.center(215,263,390,44,'回放期间，原来的阅读位置保持不变。',14,TEAL)
}
function settings(b: Frame,g: Session): void {
  paperPanel(b,'声音与阅读')
  const a=[g.book.music,g.book.effects,g.book.instant,g.book.calm]
  const key=['music','effects','instant','motion']
  const title=['背景音乐','音效与低语','消息直接显示','减弱动效，手动切镜']
  for (let i=0;i<4;i++) {
    const y=97+i*44
    b.text(222,y,278,42,title[i],15,MILK)
    b.text(497,y,35,42,a[i]?'开':'关',13,a[i]?TEAL:SOFT,CELL,2)
    b.box(548,y+10,48,23,a[i]?'#5A9D92':'#435763',12)
    b.box(a[i]?576:551,y+13,17,17,MILK,9)
    b.hit(key[i],title[i]+(a[i]?'已开启':'已关闭'),217,y,385,43,4)
  }
  b.rule(222,278,373)
  link(b,'credits','book','关于作品',221,288,143)
  if (g.bad) b.button('retry','重试保存',468,287,127,38)
  else b.text(389,287,207,40,'本地自动保存',13,TEAL,CELL,2)
}
function jumps(b: Frame,g: Session): void {
  paperPanel(b,'回到分岔','选择读过的位置，确认后从那里继续。')
  const places=[S.Joined,S.Street,S.Question,S.Choice]
  const labels=['进入读者群','古城照片','楼上的人','第一句回应']
  const ids=['group','street','mystery','reply']
  for (let i=0;i<4;i++) {
    const x=221+(i%2)*195
    const y=149+Math.floor(i/2)*67
    if (g.book.checkpoint(g.run.volume,places[i])) b.button(ids[i],labels[i],x,y,181,51,false,true)
    else {
      b.box(x,y,181,51,'#182E39',5,'#366E8590')
      b.icon('lock',x+16,y+17,17).opacity=.5
      b.center(x+18,y,157,51,labels[i],14,'#9AB1B8')
    }
  }
  b.text(221,276,374,47,'另一篇的进度和所有结尾收藏都会保留。',13,TEAL)
}
function notebook(b: Frame,g: Session): void {
  b.overlay('#FA0E212D')
  const a=notes(g.run,g.waiting())
  const log=logPages(g.run,g.waiting())
  const chat=g.panel==='log'
  const count=chat ? log.length : a.length
  b.text(45,9,129,42,'我的手记',25,MILK,BRUSH)
  if (chat) b.button('notes','文字摘记',223,10,137,38)
  else b.center(223,10,137,38,'文字摘记',15,GOLD)
  if (log.length>0) {
    if (!chat) b.button('log','群聊回看',372,10,137,38)
    else b.center(372,10,137,38,'群聊回看',15,GOLD)
  }
  b.small('close','close','退出手记',746,9)
  b.rule(41,56,738)
  if (count===0) {
    b.pic('@crest',345,115,130,51)
    b.center(100,183,620,42,'还没有摘记。',22,MILK,BRUSH)
    b.center(100,223,620,40,'翻过的日记、消失的评论和群里的线索都会留在这里。',15,SOFT)
  } else if (chat) {
    bubbles(b,g,log[g.page],112,62,588,245,true)
  } else {
    const c=a[g.page]
    b.pic(c.art,52,88,289,193,6)
    b.box(52,88,289,193,CLEAR,6,'#98D9C399')
    b.text(373,78,398,43,c.title,24,GOLD,BRUSH)
    b.text(373,126,387,149,c.body,15.8,MILK,PRINT,0,25)
    if (g.page===0) link(b,'listen','sound','重听低语',372,269,128)
  }
  b.rule(41,312,738)
  if (g.page>0) b.button('prev','上一页',51,324,119,40)
  if (g.page<count-1) b.button('more','下一页',650,324,119,40)
  if (count) b.center(310,322,200,42,(g.page+1)+'   /   '+count,15,OLD)
}
export function overlay(b: Frame,g: Session): void {
  const p=g.panel
  if (p==='books') books(b,g)
  else if (p==='collection') collection(b,g)
  else if (p==='pause') pause(b,g)
  else if (p==='settings') settings(b,g)
  else if (p==='forks') jumps(b,g)
  else if (p==='notes' || p==='log') notebook(b,g)
  else if (p==='cross') {
    const v=1-g.run.volume
    const prior=g.book.current[v]!==''
    b.overlay('#FB0B1C28')
    b.pic(v===1?'place1':'place2',0,0,W,H)
    b.shade(0,0,W,H,'#F4081724','#4B081724',90)
    b.small('close','close','取消',749,9)
    b.badge(53,47,VOLS[v])
    b.text(92,39,481,40,'另一篇   /   '+TITLES[v],16,OLD)
    b.text(52,98,554,109,v===1?'那晚，刚放下手机的时候，楼上响过一声口哨。\n窗扣一松，一把钥匙落到了楼下。':'那晚，最后一页还停在眼前。\n屏幕上，一把小锁挡住了正文。',20,MILK,PRINT,0,36)
    b.rule(53,212,316)
    b.text(54,223,486,66,prior?'接读将更新这一篇已有的阅读位置，保留结尾收藏。\n取消后仍可从书封继续原来的进度。':'从群里最后一段话接着读，沿用刚才的回应。\n也可以回到书封，从头读这一篇。',14.8,OLD,PRINT,0,25)
    b.button('through',prior?'确认换篇接读':'接着读下去',53,303,204,45,true,true)
    b.button('close','取消',270,303,126,45)
  }
  else if (p==='reset' || p==='redo') {
    paperPanel(b,p==='reset' ? '从头读这一篇？' : '从这里再读一次？')
    b.text(222,113,372,103,'这会替换本篇当前的阅读位置。你读过的分岔、收集到的结尾和另一篇的进度都会保留。',16,MILK,PRINT,0,27)
    b.button('close','取消',221,249,179,45)
    b.button('yes','确认重读',413,249,185,45,true)
  } else if (p==='help') {
    paperPanel(b,'一点提示',chapter(g.run.stage,g.run.volume))
    b.text(221,137,370,91,hint(g.run),17,MILK,PRINT,0,28)
    if (solution(g.run)) {
      b.button('close','回到故事',221,253,203,47,true)
      b.button('solution','查看解法',438,253,160,47)
    } else b.button('close','回到故事',221,253,377,47,true)
  } else if (p==='solution') {
    paperPanel(b,'解法',chapter(g.run.stage,g.run.volume))
    b.text(221,136,370,107,solution(g.run),16.4,MILK,PRINT,0,26)
    b.button('close','返回提示',221,259,377,44,true)
  } else if (p==='credits') {
    paperPanel(b,'关于《桥头楼上》')
    b.text(221,105,377,131,'两篇故事依据所供《桥头楼上》书页和读者群改编设计制作，融入《日落之前》的线索玩法。诗句出自卞之琳《断章》。\n\n群聊与定位均为虚构演出。作品离线运行，进度保存在本机。',14.5,MILK,PRINT,0,21)
    b.text(221,245,377,62,'美术与声音使用原工程素材及 AI 辅助创作。\n仅供课程学习与内部体验。',13.5,TEAL)
  }
  if (g.bad) {
    b.box(446,354,363,24,'#F58A362A',3)
    b.center(446,354,363,24,'未能保存，退出后进度可能丢失。可到设置重试。',12,MILK,CELL)
  }
  if (g.notice!=='') {
    b.box(159,10,502,38,'#FC77392B',5,'#E7BA84')
    b.center(160,10,500,38,g.notice,14.4,MILK,CELL)
  }
}
export function complete(b: Frame,g: Session): void {
  const n=ending(g.run)
  b.base=n===0?'place2':'lookup'
  b.shade(0,0,W,H,'#F0091B26','#28162934',90)
  b.badge(61,60,VOLS[g.run.volume])
  b.text(97,56,335,34,g.memory?'回放完毕':'篇终',15,OLD)
  b.text(54,97,476,90,ENDINGS[n],52,MILK,BRUSH)
  b.pic('@ribbon',54,172,324,32)
  if (!g.memory) {
    b.button('cross',g.book.keepsakes[1-n]?'重温另一篇':'另一种收尾',60,226,178,45,true,true)
    b.button('home','回到书封',252,226,145,45)
    link(b,'forks','layers','回到分岔',60,289,122)
    link(b,'restart','turn','从头重读',198,289,124)
    link(b,'collection','album','结尾收藏   '+g.book.unlocked()+' / 2',338,289,177)
  } else b.button('home','返回结尾收藏',60,238,210,44,true)
}
