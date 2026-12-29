import { Run, S, ending, replay, rewind } from './Story'

export class Library {
  version: number = 2
  serial: number = 0
  volume: number = 0
  music: boolean = true
  effects: boolean = true
  calm: boolean = false
  instant: boolean = false
  current: string[] = ['', '']
  furthest: string[] = ['', '']
  // Each unlocked ending carries its witness path. Replaying it cannot overwrite a live run.
  keepsakes: string[] = ['', '']
  file(index: number): Run {
    return replay(index,this.current[index]) ?? new Run(index)
  }
  storeRun(r: Run): void {
    this.volume = r.volume
    this.current[r.volume] = r.trace
    const last=replay(r.volume,this.furthest[r.volume])
    if (!last || r.stage>=last.stage) this.furthest[r.volume]=r.trace
    const n = ending(r)
    if (n >= 0) this.keepsakes[n] = r.trace
  }
  checkpoint(index: number, p: S): Run | undefined {
    const last = replay(index,this.furthest[index])
    return last ? rewind(last,p) : undefined
  }
  unlocked(): number {
    let count = 0
    for (let i = 0; i < this.keepsakes.length; i++) if (this.keepsakes[i] !== '') count++
    return count
  }
}
export function encode(b: Library): string {
  return JSON.stringify(b)
}
export function decode(txt: string): Library | undefined {
  if (!txt || txt.length > 4096) return undefined
  try {
    const b = JSON.parse(txt) as Library
    if (b.version !== 2 || !Number.isSafeInteger(b.serial) || b.serial < 0 || b.serial > 1000000000 ||
      !Number.isInteger(b.volume) || b.volume < 0 || b.volume > 1 || typeof b.music !== 'boolean' ||
      typeof b.effects !== 'boolean' || typeof b.calm !== 'boolean' || typeof b.instant !== 'boolean' ||
      !Array.isArray(b.current) || !Array.isArray(b.furthest) || !Array.isArray(b.keepsakes) ||
      b.current.length !== 2 || b.furthest.length !== 2 || b.keepsakes.length !== 2) return undefined
    for (let i = 0; i < 2; i++) {
      if (b.current[i] === '' && b.furthest[i] === '') continue
      const t = replay(i,b.current[i])
      const u = replay(i,b.furthest[i])
      if (!t || !u || t.stage>u.stage) return undefined
      if (ending(t) >= 0 && !b.keepsakes[ending(t)]) return undefined
      if (ending(u) >= 0 && !b.keepsakes[ending(u)]) return undefined
    }
    for (let j = 0; j < 2; j++) {
      if (b.keepsakes[j] === '') continue
      const v = j
      const r = replay(v,b.keepsakes[j])
      if (!r || ending(r) !== j || replay(v,b.furthest[v])?.stage !== S.End) return undefined
    }
    const clean = new Library()
    clean.serial = b.serial
    clean.volume = b.volume
    clean.music = b.music
    clean.effects = b.effects
    clean.instant = b.instant
    clean.calm = b.calm
    clean.current = b.current
    clean.furthest = b.furthest
    clean.keepsakes = b.keepsakes
    return clean
  } catch (_) { return undefined }
}
export interface Backing {
  read(key: string): string
  write(key: string, value: string): void
  sync(): Promise<void>
}
export class Loaded {
  book: Library
  tip: string
  constructor(book: Library, tip: string = '') {
    this.book = book
    this.tip = tip
  }
}
export class Journal {
  private last: string = 'b'
  private serial: number = 0
  private next: string = ''
  private flushing: boolean = false
  private device: Backing
  private report: (bad: boolean) => void
  constructor(device: Backing, report: (bad: boolean) => void) {
    this.device = device
    this.report = report
  }
  load(): Loaded {
    const a = this.device.read('a')
    const b = this.device.read('b')
    const x = decode(a)
    const y = decode(b)
    if (!x && !y) return new Loaded(new Library(),a || b ? '两份记录均损坏，已回到书封。' : '')
    this.last = x && (!y || x.serial > y.serial) ? 'a' : 'b'
    const file = this.last === 'a' ? x : y
    if (!file) return new Loaded(new Library(),'进度暂时无法读取。')
    this.serial = file.serial
    return new Loaded(file,(a !== '' && !x) || (b !== '' && !y) ? '一份记录受损，已恢复另一份。' : '')
  }
  store(book: Library): void {
    book.serial = ++this.serial
    this.next = encode(book)
    if (!this.flushing) this.commit()
  }
  // Keep the last successful slot untouched until the next one is durable.
  private async commit(): Promise<void> {
    this.flushing = true
    while (this.next !== '') {
      const slot = this.last === 'a' ? 'b' : 'a'
      const value = this.next
      this.next = ''
      let old: string | undefined = undefined
      try {
        old = this.device.read(slot)
        this.device.write(slot,value)
        await this.device.sync()
        this.last = slot
        this.report(false)
      } catch (_) {
        if (old !== undefined) {
          try { this.device.write(slot,old) } catch (_) {}
        }
        this.report(true)
      }
    }
    this.flushing = false
  }
}
