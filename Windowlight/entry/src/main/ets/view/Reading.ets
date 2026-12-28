import { S, Run } from '../game/Story'
import { Session } from '../game/Session'
import { excerpt } from '../game/Script'
import { CLUE } from '../game/Evidence'
import { Frame, W, H, PRINT, BRUSH, CELL, INK, SOFT, GOLD, MILK, TEAL, PALE, RUST, OLD, FADE, RED, CLEAR } from './Layout'

function caption(b: Frame,line: string,sub: string): void {
  b.shade(0,226,W,154,FADE,'#FC07141F')
  b.text(40,284,726,41,line,19,MILK,PRINT)
  b.text(41,329,646,30,sub,14,GOLD)
}
function threshold(b: Frame,g: Session): void {
  b.base='door'
  b.shade(0,0,607,H,'#BA04111D',FADE,90)
  b.text(53,62,475,67,'我是一只水鬼。',37,MILK,BRUSH)
  b.text(56,136,423,70,'水从门缝漫进去。\n我跟着水，进了她的房间。',18,MILK,PRINT,0,32)
  b.pulse(506,238)
  b.box(434,272,144,32,'#CE0A1B27',16,'#75DAC29A')
  b.center(434,272,144,32,'轻点水纹，进门',13.8,OLD)
  b.hit('a','跟着水进门',316,142,384,196,40)
}
function room(b: Frame,g: Session): void {
  const p=g.run.stage
  b.base='room'
  if (p===S.Spell || p===S.Scar) {
    const found=p===S.Scar
    b.veil('#C1081623')
    b.pic('@fold',66,14,266,352).motion='appear'
    const spells=['我听话。','我爱妈妈。','我很好。','我相信一切都会变好。','我对生活充满感激。']
    for (let i=0;i<5;i++) b.center(79,42+i*42,240,37,spells[i],i<3?24:19,RUST,BRUSH)
    if (found && g.beat<2) {
      const l=b.center(81,255,237,42,CLUE,18.5,'#723622',BRUSH)
      l.motion=g.beat===0?'appear':'soak'
    }
    b.pic('@scratch',92,265,213,26,0,found && g.beat<2 ? .45 : .94)
    if (found) {
      b.text(373,62,400,49,'压在折痕下面的字',24,OLD,BRUSH)
      b.rule(374,127,342)
      if (g.beat===2) {
        b.text(374,147,386,88,'水洇了上来。\n只剩几道深深的划痕。',18,MILK,PRINT,0,34).motion='appear'
      } else {
        b.text(371,139,418,54,'“'+CLUE+'”',22,MILK,PRINT).motion=g.beat===1?'soak':'appear'
        b.text(374,200,386,34,'笔用得太重，纸背都快破了。',15,OLD)
      }
      b.icon('book',374,253,19)
      b.text(403,241,339,42,'这行字已经留在手记里。',14,TEAL)
      if (g.beat===2) {
        b.button('again','再看一眼',374,319,125,41)
        b.hit('again','再看划去的字',79,249,236,65)
      }
      b.next('放下黄纸','n',141)
    } else {
      b.text(373,62,392,41,'朱砂写的，一笔一画。',18,OLD)
      b.rule(374,121,334)
      if (g.beat>0) {
        b.text(371,131,402,92,'“妈妈……\n  我今天没有往水里去。”',22,MILK,PRINT,0,36).motion='appear'
        b.icon('sound',374,240,20)
        b.text(404,229,143,41,'重听低语',14,TEAL)
        b.hit('listen','重听低语',368,225,145,47)
        b.pulse(302,276)
        b.hit('a','辨认划痕',78,244,241,81,9)
        b.text(374,305,241,53,'纸的下缘，还划掉了一行。',15,OLD)
        b.next('看清划痕','a',138)
      } else b.text(374,165,298,42,'纸边传来一点声音。',15,SOFT)
    }
    return
  }
  if (p===S.Portrait) {
    caption(b,'被子叠得方方正正，椅子一丝不歪。','书桌正对着门。看看最靠近台灯的那样东西。')
    b.pulse(416,166)
  } else if (p===S.Paper) {
    caption(b,'是她自己的遗照。','相框旁压着一张黄纸。')
    b.pulse(541,218)
  } else {
    caption(b,'我来找一个落水的人。怎么活人的房间，比水底还静？','书桌右边，一截红书签露了出来。')
    b.pulse(678,210)
  }
  b.hit('a','查看遗照',359,105,115,137,8)
  b.hit('b','查看黄纸',477,163,128,107,8)
  b.hit('c','翻开旧日记',608,150,153,130,8)
}
function diary(b: Frame,g: Session): void {
  b.base='diary'
  b.text(141,65,244,30,'20Y3 年 3 月 17 日',16,'#665540')
  b.text(141,98,244,28,'星期五　晴',14,'#665540')
  b.rule(141,146,222,'#82947049')
  b.text(139,161,238,90,'生日快乐，唐果。\n死日快乐，我。',22,'#402F24',BRUSH,0,38)
  b.text(446,79,238,112,'从今天以后，\n我就是你，你就是我了。',21,'#3B2B22',BRUSH,0,40)
  b.text(446,216,231,68,'我是一只水鬼……',18,'#714C39',BRUSH)
  b.motion=g.beat && !g.book.calm ? 'pull' : ''
  if (!g.beat || g.book.calm) b.button('t','往下读',669,326,120,39,false,true)
}
function phone(b: Frame): void {
  b.base='place1'
  b.veil('#AD0A1922')
  b.box(77,44,666,321,'#CF050B11',25,'#A9C5C6C7',1.2)
  b.box(85,52,650,305,'#F3EEDF',19)
  b.box(90,193,5,22,'#0F1720',3)
  b.box(367,348,86,3,'#88716B5F',2)
  b.icon('ibook',114,67,19)
  b.text(143,61,203,32,'清水文学城',17,INK,PRINT)
  b.text(463,63,236,28,'《当鬼》   /   已完结',13,RUST,CELL,2)
  b.rule(114,99,587,'#50766346')
}
function website(b: Frame,g: Session): void {
  const p=g.run.stage
  phone(b)
  {
    b.icon('ilock',117,112,21)
    b.text(145,103,550,40,'《当鬼》已锁定，当前章节无法查看。',17,RUST)
    b.text(115,151,202,21,'最新书评',13.4,'#776144',CELL)
    b.text(116,175,466,32,'后面呢？',15,INK)
    b.rule(115,209,579,'#31745F43')
    b.text(116,211,459,33,'这段我好像在哪里见过。',15,INK)
    b.rule(115,244,579,'#31745F43')
    if (p===S.Comments && g.beat>0) {
      const motion=g.beat===1?'message':'erase'
      b.text(116,248,424,38,excerpt(g.run),17,RUST).motion=motion
      b.text(596,249,96,36,'刚刚',12,RUST,CELL,2).motion=motion
    }
    if (p===S.Deleted) {
      b.text(116,248,420,35,'该评论已被删除',14,'#736859',CELL).motion='appear'
      b.icon('ibook',116,305,17)
      b.text(140,293,326,41,'这句话已经留在手记里。',13.6,'#576257',CELL)
      b.button('n','放下手机',530,294,163,40,false,true)
    } else if (g.beat>0) b.button('t','继续',572,294,122,40)
  }
}
function reader(b: Frame,g: Session): void {
  b.base='place1'
  b.shade(0,0,520,H,'#EF0A1925',FADE,90)
  if (g.run.volume!==0) {
    b.text(38,93,447,62,'楼上传来一声口哨。',29,MILK,BRUSH)
    b.text(42,159,381,85,'窗扣又松了。\n一把钥匙落在楼下，轻轻一响。',17,MILK,PRINT,0,30)
  } else {
    b.text(38,101,420,53,'锁了。',34,MILK,BRUSH)
    b.text(42,162,383,67,'最后一页还停在眼前。\n桌上的手机又亮了一次。',17,MILK)
  }
  b.pulse(570,285)
  b.box(37,279,319,62,'#EB123043',8,'#A1DDBD8D')
  b.icon('chat',56,298,24)
  b.text(91,286,202,46,'进入《当鬼》读者群',16,MILK)
  b.icon('next',316,301,18)
  b.hit('a','进入读者群',37,279,319,62)
  b.hit('a','查看手机',510,241,126,107)
}
export function opening(b: Frame,g: Session): void {
  const p=g.run.stage
  if (p===S.Threshold) threshold(b,g)
  else if (p<=S.Notebook) room(b,g)
  else if (p===S.Diary) diary(b,g)
  else if (p===S.Reader) reader(b,g)
  else website(b,g)
}
export function upstairs(b: Frame,g: Session): void {
  const top=g.run.stage===S.Upstairs
  b.base=top?'place2':'lookup'
  b.shade(0,0,578,H,'#F40A1A28',FADE,90)
  b.text(58,85,380,39,'《当鬼》    /    '+(top ? '桥上' : '楼上'),15,GOLD)
  b.rule(60,140,188)
  b.text(58,154,451,126,top?'我在水下等了十八年，等一个能替我的人。\n桥上有人停下来，朝水里看。':'我在楼上，看他们一页一页地读我。\n没有人抬头。',19,MILK,PRINT,0,36)
  b.next(top?'翻到下一页':'看群消息','n',146)
}
