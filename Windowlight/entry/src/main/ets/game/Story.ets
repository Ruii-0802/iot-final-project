import { linked, roadTip, quoteEdit, quoteTip, markEdit } from './Evidence'

// The order of the enum is also the reading order. A replay revalidates each scene.
// Editable scenes replace their own suffix so that corrections cannot exhaust a save.
export enum S {
  Threshold, Portrait, Paper, Spell, Scar, Notebook, Diary, Comments, Deleted, Reader,
  Joined, Authors, Parallel, Byline, Adjacent, Missing, Ticket, Street, Route, Located, Margin, Remainder,
  Upstairs, Window, Question, Align, Resonance, Dates, Why, Archive, Contrast,
  Traces, Recipient, Ponds, At, Arrivals, OneOfYou, Readers, Diagnosis, Ask, Silence, Sprint, Wait, Dot,
  Danger, Facing, Unsent, Choice, Answer, Dispatch, VoiceA, VoiceB, VoiceC,
  Bridge, Lights, Care, Running, LockedEnd, Whistle, Key, See, Caught, Blessing, End
}
export enum Cue {
  Page, Wire, Fault, Chime, Ring, Note, Drop, Shutter, Quiet, Latch, Whistle, Metal, Whisper, Water, Message, None
}
export const TITLES: string[] = ['断章', '接住钥匙的人']
export const VOLS: string[] = ['壹', '贰']
export const ENDINGS: string[] = ['断章', '接住钥匙的人']
export const PARTS: string[] = ['水从门缝进来', '纸上的名字', '楼上的眼睛', '有人在吗', '第一个回答', '灯还亮着']
export function part(p: S): number {
  if (p < S.Joined) return 0
  if (p < S.Upstairs) return 1
  if (p < S.At) return 2
  if (p < S.Danger) return 3
  if (p < S.Bridge) return 4
  return 5
}
export function chapter(p: S, volume: number): string {
  if (part(p) === 5 && volume === 0) return '断章'
  return PARTS[part(p)]
}
export class Run {
  volume: number = 0
  stage: S = S.Threshold
  trace: string = '*'
  bits: number = 0
  reply: number = 0  // 1: ask about safety first. 2: acknowledge the writing first.
  draft: string = ''
  constructor(volume: number = 0) {
    this.volume = volume === 1 ? 1 : 0
  }
}
export function ending(r: Run): number {
  if (r.stage !== S.End) return -1
  return r.volume
}
export function isChat(p: S): boolean {
  return [S.Joined,S.Authors,S.Adjacent,S.Missing,S.Located,S.Remainder,S.Dates,S.At,S.Arrivals,S.OneOfYou,
    S.Readers,S.Diagnosis,S.Ask,S.Silence,S.Dot,S.Answer,S.VoiceA,S.VoiceB,S.VoiceC].includes(p)
}
export class Move {
  run: Run
  ok: boolean
  tip: string
  cue: Cue
  constructor(run: Run, ok: boolean = true, tip: string = '', cue: Cue = Cue.Page) {
    this.run = run
    this.ok = ok
    this.tip = tip
    this.cue = cue
  }
}
function reject(r: Run, tip: string = '这一步还没有发生。'): Move {
  return new Move(r,false,tip,Cue.Fault)
}
function proceed(r: Run, key: string, target: S, cue: Cue = Cue.Page, bits: number = 0): Move {
  const t = new Run(r.volume)
  t.stage = target
  t.trace = r.trace + key
  t.bits = bits
  t.reply = r.reply
  if (r.stage === S.Choice) t.reply = key === 'a' ? 1 : 2
  return new Move(t,true,'',cue)
}
function pencil(r: Run, draft: string): Move {
  const m=proceed(r,'',r.stage,Cue.Wire)
  m.run.draft=draft
  m.run.trace=r.trace.slice(0,r.trace.length-r.draft.length)+draft
  return m
}
function examine(r: Run,key: string): Move {
  const d=r.draft
  if (r.stage===S.Route) {
    if (key==='n') {
      const error=roadTip(d)
      return error ? reject(r,error) : proceed(r,key,S.Located,Cue.Ring)
    }
    if (key==='z') return d ? pencil(r,d.slice(0,-1)) : reject(r,'已经回到下车处。')
    if (key==='0') return d ? pencil(r,'') : reject(r,'从这里出发，点一个相邻的地点。')
    if (!'abcdef'.includes(key)) return reject(r)
    if (d.includes(key)) {
      const end=d.indexOf(key)+1
      return end===d.length ? reject(r,'已经在这里了。点走过的地点可以退回。') : pencil(r,d.slice(0,end))
    }
    const last=d ? d[d.length-1] : '0'
    if (!linked(last,key)) return reject(r,'这两处没有直达的路。沿着浅色街道走。')
    return pencil(r,d+key)
  }
  if (r.stage===S.Why) {
    if (key==='n') {
      const error=quoteTip(d)
      return error ? reject(r,error) : proceed(r,key,S.Archive,Cue.Chime)
    }
    if (key==='z' && d) return pencil(r,'')
    if ('abcdef'.includes(key)) return pencil(r,quoteEdit(d,key))
    return reject(r)
  }
  if (r.stage===S.Archive) {
    if (key==='n') {
      if (d.length!==2) return reject(r,'找出两次把话题带开的回话。')
      if (d!=='bc') return reject(r,'追问和附和没有带开话题。谁在替疑点找理由？')
      return proceed(r,key,S.Contrast,Cue.Chime)
    }
    if (key==='z' && d) return pencil(r,'')
    if (!'abcd'.includes(key)) return reject(r)
    const marks=markEdit(d,key)
    if (marks.length>2) return reject(r,'已经圈了两条。再点一次可以取消。')
    return pencil(r,marks)
  }
  return reject(r)
}
// Tokens a/b/c denote visible choices. n turns the page. t is a clocked cinematic cut.
// Only the current scene can grant an interaction. There is no generic jump-to-stage action.
export function step(r: Run, key: string): Move {
  const p = r.stage
  if (typeof key!=='string' || key.length !== 1 || r.trace.length >= 112) return reject(r)
  if (p===S.Why || p===S.Route || p===S.Archive) return examine(r,key)
  if (p === S.Threshold) return key === 'a' ? proceed(r,key,S.Portrait,Cue.Water) : reject(r)
  if (p === S.Portrait) {
    if (key === 'a') return proceed(r,key,S.Paper,Cue.Quiet)
    return reject(r,'灯下立着一张黑白照片。先靠近看看。')
  }
  if (p === S.Paper) {
    if (key === 'b') return proceed(r,key,S.Spell,Cue.Page)
    return reject(r,'相框旁边，压着一张写满朱砂字的黄纸。')
  }
  if (p === S.Spell) return key === 'a' ? proceed(r,key,S.Scar,Cue.Wire) : reject(r,'黄纸底下，还有一行被划掉的小字。')
  if (p === S.Scar) return key === 'n' ? proceed(r,key,S.Notebook,Cue.Quiet) : reject(r)
  if (p === S.Notebook) return key === 'c' ? proceed(r,key,S.Diary) : reject(r,'右边那本旧日记，露出了一小截红书签。')
  if (p === S.Reader) return key === 'a' ? proceed(r,key,S.Joined,Cue.Message) : reject(r)
  if (p === S.Parallel) {
    if (r.bits === 0) {
      if (key === 'a') return proceed(r,key,p,Cue.Chime,1)
      return reject(r,'先看谁在校运会上跑了最后一棒。')
    }
    if (r.bits === 1 && key === 'b') return proceed(r,key,p,Cue.Chime,3)
    if (key === 'n' && r.bits === 3) return proceed(r,key,S.Byline,Cue.Page)
    return reject(r,'名单上还有一个名字，整篇日记里她没说过一句话。')
  }
  if (p === S.Byline) {
    if (key==='a' && r.bits===0) return proceed(r,key,p,Cue.Page,1)
    if (key==='n' && r.bits===1) return proceed(r,key,S.Adjacent,Cue.Message)
    return reject(r,'把校报右下角翻开，落款压在下面。')
  }
  if (p === S.Missing) return key === 'a' ? proceed(r,key,S.Ticket) : reject(r)
  if (p === S.Ticket) {
    if (key === 'b') return proceed(r,key,S.Street,Cue.Shutter)
    return reject(r,key === 'a' ? '学校是她出发的地方。看看她在哪一站下车。' : '池塘在另一个省。车票上印着古城。')
  }
  if (p===S.Street) {
    if (key==='n') return r.bits===7 ? proceed(r,key,S.Route,Cue.Chime) : reject(r,'照片里还有细节没有找到。')
    const k='abc'.indexOf(key)
    if (k===-1) return reject(r,'再看看女孩们带的东西，还有街道尽头。')
    if ((r.bits & (1<<k))!==0) return reject(r,'这处已经记下了。看看照片的其他地方。')
    return proceed(r,key,p,Cue.Note,r.bits|(1<<k))
  }
  if (p === S.Question) return key === 'b' ? proceed(r,key,S.Align,Cue.Wire) : reject(r,'有人只问她接下来该怎么办。')
  if (p === S.Align) {
    if (key === 'c') return proceed(r,key,S.Resonance,Cue.Quiet)
    return reject(r,key === 'a' ? '这页写的是操场。再找找看风景的人。' : '“我”在水下。谁在楼上看着所有人？')
  }
  if (p===S.Recipient) {
    if (key==='c') return proceed(r,key,S.Ponds,Cue.Quiet)
    return reject(r,key==='a' ? '她在等电话，没在跑道上。再翻翻报纸的折角。' : '记者写下这段话。再看看，是谁在终点等女儿？')
  }
  if (p === S.Choice) return key === 'a' || key === 'b' ? proceed(r,key,S.Answer,Cue.Message) : reject(r)
  if (p === S.Key) return key === 'u' ? proceed(r,key,S.See,Cue.Chime) : reject(r,'向上滑，或轻触楼上亮起的窗。')
  if (p === S.End) return reject(r)
  // All clocked shots also have a manual advance for readers using reduced motion.
  if (key !== (cutMs(p) > 0 ? 't' : 'n')) return reject(r)
  if (p === S.Diary) return proceed(r,key,S.Comments,Cue.Latch)
  if (p === S.Comments) return proceed(r,key,S.Deleted,Cue.Fault)
  if (p === S.Deleted) return proceed(r,key,S.Reader,r.volume === 0 ? Cue.Ring : Cue.Whistle)
  if (p === S.Resonance) return proceed(r,key,S.Dates,Cue.Message)
  if (p === S.Silence) return proceed(r,key,S.Sprint,Cue.Water)
  if (p === S.Wait) return proceed(r,key,S.Dot,Cue.Message)
  if (p === S.VoiceC) return proceed(r,key,r.volume === 1 ? S.Whistle : S.Bridge,r.volume === 1 ? Cue.Whistle : Cue.Water)
  if (p === S.LockedEnd) return proceed(r,key,S.End,Cue.Quiet)
  if (p === S.Whistle) return proceed(r,key,S.Key,Cue.Quiet)
  if (p === S.See) return proceed(r,key,S.Caught,Cue.Metal)
  if (p === S.Caught) return proceed(r,key,S.Blessing,Cue.Page)
  const next: S = p + 1
  const sound = isChat(next) ? Cue.Message : cutMs(p) > 0 ? Cue.None : Cue.Page
  return proceed(r,key,next,sound)
}
export function cutMs(p: S): number {
  if (p === S.Diary) return 5200
  if (p === S.Comments) return 3100
  if (p === S.Resonance) return 2650
  if (p === S.Silence) return 2650
  if (p === S.Wait) return 3550
  if (p === S.Bridge || p === S.Lights) return 1750
  if (p === S.Care || p === S.Running) return 2400
  if (p === S.Whistle) return 3600
  return 0
}
export function replay(volume: number, trace: string): Run | undefined {
  if (!Number.isInteger(volume) || volume < 0 || volume > 1 || typeof trace !== 'string' ||
    trace.length === 0 || trace.length > 112 || trace[0] !== '*') return undefined
  let r = new Run(volume)
  for (let i = 1; i < trace.length; i++) {
    const m = step(r,trace[i])
    if (!m.ok) return undefined
    r = m.run
  }
  return r.trace === trace ? r : undefined
}
export function rewind(r: Run, to: S): Run | undefined {
  let t = new Run(r.volume)
  for (let i = 1; i < r.trace.length; i++) {
    if (t.stage === to) return t
    t = step(t,r.trace[i]).run
  }
  return t.stage === to ? t : undefined
}
