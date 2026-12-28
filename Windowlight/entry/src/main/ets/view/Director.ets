import { S, VOLS, chapter, isChat, cutMs } from '../game/Story'
import { Session } from '../game/Session'
import { Frame, W, GOLD, MILK, PRINT, FADE, LayerType } from './Layout'
import { title, complete, overlay } from './Shelf'
import { opening, upstairs } from './Reading'
import { chat, question, choose } from './Threads'
import { investigate } from './Investigation'
import { clues, field } from './Clues'
import { finale } from './Finale'

function header(b: Frame,g: Session): void {
  const p=g.run.stage
  const bare=(p>=S.Bridge) || p===S.Silence || p===S.Wait
  const hideTitle=p===S.Diary || p===S.Spell || p===S.Scar
  if (!bare && !hideTitle && !g.memory) {
    b.shade(0,0,W,59,'#E4071825',FADE)
    b.badge(32,15,VOLS[g.run.volume])
    b.text(67,6,355,40,chapter(p,g.run.volume),15,MILK,PRINT)
  }
  if (g.memory) b.text(35,10,123,32,'结尾回放',14,GOLD)
  b.small('pause','pause','暂停',750,6)
  if (!bare && !g.memory) {
    b.small('help','bulb','提示',705,6)
    b.small('notes','book','手记与群聊回看',660,6)
  }
}
export function draw(g: Session): Frame {
  const b=new Frame(g.book.calm)
  const p=g.run.stage
  if (g.home) title(b,g)
  else if (p===S.End) complete(b,g)
  else {
    if (p<=S.Reader) opening(b,g)
    else if (isChat(p)) chat(b,g)
    else if (p===S.Upstairs || p===S.Window) upstairs(b,g)
    else if (p===S.Question || p===S.Align || p===S.Resonance) question(b,g)
    else if (p===S.Parallel || p===S.Ticket || p===S.Contrast) clues(b,g)
    else if (p===S.Byline || p===S.Street || p===S.Route || p===S.Why || p===S.Archive ||
      p===S.Margin || p===S.Recipient || p===S.Unsent) investigate(b,g)
    else if (p===S.Choice) choose(b,g)
    else if (p<S.Bridge) field(b,g)
    else finale(b,g)
    header(b,g)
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
