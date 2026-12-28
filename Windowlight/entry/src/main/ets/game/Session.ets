// Windowlight scaffold / C / temporary integration interface
import { Run, S, Cue, step } from './Story'
import { Library } from './Save'
import { messages } from './Script'
// Tap-through session for integration: instant text, manual cuts, no device IO.
export class Session {
  run:Run=new Run()
  home:boolean=true
  panel:string=''
  page:number=0
  memory:boolean=false
  book:Library
  notice:string=''
  cue:Cue=Cue.None
  bad:boolean=false
  cut:number=0
  revision:number=0
  elapsed:number=0
  beat:number=0
  constructor(book:Library=new Library()) {this.book=book}
  waiting():boolean {return false}
  toast(s:string):void {this.notice=s}
  tick(ms:number):boolean {return false}
  track():string {return ''}
  back():boolean {return this.panel?this.act('close'):this.home?false:this.act('pause')}
  private enter(r:Run):boolean {
    this.run=r
    this.panel=''
    this.home=false
    this.beat=messages(r,r.stage).length
    if ([S.Spell,S.Whistle,S.Comments,S.Unsent,S.Danger,S.Facing].includes(r.stage)) this.beat=1
    this.cut++
    return true
  }
  act(k:string):boolean {
    this.notice=''
    if(k==='home') {this.home=true;this.panel='';this.cut++;return true}
    if(k==='close') {this.panel='';return true}
    if(k==='start' || k==='vol0' || k==='vol1') {
      if(k!=='start') this.book.volume=k==='vol1'?1:0
      return this.enter(new Run(this.book.volume))
    }
    if(['books','pause','help','notes','listen'].includes(k)) {
      this.panel=k
      return true
    }
    if(this.home || this.panel) return false
    if(this.run.stage===S.Street && k.startsWith('look')) {
      this.beat=Number(k.slice(-1))+1
      return true
    }
    const result=step(this.run,k)
    if(result.ok) return this.enter(result.run)
    this.toast(result.tip)
    return true
  }
}
