// Windowlight scaffold / C / temporary integration interface
import { Session } from '../game/Session'
import { TITLES } from '../game/Story'
import { hint,notes } from '../game/Script'
import { Frame,H,GOLD,MILK,SOFT,CELL,BRUSH,FADE } from './Layout'
export function title(b:Frame,g:Session):void {
  b.base='hero'
  b.shade(0,0,613,H,'#F0081A27',FADE,90)
  b.pic('@crest',58,53,64,26)
  b.text(136,49,332,34,'联调预览    /    本地试读',15,GOLD,CELL)
  b.text(50,87,460,102,'桥头楼上',71,MILK,BRUSH)
  b.pic('@ribbon',57,179,330,30)
  b.text(59,214,492,35,'手动翻页，暂不保存进度。',16,SOFT,CELL)
  b.button('start','开始试读',57,269,166,44,true,true)
  b.button('books','切换篇目',235,269,139,44)
  b.text(59,331,610,28,'接入丙模块后启用声音、自动切镜和存档。',13,SOFT,CELL)
}
export function complete(b:Frame,g:Session):void {
  b.base='lookup'
  b.shade(0,0,700,H,'#F2081925',FADE,90)
  b.text(52,98,530,65,TITLES[g.run.volume],36,GOLD,CELL)
  b.button('home','回到书封',52,235,169,43,true)
}
export function overlay(b:Frame,g:Session):void {
  const k=g.panel
  if(k){
    b.overlay()
    b.box(162,52,496,280,'#FC15303F',8,'#ACDCBC8B')
    b.small('close','close','关闭',602,69)
    if(k==='books'){
      b.text(201,78,369,46,'选择篇目',23,GOLD,CELL)
      b.button('vol0',TITLES[0],201,146,414,53,true)
      b.button('vol1',TITLES[1],201,222,414,53)
    } else if(k==='pause'){
      b.text(201,78,369,46,'已暂停',23,GOLD,CELL)
      b.text(201,143,395,57,'联调试读暂不存档，回到书封后可重新开始。',16,SOFT,CELL)
      b.button('home','回到书封',201,241,180,46)
      b.button('close','继续阅读',400,241,215,46,true)
    } else {
      const records=notes(g.run)
      const note=records.length>0?records[records.length-1].title:'暂时没有记录。'
      b.text(201,80,372,44,k==='help'?'提示':k==='notes'?'最新手记':'声音',22,GOLD,CELL)
      b.text(201,137,412,84,k==='help'?hint(g.run):k==='notes'?note:'声音功能将在丙模块接入后启用。',16,MILK,CELL,0,26)
      b.button('close','返回',201,245,414,43,true)
    }
  }
  if(g.notice) {
    b.box(152,9,493,40,'#FE77392B',5)
    b.center(152,9,493,40,g.notice,14,MILK,CELL)
  }
}
