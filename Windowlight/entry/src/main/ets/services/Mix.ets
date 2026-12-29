import { common } from '@kit.AbilityKit'
import { media } from '@kit.MediaKit'
import { audio } from '@kit.AudioKit'
import { hilog } from '@kit.PerformanceAnalysisKit'
import { Cue } from '../game/Story'
import { FX, GAIN, musicGain } from '../game/Audio'
export class Mix {
  private context: common.UIAbilityContext
  private player?: media.AVPlayer
  private pool?: media.SoundPool
  private ids: number[] = []
  private paths: string[] = []
  private file: string = ''
  private target: string = ''
  private version: number = 0
  private disposed: boolean = false
  private fadeTimer: number = -1
  private voiceStream: number = 0
  private effects: boolean = false
  constructor(ctx: common.UIAbilityContext) {
    this.context = ctx
    this.load()
  }
  private async load(): Promise<void> {
    try {
      const pool = await media.createSoundPool(5, { usage: audio.StreamUsage.STREAM_USAGE_GAME, rendererFlags: 0 })
      if (this.disposed) { await pool.release(); return }
      this.pool = pool
      pool.on('error', () => { hilog.warn(0x0000, 'Windowlight', 'Sound pool unavailable') })
      for (let i = 0; i < FX.length && !this.disposed; i++) {
        const p = 'sound/' + FX[i] + '.wav'
        const data = this.context.resourceManager.getRawFdSync(p)
        this.paths.push(p)
        this.ids[i] = await pool.load(data.fd, data.offset, data.length)
      }
    } catch (_) { hilog.warn(0x0000,'Windowlight','Short sound loading stopped') }
  }
  cue(c: Cue): void {
    if (!this.effects || !this.pool || !this.ids[c]) return
    const v = GAIN[c]
    try {
      if (c === Cue.Whisper) this.stopVoice()
      this.pool.play(this.ids[c],{leftVolume:v,rightVolume:v,loop:0,priority:1}).then((id:number)=>{
        if (c === Cue.Whisper) {
          this.voiceStream = id
          if (!this.effects || this.disposed) this.stopVoice()
        }
      }).catch(()=>{})
    } catch (_) {}
  }
  stopVoice(): void {
    if (this.pool && this.voiceStream > 0) {
      try { this.pool.stop(this.voiceStream).catch(()=>{}) } catch (_) {}
      this.voiceStream = 0
    }
  }
  private close(p: string): void {
    try { this.context.resourceManager.closeRawFdSync(p) } catch (_) {}
  }
  private detach(): void {
    clearInterval(this.fadeTimer)
    if (this.player) {
      try { this.player.release().catch(()=>{}) } catch (_) {}
    }
    this.player = undefined
    if (this.file) this.close(this.file)
    this.file = ''
  }
  set(name: string, effects: boolean): void {
    if (!effects) this.stopVoice()
    this.effects = effects
    if (this.disposed || name === this.target) return
    this.target = name
    this.version++
    this.detach()
    if (name !== '') this.begin(name, this.version)
  }
  private async begin(name: string, token: number): Promise<void> {
    const fail = (): void => {
      if (token === this.version) {
        hilog.warn(0x0000, 'Windowlight', 'Score unavailable %{public}s', name)
        this.target = ''
        this.version++
        this.detach()
      }
    }
    try {
      const a = await media.createAVPlayer()
      if (token !== this.version) { a.release().catch(()=>{}); return }
      this.player = a
      this.file = 'sound/' + name + '.mp3'
      const data = this.context.resourceManager.getRawFdSync(this.file)
      a.on('error', fail)
      a.on('stateChange',(s:media.AVPlayerState)=>{
        if (token !== this.version) return
        try {
          if (s === 'initialized') a.prepare().catch(fail)
          if (s === 'prepared') {
            a.loop = true
            a.setVolume(0.01)
            a.play().catch(fail)
          }
          if (s === 'playing') {
            hilog.info(0x0000, 'Windowlight', 'Playing %{public}s', name)
            let j = 0
            clearInterval(this.fadeTimer)
            this.fadeTimer = setInterval(()=>{
              if (token !== this.version) return
              j++
              try { a.setVolume(Math.min(1,j/12)*musicGain(name)) } catch (_) {}
              if (j >= 12) clearInterval(this.fadeTimer)
            },50)
          }
        } catch (_) { fail() }
      })
      a.fdSrc = {fd:data.fd,offset:data.offset,length:data.length}
    } catch (_) { fail() }
  }
  dispose(): void {
    this.disposed = true
    this.effects = false
    this.version++
    this.detach()
    if (this.pool) this.pool.release().catch(()=>{})
    this.paths.forEach((path:string)=>{ this.close(path) })
    this.paths = []
  }
}
