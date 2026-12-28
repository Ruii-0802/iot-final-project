'use strict'
const use=require('../tools/shared.cjs').load()
const {S,part,cutMs,ending}=use('game/Story')
const {Session}=use('game/Session')
const {draw}=use('view/Director')
const {LayerType}=use('view/Layout')
const {messages}=use('game/Script')
const assert=require('node:assert/strict')
const fs=require('node:fs')
function nextKey(r,first){
  const p=r.stage,d=r.draft
  switch(p){
    case S.Threshold:case S.Portrait:case S.Reader:case S.Missing:case S.Spell:return 'a'
    case S.Paper:case S.Ticket:case S.Question:return 'b'
    case S.Notebook:case S.Align:case S.Recipient:return 'c'
    case S.Parallel:return r.bits===0?'a':r.bits===1?'b':'n'
    case S.Byline:return r.bits?'n':'a'
    case S.Street:return ['a','b','','c'][r.bits]||'n'
    case S.Route:return d===''?'a':d==='a'?'c':'n'
    case S.Why:return 'ade'[d.length]||'n'
    case S.Archive:return 'bc'[d.length]||'n'
    case S.Choice:return first
    case S.Key:return 'u'
    default:return cutMs(p)>0?'t':'n'
  }
}
function prepare(g){
  if([S.Spell,S.Comments,S.Whistle,S.Unsent].includes(g.run.stage)&&!g.beat)g.tick(3600)
  if(g.waiting())g.act('reveal')
}
function pathFor(v,first) {
  const g=new Session()
  g.book.instant=true;g.book.calm=true
  assert(g.act('books'));assert(g.act('vol'+v))
  const rows=[]
  while(g.run.stage!==S.End){
    const p=g.run.stage
    prepare(g)
    const key=nextKey(g.run,first)
    const b=draw(g),t=b.targets.find(q=>q.action===key)
    if(!t)throw Error('No action '+key+' in '+S[p]+' '+b.targets.map(a=>a.action))
    const dialogue=messages(g.run,p)
    const text=b.layers.filter(q=>q.kind===LayerType.Text).map(q=>q.text.replace(/\s+/g,'')).filter(s=>s.length>3)
    const str=text.sort((a,b)=>b.length-a.length)[0]||''
    rows.push({p:S[p],id:p,bits:g.run.bits,draft:g.run.draft,part:part(p),k:key,x:Math.round(t.x+t.w/2),y:Math.round(t.y+t.h/2),label:t.text,delay:cutMs(p),sample:str,chat:dialogue.length})
    const before=g.run.trace
    assert(g.act(key))
    assert.notEqual(g.run.trace,before,S[p]+' '+key+': '+g.notice)
    if(rows.length>90)throw Error('too long')
  }
  return {v,first,ending:ending(g.run),rows}
}
const configs=[[0,'a'],[1,'b'],[0,'b'],[1,'a']]
if(require.main===module){
  assert.equal(use('game/Story').ENDINGS.length,2)
  const all=configs.map(tuple=>pathFor(...tuple))
  if(process.argv[2])fs.writeFileSync(process.argv[2],JSON.stringify(all,null,1))
  console.log(all.map(a=>[a.v,a.first,a.ending,a.rows.length]))
}
module.exports={pathFor,configs,prepare,nextKey}
