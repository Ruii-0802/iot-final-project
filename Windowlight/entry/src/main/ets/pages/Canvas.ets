import { Layer, LayerType, W, H, CLEAR, media } from '../view/Layout'

// The two copies tile exactly when their shared animation loops.
@Component
struct RainStreaks {
  @State dx: number = 0
  private ready: number = -1
  private drops: number[] = [0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25]
  aboutToAppear(): void {
    this.ready=setTimeout(()=>{
      this.getUIContext().animateTo({duration:1600,iterations:-1,curve:Curve.Linear},()=>{this.dx=1})
    },20)
  }
  aboutToDisappear(): void { clearTimeout(this.ready) }
  @Builder segment(offset: number) {
    ForEach(this.drops,(v:number)=>{
      Column(){}.width(v%3===0 ? .9 : .56).height(6+v*11%14).borderRadius(.5).rotate({angle:9})
        .backgroundColor(v%3===0 ? '#3EC6D6E0' : '#26D5E9F8')
        .position({x:((v*233+22)%899)+(offset===0 ? 0 : 63),y:offset+(v*137+17)%397})
        .hitTestBehavior(HitTestMode.None)
    },(v:number)=>offset+'-'+v)
  }
  build() {
    Stack({alignContent:Alignment.TopStart}) {
      this.segment(-397)
      this.segment(0)
    }.width(W).height(H).translate({x:-this.dx*63,y:this.dx*397}).hitTestBehavior(HitTestMode.None)
  }
}

@Component
export struct InkLayer {
  l: Layer = new Layer(LayerType.Rect,0,0,0,0)
  @State phase: number = 1
  private timer: number = -1
  private active: boolean = true
  aboutToAppear(): void {
    const m=this.l.motion
    if (m==='') return
    this.phase=0
    const ink=m.startsWith('ink')
    this.timer=setTimeout(()=>{
      if (!this.active) return
      this.getUIContext().animateTo({
        duration:m==='fall'?560:m==='message'?220:m==='soak'?430:m==='erase'?305:m==='pulse'?1550:ink?610:640,
        curve:m==='fall'?Curve.EaseIn:Curve.EaseOut,iterations:m==='pulse'?-1:1
      },()=>{this.phase=1})
    },ink ? 20+Number(m.slice(3))*82 : 22)
  }
  aboutToDisappear(): void {
    this.active=false
    clearTimeout(this.timer)
  }
  private alpha(): number {
    const m=this.l.motion
    if (m==='fall') return this.l.opacity
    if (m==='pulse' || m==='soak' || m==='erase') return 1-this.phase
    return this.l.opacity*this.phase
  }
  private stretch(): number {
    const m=this.l.motion
    if (m==='pulse') return 1+this.phase*.82
    if (m==='fall') return .28+.72*this.phase
    return 1
  }
  @Builder content() {
    if (this.l.kind===LayerType.Text) {
      Text(this.l.text)
        .fontFamily(this.l.face).fontSize(this.l.size+'vp').fontColor(this.l.ink)
        .textAlign(this.l.align===1?TextAlign.Center:this.l.align===2?TextAlign.End:TextAlign.Start)
        .lineHeight(this.l.line+'vp').fontWeight(FontWeight.Normal)
        .width(this.l.w).height(this.l.h)
        .hitTestBehavior(HitTestMode.None)
    } else if (this.l.kind===LayerType.Image) {
      Image($rawfile(this.l.asset)).objectFit(this.l.asset.startsWith('ink/')?ImageFit.Fill:ImageFit.Cover)
        .draggable(false).syncLoad(true).width(this.l.w).height(this.l.h).borderRadius(this.l.radius)
        .hitTestBehavior(HitTestMode.None)
    } else if (this.l.kind===LayerType.Shade) {
      Column(){}.width(this.l.w).height(this.l.h)
        .linearGradient({angle:this.l.rotate,colors:[[this.l.ink,0],[this.l.stroke,1]]})
        .hitTestBehavior(HitTestMode.None)
    } else if (this.l.kind===LayerType.Rain) {
      RainStreaks()
    } else {
      Column(){}.width(this.l.w).height(this.l.h).backgroundColor(this.l.ink)
        .border({color:this.l.stroke,width:this.l.border,radius:this.l.radius}).borderRadius(this.l.radius)
        .hitTestBehavior(HitTestMode.None)
    }
  }
  build() {
    Stack() {
      this.content()
    }.width(this.l.w).height(this.l.h)
      .opacity(this.alpha()).scale({x:this.stretch(),y:this.stretch()})
      .rotate({angle:this.l.motion==='fall' ? (this.phase-1)*294 : this.l.kind===LayerType.Rect ? this.l.rotate : 0})
      .translate({x:this.l.motion==='fall'?(1-this.phase)*154:this.l.motion==='erase'?-27*this.phase:0,
        y:this.l.motion==='fall'?(this.phase-1)*184:(this.l.motion==='pulse'||this.l.motion==='soak'||this.l.motion==='erase')?0:(1-this.phase)*8})
      .position({x:this.l.x,y:this.l.y}).hitTestBehavior(HitTestMode.None)
  }
}

@Component
export struct TouchArea {
  l: Layer = new Layer(LayerType.Target,0,0,0,0)
  runAction: (name: string)=>void = (name: string): void => {}
  @State down: boolean = false
  private dwell: number = -1
  aboutToDisappear(): void { clearTimeout(this.dwell) }
  build() {
    Button({type:ButtonType.Normal,stateEffect:false}){}
      .width(this.l.w).height(this.l.h).borderRadius(this.l.radius)
      .backgroundColor(this.down?'#34FFE6B4':'#01000000')
      .position({x:this.l.x,y:this.l.y})
      .id('action-'+this.l.action).accessibilityText(this.l.text)
      .onTouch((e:TouchEvent)=>{this.down=e.type===TouchType.Down || e.type===TouchType.Move})
      .onHover((inside:boolean)=>{
        clearTimeout(this.dwell)
        if (inside && this.l.text==='辨认划痕') {
          this.dwell=setTimeout(()=>{this.runAction(this.l.action)},760)
        }
      })
      .onClick(()=>{clearTimeout(this.dwell);this.runAction(this.l.action)})
  }
}
