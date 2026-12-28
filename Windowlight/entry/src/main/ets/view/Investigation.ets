// Windowlight scaffold / A / temporary integration interface
import { S } from '../game/Story'
import { Session } from '../game/Session'
import { Frame } from './Layout'
import { sample } from './Clues'
export function investigate(b: Frame,g: Session): void {
  const p=g.run.stage
  const marks=g.run.bits
  const d=g.run.draft.length
  if (p===S.Byline) sample(b,'采访落款',marks===0?'a':'n')
  else if (p===S.Street) sample(b,'古城照片',marks===0?'a':marks===1?'b':marks===3?'c':'n')
  else if (p===S.Route) sample(b,'古城街图',d===0?'a':d===1?'c':'n')
  else if (p===S.Why) sample(b,'还原引文','aden'.charAt(d))
  else if (p===S.Archive) sample(b,'找出插话','bcn'.charAt(d))
  else if (p===S.Recipient) sample(b,'收件人核对','c')
  else sample(b,p===S.Margin?'日记页边':'未发出的草稿','n')
}
