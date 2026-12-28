// Windowlight scaffold / A / temporary integration interface
import { Layer, LayerType } from '../view/Layout'

@Component
export struct InkLayer {
  l: Layer = new Layer(LayerType.Rect,0,0,0,0)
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
    } else if (this.l.kind===LayerType.Rect) {
      Column(){}.width(this.l.w).height(this.l.h).backgroundColor(this.l.ink)
        .border({color:this.l.stroke,width:this.l.border,radius:this.l.radius})
    }
  }
  build() {
    Stack(){ this.content() }.width(this.l.w).height(this.l.h)
      .position({x:this.l.x,y:this.l.y}).opacity(this.l.opacity)
      .rotate({angle:this.l.kind===LayerType.Rect?this.l.rotate:0}).hitTestBehavior(HitTestMode.None)
  }
}

@Component
export struct TouchArea {
  l: Layer = new Layer(LayerType.Target,0,0,0,0)
  runAction: (name:string)=>void = (name:string):void => {}
  build() {
    Button({type:ButtonType.Normal}){}.width(this.l.w).height(this.l.h)
      .position({x:this.l.x,y:this.l.y}).backgroundColor('#01000000')
      .id('action-'+this.l.action).accessibilityText(this.l.text)
      .onClick(()=>{this.runAction(this.l.action)})
  }
}
