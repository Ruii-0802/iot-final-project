// Small, editable deductions. The save contains the current marks only, never a history of trial and error.
export const CLUE = '爸爸说，听话就不会挨打。'
export const WARNING = '不要告诉他。'
export const HALF = '原来日记里说的‘他’……'
export const QUOTES: string[] = ['唐果在 20Y1 年休学，\n后来搬走了。','我好像知道她最后一年\n为什么会写错日期了。']
export const CALLERS: string[] = ['旺柴娘','小龙女','我老公纸片人']
export const ECHOES: string[] = ['她不还在准备考试吗？','为什么呀？','书都不念了，哪来的同桌？']
export const BEFORE: string[] = ['大家聊起是怎么进群的。','行楷发现几处“得”突然用对了。','有人发现林水仙没说过一句话。','有人说，得再读一遍最后一章。']
export const ANSWERS: string[] = ['那警长呢？她是怎么来的？','会不会是输入法自动改了字？','校长和别的配角也没台词呀。','嗯，我也回去看看。']
export const DETAIL: string[] = ['书包和蓝白校服','绿色行李箱','街尽头的钟楼']
export const DETAILS: string[] = ['校服和校报里的一样。背着书包的陈曦，在左边。','箱子在另一个女孩手里。她们这时还走在一起。','古城只有这一座钟楼。沿着这条街往前，就能看见它。']
// The diagram shares these positions with both input hosts. Node 0 is always the start.
export const SPOTS: string[] = ['下车处','梧桐路口','老钟楼','水晶宫','旧书店','西车站','东桥头']
export const SPOT_X: number[] = [258,258,258,100,416,100,416]
export const SPOT_Y: number[] = [299,199,99,199,199,299,299]
export const LANES: string[] = ['0a','ab','ac','ad','0e','0f','ce','df']
export function pinCode(i: number): string {return '0abcdef'.charAt(i)}
export function linked(a: string,b: string): boolean {
  return LANES.includes(a+b) || LANES.includes(b+a)
}
export function roadTip(route: string): string {
  if (!route) return '从下车处出发。照片里，钟楼在正前方。'
  if (route[0] !== 'a') return '她们先直走，没在下车的地方拐弯。点下车处可以退回。'
  if (route.length === 1) return '再看看她们在第一个路口转向了哪边。'
  if (route[1] !== 'c') return '日记写着往左拐。回到梧桐路口，再走一遍。'
  if (route.length > 2) return '走过头了。窗边放着蛋糕的地方才是终点。'
  return ''
}
export function quoteAt(draft: string,index: number): number {
  for (let i=0;i<draft.length;i++) {
    const k='abcdef'.indexOf(draft[i])
    if (Math.floor(k/2) === index) return k % 2
  }
  return -1
}
export function quoteEdit(draft: string,key: string): string {
  let result = ''
  const k='abcdef'.indexOf(key)
  for (let i=0;i<3;i++) {
    let selected=quoteAt(draft,i)
    if (i===Math.floor(k/2)) selected=selected===k%2 ? -1 : k%2
    if (selected>=0) result+='abcdef'.charAt(i*2+selected)
  }
  return result
}
export function quoteTip(draft: string): string {
  if (draft.length<3) return '还有回话没接上。每条回话选甲或乙。'
  if (quoteAt(draft,0)!==0 || quoteAt(draft,2)!==0) return '考试、同桌，都在质疑哪件事？'
  if (quoteAt(draft,1)!==1) return '留意“为什么呀？”上方残留的引文。'
  return ''
}
export function markEdit(draft: string,key: string): string {
  let out=''
  for (let i=0;i<4;i++) {
    const c='abcd'.charAt(i)
    if ((c===key)!==draft.includes(c)) out+=c
  }
  return out
}
