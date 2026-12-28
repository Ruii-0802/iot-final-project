// Windowlight scaffold / B / temporary integration interface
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

export const TITLES: string[] = ['框架试读','接口演练']
export const VOLS: string[] = ['壹','贰']
export const ENDINGS: string[] = ['演练结束','演练结束']
export function isChat(p: S): boolean {return false}
export function cutMs(p: S): number {return 0}
export function part(p: S): number {return 0}
export function chapter(p: S,volume:number): string {return '联调预览'}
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

// Preview-only input adapter. It never unlocks a production ending.
export function step(r: Run,key: string): Move {
  const p=r.stage
  const d=r.draft
  if (key==='r' && (p===S.Portrait || p===S.Ponds)) return new Move(new Run(r.volume))
  if (p===S.Threshold && key==='x') return proceed(r,key,S.Portrait)
  if (p===S.Threshold && key==='y') return proceed(r,key,S.Parallel)
  if (p===S.Parallel) {
    if (!r.bits && key==='a') return proceed(r,key,p,Cue.Wire,1)
    if (r.bits===1 && key==='b') return proceed(r,key,p,Cue.Wire,3)
    if (r.bits===3 && key==='n') return proceed(r,key,S.Byline)
  }
  if (p===S.Byline) {
    if (key==='a') return proceed(r,key,p,Cue.Page,1)
    if (key==='n' && r.bits) return proceed(r,key,S.Ticket)
  }
  if (p===S.Ticket && key==='b') return proceed(r,key,S.Street)
  if (p===S.Street) {
    const n='abc'.indexOf(key)
    if (n>=0 && n<3) return proceed(r,key,p,Cue.Note,r.bits|(1<<n))
    if (key==='n' && r.bits===7) return proceed(r,key,S.Route)
  }
  if (p===S.Route || p===S.Why || p===S.Archive) {
    if(key==='z') return pencil(r,p===S.Route?d.slice(0,-1):'')
    if(key==='n') {
      const msg=p===S.Route?roadTip(d):p===S.Why?quoteTip(d):d==='bc'?'':'检查已圈选的两句。'
      if (msg) return reject(r,msg)
      return proceed(r,key,p===S.Route?S.Why:p===S.Why?S.Archive:S.Recipient)
    }
    if(p===S.Route) {
      if(key==='0') return pencil(r,'')
      if(d.includes(key)) return pencil(r,d.slice(0,d.indexOf(key)+1))
      if(linked(d?d.slice(-1):'0',key)) return pencil(r,d+key)
      return reject(r,'请沿相邻的街道走。')
    }
    if(p===S.Why) return pencil(r,quoteEdit(d,key))
    const marked=markEdit(d,key)
    if(marked.length<=2) return pencil(r,marked)
  }
  if(p===S.Recipient && key==='c') return proceed(r,key,S.Ponds)
  return reject(r,'请再核对线索。')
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
