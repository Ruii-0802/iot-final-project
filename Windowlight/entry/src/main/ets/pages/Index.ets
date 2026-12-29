import { common } from '@kit.AbilityKit'
import { hilog } from '@kit.PerformanceAnalysisKit'
import { Session } from '../game/Session'
import { Journal } from '../game/Save'
import { S,Cue } from '../game/Story'
import { Local } from '../services/Local'
import { Mix } from '../services/Mix'
import { W, H, BRUSH, PRINT, NIGHT, Layer, Frame, media } from '../view/Layout'
import { draw } from '../view/Director'
import { InkLayer, TouchArea } from './Canvas'

@Entry
@Component
struct Index {
  @StorageLink('bridgeActive') @Watch('onActive') active: boolean = true
  @State scene: Frame = new Frame(false)
  @State widthVp: number = W
  @State heightVp: number = H
  @State fade: number = 0
  @State zoom: number = 1
  @State rise: number = 0
  @State linking: boolean = false
  @State glass: boolean = false
  @State anchorX: number = 0
  @State anchorY: number = 0
  private bindingRow: number = -1
  @State fingerX: number = 0
  @State fingerY: number = 0
  private game: Session = new Session()
  private journal?: Journal
  private mix?: Mix
  private timer: number = -1
  private transitionTimer: number = -1
  private now: number = 0
  private lastInput: number = 0
  private gone: boolean = false
  private previous: number = 0
  private visibleCut: number = -1
  private measuring: boolean = false
  private context(): common.UIAbilityContext {
    return this.getUIContext().getHostContext() as common.UIAbilityContext
  }
  private connect(): Journal {
    return new Journal(new Local(this.context()),(broken:boolean)=>{
      if (!this.gone && this.game.bad!==broken) {
        this.game.bad=broken
        this.scene=draw(this.game)
      }
    })
  }
  aboutToAppear(): void {
    this.gone=false
    this.measuring=this.context().abilityInfo.bundleName==='com.qiaotou.lanterncheck'
    try {
      const f=this.getUIContext().getFont()
      f.registerFont({familyName:BRUSH,familySrc:$rawfile('fonts/brush.ttf')})
      f.registerFont({familyName:PRINT,familySrc:$rawfile('fonts/serif.ttf')})
    } catch (_) {}
    try {
      this.journal=this.connect()
      const old=this.journal.load()
      this.game=new Session(old.book)
      if (old.tip) this.game.toast(old.tip)
    } catch (_) { this.game.bad=true }
    this.mix=new Mix(this.context())
    this.refresh()
    this.now=Date.now()
    this.timer=setInterval(()=>{
      const current=Date.now()
      if (this.active && !this.gone && this.game.tick(Math.min(420,current-this.now))) this.refresh()
      this.now=current
    },84)
  }
  aboutToDisappear(): void {
    this.gone=true
    clearInterval(this.timer)
    clearTimeout(this.transitionTimer)
    this.mix?.dispose()
  }
  private onActive(): void {
    this.now=Date.now()
    if (!this.active && !this.game.home && !this.game.panel) {
      this.glass=false
      this.linking=false
      this.game.act('pause')
      this.scene=draw(this.game)
    }
    this.adjust()
  }
  private adjust(): void {
    const muted=!this.active || this.game.panel==='pause'
    this.mix?.set(muted?'':this.game.track(),!muted && this.game.book.effects)
  }
  private reveal(newShot: boolean, move: string): void {
    if (this.scene.calm || this.game.panel) {
      clearTimeout(this.transitionTimer)
      this.fade=0
      this.zoom=1
      this.rise=0
      return
    }
    if (!newShot && move!=='pull') return
    clearTimeout(this.transitionTimer)
    if (newShot) {
      this.fade=this.game.home ? .36 : .26
      this.zoom=move==='look'?1.26:1
      this.rise=move==='look'?-39:0
    }
    this.transitionTimer=setTimeout(()=>{
      if (this.gone) return
      this.getUIContext().animateTo({duration:move==='look'?750:move==='pull'?720:255,curve:Curve.EaseOut},()=>{
        this.fade=move==='pull' ? .74 : 0
        this.zoom=move==='pull' ? .58 : 1
        this.rise=0
      })
    },28)
  }
  private refresh(): void {
    const newShot=this.visibleCut!==this.game.cut
    this.visibleCut=this.game.cut
    const move=this.scene.motion
    const next=draw(this.game)
    if (newShot || (this.game.panel && this.game.panel!=='notes')) this.mix?.stopVoice()
    this.linking=false
    this.glass=false
    this.scene=next
    this.adjust()
    if (this.game.cue!==Cue.None) this.mix?.cue(this.game.cue)
    // Only the isolated course-test bundle emits timing markers, never dialogue or user data.
    if (this.measuring) {
      const marker=Date.now()+'|'+this.game.run.stage+'|'+this.game.beat+'|'+this.game.cue+'|'+
        (this.game.panel==='pause'?'':this.game.track())+'|'+this.game.cut+'|'+this.game.panel
      hilog.info(0x0000,'WindowCue','%{public}s',marker)
    }
    if (this.previous!==this.game.revision) {
      this.previous=this.game.revision
      this.journal?.store(this.game.book)
    }
    this.reveal(newShot,move===next.motion && !newShot ? '' : next.motion)
  }
  private input(k: string): void {
    const t=Date.now()
    if (this.gone || !this.active || t-this.lastInput<110) return
    this.lastInput=t
    if (k==='retry' && !this.journal) {
      try { this.journal=this.connect();this.journal.load() } catch (_) { this.game.bad=true }
    }
    if (this.game.act(k)) this.refresh()
  }
  private threadInput(e: TouchEvent): void {
    const mode=this.scene.drag
    if (!['thread','bind','glass'].includes(mode)) return
    if (e.type===TouchType.Cancel || e.touches.length>1) { this.linking=false; this.glass=false; return }
    const pt=e.type===TouchType.Up ? e.changedTouches[0] : e.touches[0]
    if (!pt) return
    if (e.type===TouchType.Down) {
      this.bindingRow=this.scene.binding(pt.x,pt.y)
      this.linking=(mode==='thread' && this.scene.silk.starts(pt.x,pt.y)) || this.bindingRow>=0
      this.glass=this.scene.photo(pt.x,pt.y)
      this.anchorX=this.bindingRow>=0 ? 437 : this.scene.silk.x
      this.anchorY=this.bindingRow>=0 ? 124+78*this.bindingRow : this.scene.silk.y
    }
    if (!this.linking && !this.glass) return
    this.fingerX=pt.x
    this.fingerY=pt.y
    if (e.type===TouchType.Up) {
      const choice=this.glass ? this.scene.detail(pt.x,pt.y) : this.scene.pair(pt.x,pt.y,this.bindingRow)
      this.linking=false
      this.glass=false
      if (choice) this.input(choice)
    }
  }
  @Builder lens() {
    Stack({alignContent:Alignment.TopStart}) {
      Image($rawfile('street.webp')).width(964).height(542).objectFit(ImageFit.Cover)
        .position({x:57-(this.fingerX-34)*2,y:57-(this.fingerY-71)*2})
        .syncLoad(true).hitTestBehavior(HitTestMode.None)
      Circle().width(110).height(110).fill('#00000000').stroke('#FFEAC1').strokeWidth(3)
        .position({x:2,y:2}).hitTestBehavior(HitTestMode.None)
      Circle().width(14).height(14).fill('#29F1AF67').stroke('#FFF6DF').strokeWidth(1.5)
        .position({x:50,y:50}).hitTestBehavior(HitTestMode.None)
    }.width(114).height(114).backgroundColor('#172633').borderRadius(57).clip(true)
      .position({x:this.fingerX>295 ? this.fingerX-151 : this.fingerX+38,
        y:Math.min(255,Math.max(48,this.fingerY-87))}).hitTestBehavior(HitTestMode.None)
    Circle().width(26).height(26).stroke('#FFF6DF').strokeWidth(1.5).fill('#36943C2E')
      .position({x:this.fingerX-13,y:this.fingerY-13}).hitTestBehavior(HitTestMode.None)
  }
  onBackPress(): boolean {
    if (!this.game.back()) return false
    this.refresh()
    return true
  }
  private factor(): number {
    return Math.min(this.widthVp/W,this.heightVp/H)
  }
  @Builder stage() {
    Stack({alignContent:Alignment.TopStart}) {
      Image($rawfile(media(this.scene.base))).width(W).height(H)
        .objectFit(ImageFit.Cover).draggable(false).syncLoad(true).hitTestBehavior(HitTestMode.None)
      ForEach(this.scene.layers,(v:Layer)=>{
        InkLayer({l:v})
      },(v:Layer)=>v.id)
      if (this.glass && this.scene.photo(this.fingerX,this.fingerY)) { this.lens() }
      if (this.linking && (this.scene.drag==='thread' || this.scene.drag==='bind')) {
        Line().width(W).height(H).startPoint([this.anchorX,this.anchorY])
          .endPoint([this.fingerX,this.fingerY]).stroke('#FF8269').strokeWidth(2.4)
          .hitTestBehavior(HitTestMode.None)
        Circle().width(17).height(17).stroke('#FFE9BB').strokeWidth(1.5).fill('#CE563A')
          .position({x:this.fingerX-8.5,y:this.fingerY-8.5}).hitTestBehavior(HitTestMode.None)
      }
      ForEach(this.scene.targets,(v:Layer)=>{
        TouchArea({l:v,runAction:(name:string)=>{this.input(name)}})
      },(v:Layer)=>v.id+'-'+v.text)
    }.width(W).height(H).clip(true).scale({x:this.zoom,y:this.zoom}).translate({y:this.rise})
      .onTouch((ev:TouchEvent)=>{this.threadInput(ev)})
      .parallelGesture(PanGesture({direction:PanDirection.Vertical,distance:12})
        .onActionEnd((ev:GestureEvent)=>{
          if (this.scene.drag==='up' && ev.offsetY< -28) this.input('u')
        }))
  }
  build() {
    Stack() {
      if (Math.abs(this.widthVp/this.heightVp-W/H)>.04) {
        Image($rawfile(media(this.scene.base))).objectFit(ImageFit.Cover)
          .width('100%').height('100%').opacity(.16).draggable(false)
      }
      Stack() {
        this.stage()
        Column(){}.width(W).height(H).backgroundColor(NIGHT).opacity(this.fade)
          .hitTestBehavior(HitTestMode.None)
      }.width(W).height(H).clip(true).scale({x:this.factor(),y:this.factor()})
    }.width('100%').height('100%').clip(true).backgroundColor(NIGHT)
      .onAreaChange((before:Area,after:Area)=>{this.widthVp=Number(after.width);this.heightVp=Number(after.height)})
  }
}
