import { S } from '../game/Story'
import { Session } from '../game/Session'
import { Frame, H, W, INK, BRUSH, CELL, SOFT, RED, TEAL, GOLD, MILK, OLD, PRINT, PALE, RUST, CLEAR, FADE } from './Layout'

function compare(b: Frame,g: Session): void {
  const bits=g.run.bits
  b.base='place5'
  b.veil('#B40C202C')
  b.box(37,66,351,232,'#F2F1DFC0',5)
  b.box(44,73,337,218,CLEAR,3,'#758A6838')
  b.center(56,84,311,36,'“唐果”的日记',23,RUST,BRUSH)
  b.rule(65,129,295,'#6889684A')
  b.text(69,144,293,54,'“我跑最后一棒。班上的人\n都在给我喊加油。”',16,INK,PRINT,0,26)
  b.text(69,214,291,55,'“把名册往下翻。\n林水仙也在上面。”',16,INK,PRINT,0,26)
  if (bits>0) b.icon('iok',327,174,21)
  if (bits===3) b.icon('iok',327,235,21)
  b.box(405,65,374,234,'#EA101F2C',6,'#9DCFB382')
  b.text(425,74,322,37,'旺柴娘发来的旧校报',17,GOLD)
  const title=['陈曦','林水仙']
  const desc=['校运会  ·  接力赛末棒，艺考生','校友名册  ·  同一所学校']
  for (let i=0;i<2;i++) {
    const y=119+85*i
    const done=(bits & (i+1))>0
    b.box(422,y,340,76,done?'#244B51':'#213645',5,done?TEAL:'#89DDC193')
    b.text(440,y+5,267,32,title[i],17,MILK)
    b.text(440,y+36,279,30,desc[i],13.8,SOFT,CELL)
    b.icon(done?'ok':'next',724,y+27,19)
    if (!done) b.hit(i===0?'a':'b',title[i],422,y,340,76)
  }
  if (bits!==3) b.thread(384,bits===0?169:243,42,85,356,214)
  const q=bits===0?'谁跑了最后一棒？拖动红线，或轻点名字。':bits===1?'还有一个名字，两边都出现了。':'陈曦在跑道上。林水仙只在名册上。'
  b.text(40,316,602,42,q,16,MILK)
  if (bits===3) b.next('回到群聊')
}
function ticket(b: Frame): void {
  b.base='place6'
  b.veil('#B1081928')
  b.pic('street',41,77,277,145,7)
  b.box(41,192,277,147,'#F7E3C8',5)
  b.text(57,202,246,31,'陈曦   /   行程消息',15,RUST)
  b.rule(57,235,243,'#64916D4B')
  b.text(57,245,108,41,'学校',23,INK,BRUSH)
  b.icon('iarrow',155,257,23)
  b.text(203,245,96,41,'古城',23,INK,BRUSH,2)
  b.text(58,297,246,28,'拖动红线，或轻点对应的日记。',14,INK)
  b.thread(315,268,42,77,292,262)
  b.text(353,56,444,45,'她下车的地方，在哪一页？',22,MILK)
  const text=['体育课后，我们在学校门口等车。','古城。顺着钟楼走，在第一个路口往左拐。我们又在那儿过生日。','老家的池塘没有干。风一停，水面就又合上了。']
  for (let i=0;i<3;i++) {
    const y=112+i*80
    b.box(353,y,424,69,'#EE102634',6,'#B5CBB289')
    b.badge(369,y+22,['甲','乙','丙'][i],false)
    b.text(404,y+4,333,61,text[i],15.5,MILK,PRINT,0,24)
    b.icon('next',744,y+26,16)
    b.hit(['a','b','c'][i],text[i],353,y,424,69)
  }
}
function oldMessages(b: Frame,g: Session): void {
  b.base='place1'
  b.veil('#D20A1A26')
  b.text(42,52,523,33,'小龙女的发言记录',22,MILK,BRUSH)
  b.text(420,56,352,30,'你圈出的两次插话',14,OLD,PRINT,2)
  const lead=['行楷  ·  有几处“得”突然用对了。','旺柴娘  ·  林水仙没有台词。']
  const echo=['“会不会是输入法？”\n“嗯，也可能是换了设备。”','“校长、守门的大爷、发令的老师也都没说过话呀。”']
  const detail=['比用键盘工作的编辑还快。别人没接话，她就没再提。','第一次，她把“林水仙”的字序都打错了。列配角倒是又全又快。']
  for (let i=0;i<2;i++) {
    const x=43+i*374
    b.box(x,98,357,200,'#F2172D3A',6,TEAL,.9)
    b.text(x+17,110,328,47,lead[i],15,OLD)
    b.rule(x+17,159,319,'#5F95ABAB')
    b.text(x+17,165,323,63,echo[i],16,MILK,PRINT,0,25)
    b.text(x+17,233,321,56,detail[i],14,TEAL,CELL,0,22)
  }
  {
    b.text(45,315,540,45,'别人问休学，只有她在问日期。',16,GOLD)
    b.next('看线下消息','n',150)
  }
}
export function clues(b: Frame,g: Session): void {
  const p=g.run.stage
  if (p===S.Parallel) compare(b,g)
  if (p===S.Ticket) ticket(b)
  if (p===S.Contrast) oldMessages(b,g)
}
export function field(b: Frame,g: Session): void {
  const p=g.run.stage
  const safety=g.run.reply===1
  let art='place3'
  let subject=''
  let story=''
  let cta='继续'
  let shade=90
  if (p===S.Traces) {
    subject='线下　/　缪妙 · 黑猫警长'
    story='刚才用我账号说话的是妹妹小蛙。\n“查一下小龙女的账号。快！”\n\n新号。定位在林水仙老家。\n半小时前，还给一家工作室留过言。'
    cta='核对收件人'
  } else if (p===S.Ponds) {
    art='place3c'
    subject='陈文逸工作室　/　未读留言'
    story='“我等你到日落，不来，你就再也见不到她了，你知道我在哪儿。”\n\n行李箱的轮子陷进了淤泥。\n她刚要放下手机，屏幕突然亮了。'
    cta='有人 @ 她'
    shade=270
  } else if (p===S.Sprint) {
    art='road'
    subject='线下　/　崎岖的土路'
    story='“催一下那边的派出所，车开不过去就跑过去，能多快赶多快！”\n\n“陈文逸联系上了吗？”\n“陈、陈文逸不接电话……”'
    cta='听下去'
  } else if (p===S.Wait) {
    art='road'
    subject='土路上'
    story='“缪队，你刚才说你确诊……”\n\n“嘘！”'
    cta='看群聊'
  } else if (p===S.Danger) {
    art='arrival'
    subject='池塘边　/　天快黑了'
    story='脚步声停在土路上。陈文逸朝水边喊。\n\n“陈曦！”\n\n他转向林水仙。\n“跟我回去。家里的事，轮不到别人管。”'
    cta='等她开口'
  } else if (p===S.Facing) {
    art='arrival'
    subject='池塘边　/　风停了一会儿'
    story='林水仙没有应声，只是看着他。\n\n他又问了一句。\n“你把她藏哪儿了？”\n\n她手里的屏幕还亮着。'
    cta='回到读者群'
  } else if (p===S.Dispatch) {
    art=safety?'place3':'road'
    subject=safety?'线下　/　旧址':'线下　/　路口'
    story=safety?'群里没有等到新的回复。\n\n“工作室那条留言核过了。沿着她小时候住的地方往前，就是池塘。”\n\n手电筒的光拐过最后一道弯。':'“老家，池塘。路口有盏灯。”\n\n缪妙把她留下的消息念给赶去的同事。\n\n“看见了。那盏灯还在。”'
    cta='群里有人打字'
  }
  b.base=art
  b.shade(shade===90?0:194,0,626,H,shade===90?'#F3071521':FADE,shade===90?FADE:'#FA071521',90)
  if (art==='road') b.rain()
  const x=shade===90?41:399
  b.text(x,65,378,40,subject,18,GOLD)
  b.rule(x,114,178)
  if (p===S.Danger || p===S.Facing) {
    const early=p===S.Danger
    const lines=story.split('\n\n')
    b.text(x,129,385,42,lines[0],16.8,MILK)
    if (early || g.beat || g.book.calm) {
      b.text(x,179,381,early?46:64,lines[1],early ? 23 : 18,MILK,PRINT,0,29).motion=early?'':'appear'
    }
    if (g.beat || g.book.calm) {
      b.text(x,early?236:251,387,early?69:46,lines[2],early?17.5:16,early?MILK:OLD,PRINT,0,30).motion='appear'
    } else return
  } else b.text(x,121,366,185,story,16.8,MILK,PRINT,0,26)
  b.next(cta,p===S.Wait?'t':'n',156)
}
