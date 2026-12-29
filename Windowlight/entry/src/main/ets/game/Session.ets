import { Run, S, Cue, step, cutMs, rewind, replay, isChat } from './Story'
import { Library } from './Save'
import { messages, notes, logPages, solution } from './Script'
import { scoreFor } from './Audio'

export function firstBeat(r: Run, instant: boolean): number {
  if (isChat(r.stage)) {
    const n = messages(r,r.stage).length
    return instant || r.stage === S.Silence ? n : 1
  }
  return 0
}
// Use the same clock in the browser and on the device. Milliseconds arrive from the host only
// while visible. A modal consumes no story time and never dispatches an underlying action.
export class Session {
  book: Library
  run: Run
  home: boolean = true
  panel: string = ''
  returnTo: string = ''
  memory: boolean = false
  page: number = 0
  beat: number = 0
  elapsed: number = 0
  notice: string = ''
  bad: boolean = false
  cue: Cue = Cue.None
  revision: number = 0
  cut: number = 0
  private expires: number = 0
  private jump: S = S.Choice
  constructor(book: Library = new Library()) {
    this.book = book
    this.run = book.file(book.volume)
  }
  track(): string {
    return scoreFor(this.run.stage,this.home,this.book.music,this.book.effects)
  }
  toast(s: string): void {
    this.notice = s
    this.expires = 3100
  }
  private write(): void {
    this.revision++
  }
  private enter(r: Run, cue: Cue): void {
    const staticPage=(this.run.stage===r.stage || (this.run.stage===S.Spell && r.stage===S.Scar)) &&
      !this.home && this.panel==='' && !this.memory
    this.run = r
    this.home = false
    this.panel = ''
    this.returnTo = ''
    this.elapsed = 0
    this.beat = firstBeat(r,this.book.instant)
    this.cue = cue
    this.notice = ''
    if (!staticPage) this.cut++
    if (!this.memory) {
      this.book.storeRun(r)
      this.write()
    }
  }
  private open(p: string, ret: string = ''): void {
    this.panel = p
    this.returnTo = ret
    this.page = 0
    this.notice = ''
  }
  private goHome(): void {
    const was = this.memory
    this.memory = false
    this.run = this.book.file(this.book.volume)
    this.home = true
    this.cut++
    this.open(was ? 'collection' : '')
  }
  back(): boolean {
    if (this.panel !== '') return this.act('close')
    if (!this.home) return this.act('pause')
    return false
  }
  private confirm(to: S): boolean {
    const r = this.book.checkpoint(this.run.volume,to)
    if (!r || this.memory) return false
    this.jump = to
    this.open('redo',this.panel)
    return true
  }
  private shelf(key: string): boolean {
    if (key === 'start' && this.home && !this.panel) {
      this.enter(this.book.file(this.book.volume),Cue.Page)
      return true
    }
    if (key === 'books' && this.home && !this.panel) {
      this.open('books')
      return true
    }
    if (this.panel === 'books' && ['vol0','vol1'].includes(key)) {
      const v = Number(key.slice(-1))
      this.book.volume = v
      this.enter(this.book.file(v),Cue.Page)
      return true
    }
    if (!this.home && !this.memory && this.run.stage===S.End) {
      const v=1-this.run.volume
      if (key==='cross' && !this.panel) {
        if (this.book.keepsakes[v]) {
          this.open('collection')
          return this.shelf('end'+v)
        }
        this.open('cross')
        this.cue=v===1 ? Cue.Whistle : Cue.Page
        return true
      }
      if (key==='through' && this.panel==='cross') {
        // Only transfer the common prefix. The branch, montage and ending still have to be played.
        const prefix=rewind(this.run,S.VoiceC)
        const point=prefix ? replay(v,prefix.trace) : undefined
        if (!point || point.stage!==S.VoiceC) return false
        this.enter(point,v===1 ? Cue.Metal : Cue.Message)
        return true
      }
    }
    if (key === 'collection' && (this.home || this.run.stage === S.End) && !this.panel) {
      this.open('collection')
      return true
    }
    if (this.panel === 'collection' && ['end0','end1'].includes(key)) {
      const i = Number(key.slice(-1))
      const full = replay(i,this.book.keepsakes[i])
      if (!full) return false
      const start = i === 0 ? S.Bridge : S.Whistle
      const r = rewind(full,start)
      if (!r) return false
      this.memory = true
      this.enter(r,i === 1 ? Cue.Whistle : Cue.Page)
      return true
    }
    return false
  }
  private notebook(key: string): boolean {
    if (key === 'notes' && !this.home && (!this.panel || this.panel === 'log')) {
      this.open('notes')
      this.page = Math.max(0,notes(this.run,this.waiting()).length-1)
      return true
    }
    if (key === 'log' && !this.home && (!this.panel || this.panel === 'notes') && logPages(this.run,this.waiting()).length > 0) {
      this.open('log')
      this.page = logPages(this.run,this.waiting()).length-1
      return true
    }
    if (this.panel === 'log' || this.panel === 'notes') {
      const n = this.panel === 'log' ? logPages(this.run,this.waiting()).length : notes(this.run,this.waiting()).length
      if (key === 'prev' && this.page > 0) { this.page--; this.cue=Cue.Page; return true }
      if (key === 'more' && this.page < n-1) { this.page++; this.cue=Cue.Page; return true }
      if (key === 'listen' && this.panel === 'notes' && n > 0 && this.page === 0) {
        this.cue = Cue.Whisper
        if (!this.book.effects) this.toast('音效已关闭，可以在设置中打开。')
        return true
      }
    }
    return false
  }
  private options(key: string): boolean {
    if (key === 'close' && this.panel) {
      const target = this.returnTo
      this.open(target,target === 'settings' && !this.home || target === 'forks' && this.run.stage !== S.End ? 'pause' : '')
      return true
    }
    if (key === 'pause' && !this.home && !this.panel) { this.open('pause'); return true }
    if (key === 'help' && !this.home && !this.panel) { this.open('help'); return true }
    if (key === 'solution' && this.panel==='help' && solution(this.run)!=='') { this.open('solution','help'); return true }
    if (key === 'settings' && ((this.home && !this.panel) || this.panel === 'pause')) {
      this.open('settings',this.panel)
      return true
    }
    if (this.panel === 'settings') {
      if (key === 'credits') { this.open('credits','settings'); return true }
      if (key === 'music') this.book.music = !this.book.music
      else if (key === 'effects') this.book.effects = !this.book.effects
      else if (key === 'motion') this.book.calm = !this.book.calm
      else if (key === 'instant') {
        this.book.instant = !this.book.instant
        if (this.book.instant && isChat(this.run.stage)) this.beat = messages(this.run,this.run.stage).length
      } else if (key !== 'retry') return false
      this.write()
      return true
    }
    if (key === 'home' && !this.home && (this.panel === 'pause' || (!this.panel && this.run.stage === S.End))) {
      this.goHome()
      return true
    }
    if (this.memory || this.home) return false
    if (key === 'forks' && (this.panel === 'pause' || (!this.panel && this.run.stage === S.End))) {
      this.open('forks',this.panel)
      return true
    }
    if (key === 'restart' && (this.panel === 'pause' || (!this.panel && this.run.stage === S.End))) {
      this.open('reset',this.panel)
      return true
    }
    if (this.panel === 'reset' && key === 'yes') { this.enter(new Run(this.run.volume),Cue.Page); return true }
    if (this.panel === 'forks') {
      if (key === 'reply') return this.confirm(S.Choice)
      if (key === 'street') return this.confirm(S.Street)
      if (key === 'mystery') return this.confirm(S.Question)
      if (key === 'group') return this.confirm(S.Joined)
    }
    if (this.panel === 'redo' && key === 'yes') {
      const r = this.book.checkpoint(this.run.volume,this.jump)
      if (!r) return false
      this.enter(r,Cue.Page)
      return true
    }
    return false
  }
  waiting(): boolean {
    return isChat(this.run.stage) && this.beat < messages(this.run,this.run.stage).length
  }
  act(key: string): boolean {
    this.cue = Cue.Wire
    if (this.shelf(key) || this.options(key) || this.notebook(key)) return true
    this.cue = Cue.None
    if (this.home || this.panel) return false
    if (this.run.stage===S.Street && ['look0','look1','look2'].includes(key)) {
      const detail=Number(key.slice(-1))
      if (!(this.run.bits & (1<<detail))) return false
      this.beat=detail+1
      this.cue=Cue.Wire
      return true
    }
    if (key==='again' && this.run.stage===S.Scar) {
      this.elapsed=0
      this.beat=0
      this.cue=Cue.Wire
      return true
    }
    if (this.run.stage===S.Spell && this.beat===0 && key==='a') return false
    if (this.run.stage===S.Unsent && this.beat===0 && !this.book.calm && key==='n') {
      this.beat=1
      this.cue=Cue.Wire
      return true
    }
    if (key === 'listen' && this.run.stage === S.Spell) {
      this.beat = 1
      this.cue = Cue.Whisper
      if (!this.book.effects) this.toast('音效已关闭，可以在设置中打开。')
      return true
    }
    if (this.waiting()) {
      if (key !== 'reveal') return false
      this.beat = messages(this.run,this.run.stage).length
      this.cue = Cue.Message
      return true
    }
    if (key === 'reveal') return false
    if (key === 't' && this.run.stage === S.Diary && !this.book.calm && this.elapsed < 4320) {
      this.beat=1
      this.elapsed=4320
      this.cue=Cue.Page
      return true
    }
    const out = step(this.run,key)
    if (!out.ok) {
      this.cue = out.cue
      this.toast(out.tip)
      return true
    }
    this.enter(out.run,out.cue)
    return true
  }
  tick(ms: number): boolean {
    this.cue = Cue.None
    let changed = false
    if (this.notice !== '') {
      this.expires -= ms
      if (this.expires <= 0) { this.notice = ''; changed = true }
    }
    if (this.home || this.panel) return changed
    const p = this.run.stage
    this.elapsed += ms
    if (this.waiting()) {
      const last = messages(this.run,p)[this.beat-1]
      const delay = p === S.Dot ? 1750 : Math.min(3400,660+last.text.length*51)
      if (this.elapsed >= delay) {
        this.beat++
        this.elapsed = 0
        this.cue = Cue.Message
        return true
      }
      return changed
    }
    const period = cutMs(p)
    if (!this.book.calm && period > 0 && this.elapsed >= period) return this.act('t')
    if (p===S.Scar && !this.book.calm) {
      if (this.beat===0 && this.elapsed>=3900) { this.beat=1; return true }
      if (this.beat===1 && this.elapsed>=4350) { this.beat=2; return true }
    }
    if ((p===S.Danger || p===S.Facing) && this.beat===0 && this.elapsed>=1850) {
      this.beat=1
      return true
    }
    if (p===S.Unsent && this.beat===0 && (this.book.calm || this.elapsed>=970)) {
      this.beat=1
      return true
    }
    if (p === S.Reader && this.run.volume > 0 && this.beat === 0 && this.elapsed >= 2070) {
      this.beat = 1
      this.cue = Cue.Metal
      return true
    }
    if (p === S.Spell && this.beat === 0 && this.elapsed >= 1450) {
      this.beat = 1
      this.cue = Cue.Whisper
      return true
    }
    if (p === S.Comments && this.beat === 0 && this.elapsed >= 700) {
      this.beat = 1
      this.cue = Cue.Message
      return true
    }
    if (p === S.Comments && !this.book.calm && this.beat === 1 && this.elapsed >= 2700) {
      this.beat = 2
      return true
    }
    if (p === S.Diary && !this.book.calm && this.beat === 0 && this.elapsed >= 4320) {
      this.beat = 1
      return true
    }
    if (p === S.Whistle && this.beat === 0 && this.elapsed >= 2100) {
      this.beat = 1
      return true
    }
    return changed
  }
}
