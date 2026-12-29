import { S } from '../game/Story'
import { Session } from '../game/Session'
import { WARNING, HALF, QUOTES, CALLERS, ECHOES, BEFORE, ANSWERS, DETAIL, DETAILS,
  SPOTS, SPOT_X, SPOT_Y, LANES, pinCode, quoteAt } from '../game/Evidence'
import { Frame, H, W, INK, PRINT, BRUSH, CELL, SOFT, OLD, GOLD, MILK, CLEAR, FADE, RED, RUST, TEAL, PALE } from './Layout'

function byline(b: Frame,g: Session): void {
  const open=g.run.bits===1
  b.base='place5'
  b.veil('#C50A1A24')
  b.text(46,82,256,38,'旺柴娘',18,TEAL)
  b.rule(47,129,191)
  b.text(45,141,276,99,'“等一下。那期校报，\n我还留了半张。”',19,MILK,PRINT,0,34)
  b.text(47,255,252,71,open?'照片下面，印着家长的名字。':'右下角折了起来。\n轻点把它翻开。',15,OLD,PRINT,0,26)
  b.box(334,70,441,230,'#E8DDC6',3)
  b.box(341,77,427,216,CLEAR,2,'#78766349')
  b.text(360,83,204,30,'校 园 速 写',15,RUST,BRUSH)
  b.text(537,83,211,30,'校运会特刊   /   人物',12.5,'#735C43',PRINT,2)
  b.rule(358,117,390,'#A58E6547')
  b.text(358,126,375,34,'接力赛的最后一棒',21,INK,BRUSH)
  b.text(358,164,382,51,'“我在终点等我女儿陈曦。那么多蓝白校服，我一眼就认出了她。”',15.5,INK,PRINT,0,24)
  b.rule(358,224,389,'#747E6843')
  if (open) {
    b.text(360,231,381,28,'受访家长　陈文逸',16,RUST,PRINT).motion='appear'
    b.text(360,257,380,27,'本版照片由陈文逸工作室提供',13,'#674E37',PRINT).motion='appear'
    b.next('记下落款','n',142)
  } else {
    b.box(335,226,438,73,'#CFB991',3)
    b.shade(335,226,438,66,'#6C746249','#00B4A88F')
    b.pic('@corner',676,226,98,73)
    b.text(361,234,230,49,'翻开折角',16,'#463122')
    b.pulse(722,259)
    b.hit('a','翻开校报的折角',329,214,450,99)
  }
}
function margin(b: Frame): void {
  b.base='diary'
  b.shade(0,20,W,104,'#7F0A1722',FADE)
  b.text(139,72,246,43,'“唐果”的日记',19,'#654131',BRUSH)
  b.rule(139,125,228,'#70664A31')
  b.text(138,139,245,133,'那扇窗，今天还是推不开。\n\n不听话，电话就要被收走。\n只有他能打进来。',16.3,'#392E24',PRINT,0,28)
  b.text(445,83,234,43,'我把纸条折了四折，',18,'#493426',BRUSH)
  b.text(445,124,245,40,'还是没敢递出去。',18,'#493426',BRUSH)
  b.text(443,198,245,58,WARNING,29,RUST,BRUSH).motion='appear'
  b.pic('@scratch',442,255,154,11,0,.62)
  b.next('合起日记','n',145)
}
function street(b: Frame,g: Session): void {
  const bits=g.run.bits
  b.base='place6'
  b.veil('#D50A1A27')
  b.box(28,65,494,284,'#E5D9B9',5)
  b.pic('street',34,71,482,271,3)
  const x=[255,337,329]
  const y=[196,277,115]
  const areaX=[221,306,296]
  const areaY=[132,227,74]
  const width=[72,68,66]
  const height=[184,99,81]
  const last=g.beat>0?g.beat-1:'abc'.indexOf(g.run.trace.slice(-1))
  let count=0
  b.drag='glass'
  for (let i=0;i<3;i++) {
    const found=(bits & (1<<i))!==0
    if (found) {
      count++
      const review='look'+i
      b.hit(review,'再看'+DETAIL[i],areaX[i],areaY[i],width[i],height[i],12)
      b.box(x[i]-24,y[i]-24,48,48,'#259D432F',24,'#FFECC5',1.8)
      b.box(x[i]-21,y[i]-21,42,42,CLEAR,21,'#E1953D2F',1.4)
      b.badge(x[i]+13,y[i]-29,(i+1).toString())
    } else b.hit('abc'.charAt(i),DETAIL[i],areaX[i],areaY[i],width[i],height[i],12)
    const ty=111+i*37
    if (found) {
      if (last===i) b.box(540,ty-5,241,34,'#2BFFD990',4)
      b.hit('look'+i,'重读'+DETAIL[i],538,ty-6,246,36,3)
    }
    b.badge(547,ty,(i+1).toString(),found)
    b.text(585,ty-5,192,34,found?DETAIL[i]:['她背着什么？','谁在拖行李？','她们往哪儿走？'][i],15.5,found?GOLD:SOFT)
  }
  b.text(545,55,168,41,'路口的照片',23,MILK,BRUSH)
  b.text(699,57,82,36,count+' / 3',14,TEAL,CELL,2)
  b.rule(546,97,234)
  b.rule(546,221,234)
  const info=bits===0?'拖动放大镜，松手标记。也可以直接点照片中的细节。':DETAILS[last]
  b.text(547,230,236,75,info,14.3,OLD,PRINT,0,23)
  if (bits===7) {
    b.text(546,306,96,55,'点标记重读',13.2,TEAL)
    b.next('摊开街图','n',148)
  }
  else {
    b.icon('eye',548,324,20)
    b.text(578,313,206,41,'轻点或拖动照片',14,TEAL)
  }
}
function streetMap(b: Frame,g: Session): void {
  const route='0'+g.run.draft
  b.base='street'
  b.veil('#E80B1C27')
  b.box(30,62,458,290,'#EFDFC0',6,'#FFEDD0')
  b.box(37,69,444,276,CLEAR,4,'#696A5A45')
  b.pic('@mapgrain',38,70,442,273,3,.72)
  b.text(51,80,140,26,'古 城  /  街 图',13,'#705A47')
  b.pic('@north',431,75,25,53)
  const keys='0abcdef'
  for (let k=0;k<LANES.length;k++) {
    const path=LANES[k]
    const i=keys.indexOf(path[0])
    const j=keys.indexOf(path[1])
    const active=route.includes(path) || route.includes(path[1]+path[0])
    const x=Math.min(SPOT_X[i],SPOT_X[j])
    const y=Math.min(SPOT_Y[i],SPOT_Y[j])
    const w=Math.abs(SPOT_X[i]-SPOT_X[j])
    const h=Math.abs(SPOT_Y[i]-SPOT_Y[j])
    b.box(x-4,y-4,w+8,h+8,'#96AAA08B',4)
    b.box(x-2,y-2,w+4,h+4,active?RUST:'#FFF4D8',2)
  }
  for (let i=0;i<SPOTS.length;i++) {
    const name=pinCode(i)
    const direct=route.endsWith(name)
    const used=route.includes(name)
    const x=SPOT_X[i]
    const y=SPOT_Y[i]
    b.box(x-48,y-22,96,44,direct?'#994231':used?'#345966':'#FCF5E4',6,used?'#FAE7C1':'#A686704D',1.1)
    b.center(x-48,y-21,96,42,SPOTS[i],15.5,used?MILK:INK)
    if (i===3) b.pic('@crown',x-14,y-45,28,19)
    if (i===2) b.icon('iclock',x-40,y-8,16)
    b.hit(name,SPOTS[i],x-51,y-25,102,50,7)
  }
  b.text(514,61,280,38,'她们停在哪儿？',22,MILK,BRUSH)
  b.rule(515,110,253)
  b.text(515,122,263,97,'“顺着钟楼走，在第一个路口往左拐。门上有一顶王冠。我们又在那儿过生日。”',16.5,OLD,PRINT,0,28)
  b.text(516,225,259,67,route.length===1?'从下车处出发。轻点相邻的地点，一站一站连起来。':'点走过的地点可退回。\n走到过生日的地方，再核对。',14.2,TEAL,PRINT,0,25)
  if (route.length>1) b.button('z','退一步',514,319,97,41)
  b.next('核对行程','n',155)
}
function replies(b: Frame,g: Session): void {
  b.base='place1b'
  b.veil('#DD081B29')
  b.text(40,49,300,37,'警长接连发了两句话',18.5,OLD,BRUSH)
  b.text(444,50,348,36,'哪句话接着哪一句？',17,MILK)
  const d=g.run.draft
  b.drag='bind'
  for (let row=0;row<3;row++) {
    const choice=quoteAt(d,row)
    const y=124+row*78
    if (choice>=0) {
      const colour=choice===0?RED:TEAL
      b.line(331,132+choice*110,437,y,2,colour)
      b.box(325,126+choice*110,12,12,colour,6,MILK)
    }
  }
  for (let i=0;i<2;i++) {
    const y=87+i*110
    b.box(38,y,290,90,PALE,5,'#FDECC7')
    b.badge(51,y+32,i===0?'甲':'乙',i===0)
    b.text(86,y+6,228,78,QUOTES[i],15.5,INK,PRINT,0,24)
  }
  for (let i=0;i<3;i++) {
    const y=89+i*78
    const choice=quoteAt(d,i)
    b.box(440,y,344,70,'#EF152F3C',5,'#779CC2C5')
    const tone=choice<0?OLD:choice===0?RED:TEAL
    b.box(429,y+27,16,16,choice<0?'#923C30':tone,8,'#FFF1D8',1.5)
    b.box(435,y+33,4,4,MILK,2)
    b.text(459,y+6,202,24,CALLERS[i],12.2,TEAL,CELL)
    if (i===1) b.text(524,y+6,131,24,'引文  ·  …最后一年…',11.5,SOFT,CELL)
    b.text(459,y+29,211,32,ECHOES[i],14.3,MILK)
    for (let k=0;k<2;k++) {
      const x=671+k*54
      const active=choice===k
      const word=k===0?'甲':'乙'
      b.box(x,y+12,46,46,active?(k===0?'#ECA88E':'#BBDEDA'):'#223F4D',5,active?MILK:'#87D7C8A0')
      b.center(x,y+12,46,46,word,17,active?INK:OLD,PRINT)
      b.hit('abcdef'.charAt(i*2+k),CALLERS[i]+'回复'+word+(active?'，已选':''),x-2,y+9,50,52,5)
    }
  }
  b.text(40,317,430,44,'向左拖线，或给每条回复选甲、乙。可以改选。',14,OLD)
  if (d) b.button('z','清空',511,319,94,41)
  b.next('核对回话','n',157)
}
function archive(b: Frame,g: Session): void {
  b.base='place1'
  b.veil('#E0081B27')
  const m=g.run.draft
  b.text(39,51,562,39,'小龙女的哪两次插话，把话题带开了？',20,MILK,BRUSH)
  b.text(647,53,132,35,'已圈出   '+m.length+' / 2',14,TEAL,CELL,2)
  for (let i=0;i<4;i++) {
    const x=39+i%2*378
    const y=98+Math.floor(i/2)*105
    const key='abcd'.charAt(i)
    const on=m.includes(key)
    b.box(x,y,363,95,on?'#F5E7D3':'#F019303E',6,on?GOLD:'#68B3CDD4')
    b.text(x+16,y+7,297,29,BEFORE[i],13.6,on?'#604636':SOFT,CELL)
    b.text(x+16,y+35,296,53,'“'+ANSWERS[i]+'”',15.5,on?INK:MILK,PRINT,0,23)
    b.box(x+314,y+31,29,29,CLEAR,15,on?RUST:'#96D4C29B',1.3)
    if (on) {
      b.icon('iok',x+319,y+36,19)
      b.pic('@circle',x+305,y+23,47,44).motion='appear'
    }
    b.hit(key,ANSWERS[i]+(on?'，已圈出':''),x,y,363,95,7)
  }
  b.text(40,318,418,42,'轻点圈出，再点取消。两条都选好后，放在一起读。',14,OLD)
  if (m) b.button('z','清空',511,319,94,41)
  b.next('并排读','n',157)
}
function recipient(b: Frame): void {
  b.base='place3'
  b.veil('#CE0C1D2B')
  b.text(42,56,366,39,'她想把留言递给谁？',23,MILK,BRUSH)
  b.box(42,109,323,177,PALE,6)
  b.text(62,122,264,29,'“唐果”的日记   /   没写日期',14,RUST,PRINT)
  b.rule(62,158,274,'#75867758')
  b.text(61,166,277,107,'“他在终点喊她的名字。\n后来我也喊过他。电话换了，\n只剩工作室的留言框还在。”',16.4,INK,PRINT,0,29)
  b.thread(362,208,40,107,333,184)
  b.text(42,306,341,53,'拖动红线，或轻点校报上的名字。',15,OLD)
  b.text(411,56,365,40,'旧校报里的三个人',16,TEAL)
  const a=['陈曦','旺柴娘','陈文逸']
  const sub=['穿蓝白校服，跑接力赛的最后一棒。','当年跑学校新闻，采访了选手和家长。','受访家长，在终点等女儿跑过来。']
  for (let i=0;i<3;i++) {
    const y=103+86*i
    b.box(410,y,372,74,'#F114303E',6,'#92D6BE92')
    b.text(429,y+6,271,29,a[i],17,MILK)
    b.text(429,y+35,314,30,sub[i],14,SOFT,CELL)
    b.icon('next',748,y+27,16)
    b.hit('abc'.charAt(i),a[i],410,y,372,74)
  }
}
function unsent(b: Frame,g: Session): void {
  b.base='arrival'
  b.shade(0,0,W,H,'#FA081A27','#84081A27',90)
  b.text(44,80,340,39,'读者群里，',26,OLD,BRUSH)
  b.text(43,125,343,77,'那个句号下面，\n还没有人说话。',25,MILK,BRUSH,0,37)
  b.rule(45,234,196)
  b.text(45,248,284,79,'黄纸上的“听话”，\n日记里的“不要告诉他”。',15,OLD,PRINT,0,28)
  b.box(358,77,413,212,'#F5132C39',8,'#76CBB790')
  b.icon('chat',381,95,18)
  b.text(411,84,315,38,'《当鬼》读者群',15,TEAL)
  b.text(382,127,290,27,'小龙女',13,SOFT)
  b.box(382,156,51,40,PALE,6)
  b.center(382,154,51,40,'。',16,INK)
  b.rule(380,209,367,'#608A9A9D')
  b.box(380,222,367,49,'#0C202C',5,'#6EBDDBD7')
  const s=g.beat || g.book.calm ? HALF : '原来日记里'
  b.text(393,222,281,48,s,16,MILK,CELL).motion=g.beat?'message':''
  b.box(394+s.length*16,235,1.4,22,GOLD).motion='pulse'
  b.text(657,222,76,49,'未发送',12.6,SOFT,CELL,2)
  if (g.beat || g.book.calm) b.next('删掉这半句','n',159)
}
export function investigate(b: Frame,g: Session): void {
  const p=g.run.stage
  if (p===S.Byline) byline(b,g)
  else if (p===S.Margin) margin(b)
  else if (p===S.Street) street(b,g)
  else if (p===S.Route) streetMap(b,g)
  else if (p===S.Why) replies(b,g)
  else if (p===S.Archive) archive(b,g)
  else if (p===S.Recipient) recipient(b)
  else if (p===S.Unsent) unsent(b,g)
}
