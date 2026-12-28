// Windowlight scaffold / C / temporary integration interface
import { Session } from '../game/Session'
import { W,H,Layer,Frame,media,NIGHT } from '../view/Layout'
import { draw } from '../view/Director'
import { InkLayer,TouchArea } from './Canvas'
@Entry
@Component
struct Index {
  private game:Session=new Session()
  @State scene:Frame=new Frame(true)
  @State widthVp:number=W
  @State heightVp:number=H
  aboutToAppear():void {this.scene=draw(this.game)}
  private input(k:string):void {if(this.game.act(k)) this.scene=draw(this.game)}
  onBackPress():boolean {
    if(!this.game.back()) return false
    this.scene=draw(this.game)
    return true
  }
  private factor():number {return Math.min(this.widthVp/W,this.heightVp/H)}
  build() {
    Stack() {
      Stack({alignContent:Alignment.TopStart}) {
        Image($rawfile(media(this.scene.base))).width(W).height(H).objectFit(ImageFit.Cover)
          .syncLoad(true).draggable(false).hitTestBehavior(HitTestMode.None)
        ForEach(this.scene.layers,(v:Layer)=>{
          InkLayer({l:v})
        },(v:Layer)=>v.id)
        ForEach(this.scene.targets,(v:Layer)=>{
          TouchArea({l:v,runAction:(name:string)=>{this.input(name)}})
        },(v:Layer)=>v.id+'-'+v.text)
      }.width(W).height(H).clip(true).scale({x:this.factor(),y:this.factor()})
    }.width('100%').height('100%').clip(true).backgroundColor(NIGHT)
      .onAreaChange((before:Area,after:Area)=>{this.widthVp=Number(after.width);this.heightVp=Number(after.height)})
  }
}
