// Windowlight scaffold / A / temporary integration interface
import { S } from '../game/Story'
import { Session } from '../game/Session'
import { Frame, GOLD, MILK, SOFT, CELL, FADE } from './Layout'
export function sample(b: Frame,name: string,action: string): void {
  b.base='place5'
  b.veil('#CC0C1D29')
  b.pic('@crest',59,91,67,27)
  b.text(147,87,470,36,'剧情联调    /    推理模块待接入',16,GOLD,CELL)
  b.text(58,142,690,60,name,31,MILK,CELL)
  b.rule(59,215,550)
  b.text(60,226,670,44,'点击下方按钮按示例输入推进。合入甲模块后可亲自调查。',16,SOFT,CELL)
  b.next('演练下一步',action,179)
}
export function clues(b: Frame,g: Session): void {
  const r=g.run
  if (r.stage===S.Parallel) sample(b,'校报名册',r.bits===0?'a':r.bits===1?'b':'n')
  else if (r.stage===S.Ticket) sample(b,'行程核对','b')
  else sample(b,'对照旧消息','n')
}
export function field(b: Frame,g: Session): void {
  sample(b,'线下场景',g.run.stage===S.Wait?'t':'n')
}
