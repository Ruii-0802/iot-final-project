// Dimensions are logical vp at 820 x 380. The host fits this canvas inside the safe area.
export const W: number = 820
export const H: number = 380
export const INK: string = '#132632'
export const NIGHT: string = '#0C1B27'
export const TEAL: string = '#B3DAD5'
export const OLD: string = '#EDDBB7'
export const GOLD: string = '#F3CE91'
export const MILK: string = '#FFF4DE'
export const SOFT: string = '#C0CFD2'
export const PALE: string = '#EFE5CC'
export const RUST: string = '#943C2E'
export const RED: string = '#E28770'
export const CLEAR: string = '#00000000'
export const FADE: string = '#00061420'
export const BRUSH: string = 'BridgeBrush'
export const PRINT: string = 'BridgeSerif'
export const CELL: string = 'HarmonyOS Sans SC'
export function media(name: string): string {
  if (name.startsWith('@')) return 'ink/'+name.slice(1)+'.svg'
  return name+'.webp'
}
export enum LayerType { Rect, Text, Image, Shade, Target, Rain }
export class Layer {
  kind: LayerType
  x: number
  y: number
  w: number
  h: number
  ink: string = CLEAR
  stroke: string = CLEAR
  border: number = 0
  radius: number = 0
  opacity: number = 1
  rotate: number = 0
  face: string = PRINT
  size: number = 15
  align: number = 0
  line: number = 22
  text: string = ''
  asset: string = ''
  action: string = ''
  motion: string = ''
  id: string = ''
  constructor(kind: LayerType, x: number, y: number, w: number, h: number) {
    this.kind = kind
    this.x=x
    this.y=y
    this.w=w
    this.h=h
  }
}
export class Thread {
  x: number = 0
  y: number = 0
  x0: number = 0
  y0: number = 0
  x1: number = 0
  y1: number = 0
  starts(x: number,y: number): boolean {
    return x>=this.x0 && x<=this.x1 && y>=this.y0 && y<=this.y1
  }
}
export class Frame {
  layers: Layer[] = []
  targets: Layer[] = []
  base: string = 'hero'
  motion: string = ''
  calm: boolean = false
  drag: string = ''
  silk: Thread = new Thread()
  constructor(calm: boolean) {
    this.calm = calm
  }
  private put(l: Layer): Layer {
    l.id = this.layers.length.toString() + '-' + l.kind + '-' + l.text + l.asset
    this.layers.push(l)
    return l
  }
  box(x: number,y: number,w: number,h: number,fill: string,rad: number = 0,edge: string = CLEAR,width: number = .8): Layer {
    const l = new Layer(LayerType.Rect,x,y,w,h)
    l.ink=fill
    l.radius=rad
    l.stroke=edge
    l.border=edge === CLEAR ? 0 : width
    return this.put(l)
  }
  text(x: number,y: number,w: number,h: number,s: string,size: number = 15,ink: string = MILK,
    face: string = PRINT,align: number = 0,line: number = 0): Layer {
    const l=new Layer(LayerType.Text,x,y,w,h)
    l.size=size
    l.ink=ink
    l.face=face
    l.text=s
    l.align=align
    l.line=line || Math.min(h,Math.ceil(size*1.53))
    return this.put(l)
  }
  center(x: number,y: number,w: number,h: number,s: string,size: number = 15,ink: string = MILK,
    face: string = PRINT,line: number = 0): Layer {
    return this.text(x,y,w,h,s,size,ink,face,1,line)
  }
  pic(name: string,x: number,y: number,w: number,h: number,rad: number = 0,op: number = 1): Layer {
    const l=new Layer(LayerType.Image,x,y,w,h)
    l.asset=media(name)
    l.radius=rad
    l.opacity=op
    return this.put(l)
  }
  icon(name: string,x: number,y: number,w: number = 19): Layer {
    return this.pic('@'+name,x,y,w,w)
  }
  shade(x: number,y: number,w: number,h: number,from: string,to: string,angle: number = 180): Layer {
    const l=new Layer(LayerType.Shade,x,y,w,h)
    l.ink=from
    l.stroke=to
    l.rotate=angle
    return this.put(l)
  }
  veil(color: string): void {
    this.box(0,0,W,H,color)
  }
  rain(): void {
    if (!this.calm) this.put(new Layer(LayerType.Rain,0,0,W,H))
  }
  hit(action: string,label: string,x: number,y: number,w: number,h: number,rad: number = 4): void {
    const l=new Layer(LayerType.Target,x,y,w,h)
    l.radius=rad
    l.action=action
    l.text=label
    l.id=action+'-'+x+'-'+y+'-'+w+'-'+h
    this.targets.push(l)
  }
  line(x: number,y: number,u: number,v: number,w: number,ink: string): void {
    const length=Math.sqrt((u-x)*(u-x)+(v-y)*(v-y))
    const l=this.box((x+u-length)/2,(y+v-w)/2,length,w,ink,w/2)
    l.rotate=Math.atan2(v-y,u-x)*180/Math.PI
  }
  rule(x: number,y: number,w: number,ink: string = '#59D0B88F'): void {
    this.box(x,y,w,.8,ink)
  }
  button(action: string,s: string,x: number,y: number,w: number,h: number = 40,solid: boolean = false,arrow: boolean = false): void {
    this.box(x,y,w,h,solid ? '#F3DBA9' : '#E1132733',5,solid ? '#FBE8C3' : '#A9DAC298',.85)
    if (solid) this.box(x+3,y+3,w-6,h-6,CLEAR,3,'#66815932',.65)
    const icon = arrow ? 14 : 0
    this.center(x+1,y-.4,w-2-icon,h,s,15,solid ? INK : MILK,PRINT)
    if (arrow) this.icon(solid ? 'inext' : 'next',x+w-24,y+(h-15)/2,15)
    this.hit(action,s,x,y,w,h,5)
  }
  next(label: string = '继续',action: string = 'n',wide: number = 120): void {
    this.button(action,label,788-wide,319,wide,41,true,true)
  }
  small(action: string,name: string,label: string,x: number,y: number,marked: boolean = false): void {
    this.box(x+3,y+3,34,34,marked ? '#ED703E32' : '#D00B1E2B',17,'#75D8C6A2',.75)
    this.icon(name,x+10.5,y+10.5,19)
    this.hit(action,label,x,y,40,40,20)
  }
  thread(x: number,y: number,areaX: number,areaY: number,areaW: number,areaH: number): void {
    this.drag='thread'
    this.silk.x=x
    this.silk.y=y
    this.silk.x0=areaX
    this.silk.y0=areaY
    this.silk.x1=areaX+areaW
    this.silk.y1=areaY+areaH
    this.box(x-9,y-9,18,18,'#AC4638',9,'#FFE7C6',1.2)
    this.box(x-3,y-3,6,6,'#FFDBAB',3)
    this.box(x-12,y-12,24,24,CLEAR,12,'#FFF3D7',.9).motion='pulse'
  }
  binding(x: number,y: number): number {
    if (this.drag!=='bind' || x<408 || x>659 || y<87 || y>=315) return -1
    return Math.min(2,Math.floor((y-87)/78))
  }
  photo(x: number,y: number): boolean {
    return this.drag==='glass' && x>=34 && y>=71 && x<516 && y<342
  }
  detail(x: number,y: number): string {
    if (!this.photo(x,y)) return ''
    for (let k=0;k<this.targets.length;k++) {
      const t=this.targets[k]
      if (['a','b','c','look0','look1','look2'].includes(t.action) &&
        x>=t.x && x<=t.x+t.w && y>=t.y && y<=t.y+t.h) return t.action
    }
    return 'x'
  }
  pair(x: number,y: number,row: number=-1): string {
    if (this.drag==='bind') {
      if (row<0 || row>2 || x<32 || x>345 || y<80 || y>297) return ''
      return 'abcdef'.charAt(2*row+(y>187 ? 1 : 0))
    }
    if (this.drag!=='thread') return ''
    for (let k=0;k<this.targets.length;k++) {
      const t=this.targets[k]
      if ((t.action==='a'||t.action==='b'||t.action==='c') &&
        x>=t.x-4 && y>=t.y-5 && x<t.x+t.w+4 && y<t.y+t.h+5) return t.action
    }
    return ''
  }
  pulse(x: number,y: number): void {
    this.box(x-15,y-15,30,30,'#4822140B',15,'#CFFDE0A8',1.1).motion='pulse'
    this.box(x-7,y-7,14,14,'#98221712',7,'#FFF3CF',1)
    this.box(x-3,y-3,6,6,'#FFF4CF',3)
  }
  badge(x: number,y: number,n: string,red: boolean = true): void {
    this.box(x,y,23,24,red ? '#AC4836' : '#2C515B',3,'#B9F4D5A6',.8)
    this.center(x,y,23,24,n,16,MILK,BRUSH)
  }
  // Modal input is exclusive, including during a timed close-up.
  overlay(alpha: string = '#D208151F'): void {
    this.targets = []
    this.drag = ''
    this.veil(alpha)
  }
}
export function avatar(b: Frame,who: number,x: number,y: number,size: number): void {
  const colors: string[]=['#3D606C','#795044','#7E654B','#486977','#795663','#406357','#55597A','#69473B']
  b.box(x,y,size,size,colors[who],size/2,'#96FFEAD1',.75)
  if (who < 3) b.pic('face'+(who+1),x+.5,y+.5,size-1,size-1,(size-1)/2)
  else b.center(x,y,size,size,['龙','纸','柴','警','云','楷','大','我'][who],size*.55,MILK,BRUSH)
}
// Measure only for editorial line breaks. Native and browser renderers still use real fonts.
export function widthOf(s: string,size: number): number {
  let n=0
  for (let i=0;i<s.length;i++) n += s.charCodeAt(i)<128 ? .60 : 1
  return n*size
}
export function wrap(s: string,units: number): string[] {
  const lines: string[]=[]
  let cur=''
  let n=0
  for (let i=0;i<s.length;i++) {
    const c=s[i]
    const a=c.charCodeAt(0)<128 ? .60 : 1
    if (c==='\n') { lines.push(cur); cur=''; n=0; continue }
    if (n+a>units && cur.length>0 && !'，。！？”、…；：）'.includes(c)) {
      if ('“《（'.includes(cur[cur.length-1]) && cur.length>1) {
        lines.push(cur.slice(0,-1))
        cur=cur.slice(-1)
        n=1
      } else {
        lines.push(cur)
        cur=''
        n=0
      }
    }
    cur+=c
    n+=a
  }
  if (cur) lines.push(cur)
  return lines
}
