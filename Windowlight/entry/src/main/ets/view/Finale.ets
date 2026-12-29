import { S } from '../game/Story'
import { Session } from '../game/Session'
import { WISH } from '../game/Script'
import { Frame, H, W, INK, BRUSH, CELL, SOFT, TEAL, GOLD, MILK, OLD, PRINT, PALE, RUST, CLEAR, FADE } from './Layout'

function montage(b: Frame,g: Session): void {
  const p=g.run.stage
  let label=''
  if (p===S.Bridge) { b.base='place2'; b.rain() }
  if (p===S.Lights) {
    b.base='lights'
    b.rain()
  }
  if (p===S.Care) { b.base='care'; label='古城。有人在陪着陈曦。' }
  if (p===S.Running) { b.base='road'; b.rain() }
  if (label!=='') {
    b.shade(0,247,W,133,FADE,'#EB071620')
    b.text(46,301,554,57,label,18,MILK)
  }
  if (g.book.calm) b.next('下一幕','t')
  else {
    b.icon('next',750,325,20)
    b.hit('t','下一幕',721,310,67,49,20)
  }
}
function locked(b: Frame): void {
  b.base='place2'
  b.veil('#94081420')
  b.box(139,56,542,255,'#F7F2E8D3',8,'#FFE9B7')
  b.icon('ibook',167,77,20)
  b.text(197,67,246,42,'清水文学城   /   当鬼',15,INK)
  b.icon('ilock',554,77,18)
  b.text(579,67,80,39,'已锁定',14,RUST)
  b.rule(168,113,481,'#60825E3B')
  b.center(159,135,499,100,'你站在桥上看风景，\n看风景的人在楼上看你。',26,INK,BRUSH,42)
  b.text(242,244,381,39,'卞之琳　《断章》',15,'#765A3E',PRINT,2)
  b.small('n','next','合上这一篇',741,316)
}
function key(b: Frame,g: Session): void {
  const p=g.run.stage
  if (p===S.Whistle) {
    b.base='place1'
    b.shade(0,160,W,220,FADE,'#EC071620')
    b.text(44,276,570,63,'楼上又传来那声口哨。',22,MILK)
    if (g.beat>0) {
      b.text(44,326,484,31,'有什么东西，从亮着的窗口落了下来。',15,GOLD).motion='appear'
      b.next('望向窗外','t',136)
    }
    return
  }
  if (p===S.Key) {
    b.base='place2'
    b.rain()
    b.shade(0,219,W,161,FADE,'#D9071523')
    b.pic('@key',492,228,51,84).motion='fall'
    b.pulse(682,104)
    b.icon('up',46,293,30)
    b.text(87,279,332,54,'抬头，看向窗口',21,MILK)
    b.text(89,326,403,31,'向上滑动，或轻点亮着的窗。',14.5,GOLD)
    b.hit('u','抬头看窗口',581,55,182,140,38)
    b.hit('u','抬头',32,272,340,82)
    b.drag='up'
    return
  }
  b.base=p===S.Caught?'catch':'lookup'
  b.rain()
  b.shade(0,182,W,198,FADE,'#EA081823')
  if (p===S.See) {
    b.motion='look'
    b.text(43,278,435,56,'窗里，站着一个人。',21,MILK)
    b.next('接住钥匙','n',145)
  } else {
    const line='扔钥匙的人，终于看见下面有人接住了。'
    b.shade(0,0,453,H,'#B9091926',FADE,90)
    const keyLine=line.replace('，','，\n')
    b.text(43,153,328,138,keyLine,22.3,MILK,PRINT,0,39).motion='appear'
    b.small('n','next','读完这一篇',743,312)
  }
}
export function finale(b: Frame,g: Session): void {
  const p=g.run.stage
  if (p===S.LockedEnd) locked(b)
  else if (p<S.LockedEnd) montage(b,g)
  else if (p<=S.Caught) key(b,g)
  else {
    b.base='lookup'
    b.veil('#BD091924')
    b.pic('@crest',350,87,120,47)
    b.center(28,153,764,68,WISH,24,MILK,PRINT).motion='appear'
    b.pic('@ribbon',263,226,294,29)
    b.small('n','next','合上这一篇',739,312)
  }
}
