// Windowlight scaffold / B / temporary integration interface
import { S } from '../game/Story'
import { Session } from '../game/Session'
import { linked } from '../game/Evidence'
import { Frame, W, GOLD, MILK, SOFT, CELL, BRUSH, FADE } from './Layout'
import { title, overlay } from './Shelf'
import { investigate } from './Investigation'
import { clues } from './Clues'
export function draw(g: Session):Frame {
  const b=new Frame(g.book.calm)
  const p=g.run.stage
  const ready=linked('a','0')
  if (g.home) {
    title(b,g)
    b.box(554,24,232,36,'#DC112735',4,'#819FB6B6')
    b.center(554,24,232,36,'基础框架    /    剧情待接入',14,GOLD,CELL)
  } else {
    if(p===S.Threshold || p===S.Portrait || p===S.Ponds) {
      const first=p===S.Threshold
      const end=p===S.Ponds
      b.base=first?'room':end?'street':'door'
      b.shade(0,0,694,380,'#FA071925',FADE,90)
      b.pic('@crest',51,56,62,25)
      b.text(125,51,435,35,'桥头楼上    /    模块联调',15,GOLD,CELL)
      b.text(49,110,575,58,first?'书桌前':end?'线索核对完成':'门外的雨',32,MILK,CELL)
      b.rule(51,182,382)
      b.text(52,193,582,75,first?(ready?'推理模块已接入，可以试走古城街图。':'先点击下方按钮，检查场景切换和返回。'):
        end?'已走完独立演练。合入剧情模块后接回原有故事。':'场景已切换。右上角可以暂停阅读，回到书封。',16,SOFT,CELL)
      b.button(first?'x':'r',first?'查看下一幕':'返回书桌',52,292,166,45,true,true)
      if(first && ready) b.button('y','演练推理',233,292,156,45)
    } else if(p===S.Parallel || p===S.Ticket) clues(b,g)
    else investigate(b,g)
    b.small('pause','pause','暂停',750,6)
  }
  overlay(b,g)
  if (g.panel) b.motion=''
  if (b.calm) b.motion=''
  for (let i=0;i<b.layers.length;i++) {
    const q=b.layers[i]
    if (b.calm || g.panel) q.motion=''
    // Immutable identity, including the style. An unchanged layer is stable across message ticks.
    q.id=i+'-'+q.kind+'-'+q.text+'-'+q.asset+'-'+q.x+'-'+q.y+'-'+q.w+'-'+q.h+'-'+q.ink+'-'+q.stroke+'-'+q.motion+'-'+q.opacity+'-'+q.size+'-'+q.rotate+'-'+q.radius+'-'+q.face+'-'+q.align+'-'+q.line+'-'+q.border
  }
  return b
}
