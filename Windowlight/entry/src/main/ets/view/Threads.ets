import { S } from '../game/Story'
import { Session } from '../game/Session'
import { Line, PEOPLE, MOOD, REPLIES, messages } from '../game/Script'
import { Frame, W, H, INK, NIGHT, MILK, SOFT, GOLD, OLD, PRINT, BRUSH, CELL, CLEAR, FADE, TEAL, PALE, RED, RUST, avatar, wrap, widthOf } from './Layout'

function portrait(b: Frame,i: number,p: S,x: number,y: number,d: number): void {
  if (i===0 && p<S.Dot) {
    b.box(x,y,d,d,'#2E515C',d/2,'#86A2C2C5')
    b.center(x,y,d,d,'龙',d*.57,TEAL,BRUSH)
  } else avatar(b,i,x,y,d)
}
class Block {
  row: Line
  lines: string[]
  width: number = 0
  height: number = 0
  constructor(row: Line,size: number,max: number,line: number) {
    this.row=row
    this.lines=wrap(row.text,Math.floor((max-34)/size))
    let w=0
    for (let t=0;t<this.lines.length;t++) w=Math.max(w,widthOf(this.lines[t],size))
    this.width=Math.min(max,Math.max(40,Math.ceil(w)+28))
    this.height=this.lines.length*line+12
  }
}
function height(blocks: Block[]): number {
  let total=0
  for (let i=0;i<blocks.length;i++) total+=blocks[i].height+22
  return total-5
}
function blocks(rows: Line[],size: number,max: number,line: number): Block[] {
  const set: Block[]=[]
  for (let i=0;i<rows.length;i++) set.push(new Block(rows[i],size,max,line))
  return set
}
export function bubbles(b: Frame,g: Session,p: S,x: number,y: number,w: number,h: number,log: boolean = false): void {
  const rows=messages(g.run,p)
  const visible=log ? rows.length : g.beat
  // Five replies need room above the separator. Put senders beside the bubbles on this page.
  if (p===S.Dates) {
    const compact=blocks(rows,14.6,w-120,20)
    let heightNeeded=0
    for (let i=0;i<compact.length;i++) heightNeeded+=compact[i].height+5
    let dy=y+Math.max(1,Math.floor((h-heightNeeded+5)/2))
    for (let i=0;i<visible;i++) {
      const item=compact[i]
      const who=item.row.who
      const rise=i===visible-1 && !log ? 'message' : ''
      portrait(b,who,p,x,dy+(item.height-28)/2,28)
      b.text(x+34,dy,81,item.height,PEOPLE[who],12.2,MOOD[who],CELL)
      b.box(x+117,dy,item.width,item.height,'#F4E2E8E3',6).motion=rise
      b.text(x+128,dy,item.width-20,item.height,item.lines.join('\n'),14.6,INK,CELL,0,20).motion=rise
      dy+=item.height+5
    }
    return
  }
  let size=rows.length===1 ? 17 : 15.5
  if (p===S.Silence || p===S.Ask || p===S.Dot) size=16
  let line=Math.ceil(size*1.37)
  const max=w-51
  let set=blocks(rows,size,max,line)
  while (height(set)>h && size>13) {
    size-=.5
    line=Math.ceil(size*1.33)
    set=blocks(rows,size,max,line)
  }
  let py=y+Math.max(1,Math.floor((h-height(set))/2))
  for (let j=0;j<set.length && j<visible;j++) {
    const a=set[j]
    const i=a.row.who
    const self=i===7
    const left=self ? x+w-42-a.width : x+42
    const last=j===visible-1 && !log && p!==S.Silence
    const dot=i===0 && p===S.Dot
    portrait(b,i,p,self ? x+w-35 : x,py+3,34)
    b.text(left,py-1,a.width,17,PEOPLE[i],12,MOOD[i],CELL,self?2:0)
    b.box(left,py+17,a.width,a.height,self ? '#F5E9D5B0' : dot ? '#FFE7C997' : '#F4E2E8E3',6).motion=last ? 'message' : ''
    const label=b.text(left+11,py+17,a.width-20,a.height,a.lines.join('\n'),size,INK,CELL,0,line)
    if (last) label.motion='message'
    py+=a.height+22
  }
}
function backdrop(p: S): string {
  if (p===S.Joined || p===S.Authors || p===S.Adjacent) return 'place5'
  if (p===S.Missing) return 'place6'
  if (p===S.Located) return 'street'
  if (p===S.Remainder || p===S.Dates) return 'place2'
  if (p===S.VoiceA) return 'rental'
  if (p===S.VoiceB) return 'place5'
  if (p===S.VoiceC) return 'care'
  if (p===S.Ask || p===S.Silence || p===S.Dot || p===S.Answer) return 'ghost'
  return 'place3b'
}
function topic(p: S): string {
  if (p<S.Missing) return '一张旧报纸'
  if (p===S.Missing) return '没有接通'
  if (p===S.Located) return '找到了'
  if (p===S.Remainder) return '两个唐果'
  if (p===S.Dates) return '两句话'
  if (p<=S.Readers) return '一条点名消息'
  if (p===S.Diagnosis) return '她撤回了推荐'
  if (p===S.Ask || p===S.Silence) return '没有人打字'
  if (p===S.Dot) return '聊天窗口'
  if (p===S.Answer) return '我的第一句话'
  if (p===S.VoiceA) return '备用钥匙'
  if (p===S.VoiceB) return '第四次开门'
  if (p===S.VoiceC) return '就在我旁边'
  return '读者群'
}
export function chat(b: Frame,g: Session): void {
  const p=g.run.stage
  b.base=backdrop(p)
  b.shade(0,0,W,H,'#1B0A1924','#F7071723',90)
  b.shade(0,150,274,230,FADE,'#EF081824')
  if (p===S.Joined || p===S.VoiceA) b.pic('alt2',-14,46,285,285)
  if (p===S.Authors || p===S.VoiceB) b.pic('alt3',-11,47,284,284)
  if (p===S.Dot && g.beat>1) b.pic('alt1',-12,43,288,288).motion='appear'
  b.shade(0,188,253,141,FADE,'#FF0F202D')
  b.box(0,329,253,51,'#0F202D')
  b.shade(227,30,43,350,FADE,'#D50F202D',90)
  b.text(32,256,218,49,topic(p),25,MILK,BRUSH)
  b.rule(34,309,164)
  b.icon('chat',33,327,17)
  b.text(56,319,166,34,'《当鬼》读者群',14,OLD)
  b.box(253,53,535,307,'#EA0E2431',9,'#6AA6BAC2',.7)
  const live=p===S.Answer && g.run.reply===1
  bubbles(b,g,p,272,61,496,live ? 166 : 236)
  if (live) b.center(280,211,478,42,'消息送达。她暂时没有再回复。',14,SOFT)
  if (p===S.Silence) b.veil('#4D09141E')
  b.rule(271,305,497,'#3D93AAB4')
  if (g.waiting()) {
    b.text(275,311,255,40,'正在接收消息……',13,SOFT)
    b.button('reveal','显示本页',638,311,133,42)
  } else if (p===S.Missing) {
    b.icon('pin',282,322,18)
    b.text(311,310,270,43,'群文件　·　陈曦的行程消息',14.7,GOLD)
    b.icon('next',742,324,16)
    b.hit('a','查看陈曦的行程',269,307,504,50)
  } else if (p===S.Silence) {
    b.text(276,312,286,39,'雨落在水面上。',14,SOFT)
    b.button('t',g.book.calm?'切到现场':'稍候',652,312,118,40)
  } else {
    let label='读下一条'
    if (p===S.Authors) label='核对日记'
    if (p===S.Remainder) label='重读桥上那页'
    if (p===S.Dates) label='理清回话'
    if (p===S.Located) label='看日记页边'
    if (p===S.Ask) label='等她回答'
    if (p===S.Dot) label='水塘边'
    if (p===S.Answer) label='听现场消息'
    if (p===S.VoiceC) label='看向窗外'
    b.text(276,314,210,36,p===S.At?'有人 @ 了小龙女':p===S.Answer?'已发送':p===S.Dot?'刚刚':'',13,TEAL)
    b.button('n',label,620,312,150,41,true,true)
  }
}
export function question(b: Frame,g: Session): void {
  const p=g.run.stage
  b.base='place2'
  b.veil('#BE0C1A24')
  if (p===S.Question) {
    b.text(52,88,250,55,'哪一句，',34,MILK,BRUSH)
    b.text(52,139,252,55,'在问她的事？',31,MILK,BRUSH)
    b.text(54,232,226,63,'轻点一条群消息，\n再回到正文。',16,OLD)
    const rows=messages(g.run,p)
    for (let i=0;i<3;i++) {
      const y=66+i*94
      const a=rows[i]
      b.box(293,y,482,82,'#ED162D3A',7,'#79CDBF9E')
      portrait(b,a.who,p,310,y+20,42)
      b.text(368,y+8,315,23,PEOPLE[a.who],13,MOOD[a.who],CELL)
      b.text(368,y+31,364,40,a.text,16,MILK,CELL)
      b.icon('next',739,y+31,17)
      b.hit(['a','b','c'][i],a.text,293,y,482,82)
    }
  } else {
    const paired=p===S.Resonance
    b.text(44,65,305,41,'小龙女',23,TEAL,BRUSH)
    b.box(42,121,279,125,'#ED193645',8,'#938ECBC8')
    b.text(65,132,236,95,'你们看到这里，\n觉得她该怎么办？',19,MILK,PRINT,0,32)
    b.text(46,258,291,65,paired ? '那一行字，停在她的消息旁边。' : '在日记里找到她看的那一段。\n拖动红线，或轻点正文。',15,OLD)
    if (!paired) b.thread(319,180,40,102,295,154)
    const words=['朋友把接力棒递进我手心。\n那天，我们跑了第一。','我在水下等了十八年，\n等一个能替我的人。','我在楼上，看他们一页一页地读我。\n没有人抬头。']
    for (let i=0;i<3;i++) {
      if (paired && i!==2) continue
      const y=paired ? 125 : 64+94*i
      b.box(361,y,416,82,PALE,5,'#FBD798')
      b.badge(378,y+28,['甲','乙','丙'][i],paired)
      b.text(420,y+5,349,72,words[i],16,INK,PRINT,0,25)
      if (!paired) b.hit(['a','b','c'][i],words[i],361,y,416,82)
    }
    if (paired) {
      b.rule(320,169,41,GOLD)
      b.pic('@ribbon',377,218,340,33)
      b.next('听新消息','t')
    }
  }
}
export function choose(b: Frame,g: Session): void {
  const r=g.run
  b.base='ghost'
  b.shade(0,0,W,H,'#F20A1C28','#7D091725',90)
  b.text(49,75,318,43,'小龙女',18,OLD)
  {
    b.box(50,129,62,48,PALE,7)
    b.center(50,126,62,48,'。',21,INK)
  }
  b.text(45,193,359,56,'你想先说什么？',32,MILK,BRUSH)
  b.text(50,267,293,56,'她还在看。',16,SOFT)
  const title=['先确认情况','先回应她']
  const body=REPLIES
  for (let i=0;i<2;i++) {
    const y=74+i*139
    b.box(363,y,410,119,'#F217303C',8,'#C8D0B58C',1)
    b.text(388,y+12,319,39,title[i],21,GOLD,PRINT)
    b.text(388,y+53,342,54,body[i],16,MILK,PRINT,0,24)
    b.icon('next',737,y+49,18)
    b.hit(i===0?'a':'b',title[i]+'。'+body[i],363,y,410,119)
  }
}
