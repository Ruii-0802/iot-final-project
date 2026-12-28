'use strict'
// Collapse equivalent investigation drafts (e.g. binding the last reply first).
// Enumerate both directions of each editable puzzle. Verify that every reachable
// position still has a path to the intended ending, including after undo/reset.
const assert=require('node:assert/strict')
const fs=require('node:fs'),path=require('node:path')
const {load,main,root}=require('../tools/shared.cjs')
const use=load()
const {Run,S,step,ending,replay}=use('game/Story')
const {Session,firstBeat}=use('game/Session')
const {Library,decode,encode}=use('game/Save')
const {draw}=use('view/Director')
const {media,LayerType,W,H}=use('view/Layout')
const keys=[...'0abcdefntuzx']
const accepted=r=>keys.filter(k=>step(r,k).ok)
const signature=r=>[r.volume,r.stage,r.bits,r.draft,r.reply].join('/')
function explore(r,count,list){
  const queue=[r],seen=new Set([signature(r)]),parents=new Map(),good=new Set(),finish=[]
  const pieces=new Set()
  for(let i=0;i<queue.length;i++){
    const cur=queue[i],id=signature(cur)
    const tags=accepted(cur)
    count.nodes++
    count.edges=(count.edges||0)+tags.length
    pieces.add(S[cur.stage])
    if(!tags.length){
      assert.equal(cur.stage,S.End,'dead end '+S[cur.stage])
      assert.equal(cur.volume,ending(cur))
      list.push(cur);finish.push(id);good.add(id)
    }
    assert(cur.trace.length<100)
    const b=new Library();b.storeRun(cur)
    assert.deepEqual({...decode(encode(b)).file(r.volume)},{...cur})
    const session=new Session(b)
    session.home=false;b.instant=true;b.calm=true
    session.beat=firstBeat(cur,true)||1
    const frame=draw(session)
    for (const btn of frame.targets) {
      assert(btn.x>=0&&btn.y>=0&&btn.w>0&&btn.h>0&&btn.x+btn.w<=W&&btn.y+btn.h<=H,btn.text)
    }
    for(const key of tags){
      const target=frame.targets.find(t=>t.action===key)
      assert(target, S[cur.stage]+' missing input '+key+' '+cur.draft)
      const to=step(cur,key).run,tid=signature(to)
      assert.deepEqual(replay(to.volume,to.trace),to)
      if(!parents.has(tid))parents.set(tid,new Set())
      parents.get(tid).add(id)
      if(!seen.has(tid)) {queue.push(to);seen.add(tid)}
    }
    const art=frame.layers.filter(l=>l.kind===LayerType.Image).map(l=>l.asset)
    art.push(media(frame.base))
    for(const f of new Set(art))assert.ok(fs.existsSync(path.join(main,'resources/rawfile',f)),f)
  }
  for(let i=0;i<finish.length;i++){
    for(const p of parents.get(finish[i])||[]){
      if(!good.has(p)){good.add(p);finish.push(p)}
    }
  }
  assert.equal(good.size,seen.size,'reachable position without a solution')
  return pieces
}
function check(){
  const all=[],count={nodes:0,edges:0},pages=new Set()
  for(let v=0;v<2;v++)for(const label of explore(new Run(v),count,all))pages.add(label)
  const outcomes=new Set(all.map(r=>[r.volume,r.reply,ending(r)].join('/')))
  assert.equal(outcomes.size,4)
  assert.equal(pages.size,S.End+1)
  const book=new Library()
  all.forEach(r=>book.storeRun(r))
  assert.equal(book.unlocked(),2)
  assert.deepEqual(decode(encode(book)),book)
  const stats={reachableStates:count.nodes,allowedTransitions:count.edges,deadEnds:0,distinctBranches:[...outcomes],scenes:pages.size,endings:book.unlocked(),twoVolumeSaveBytes:Buffer.byteLength(encode(book))}
  console.log(JSON.stringify(stats))
  if(process.argv.includes('--report'))fs.writeFileSync(path.join(root,'docs/verification/paths.json'),JSON.stringify(stats,null,2)+'\n')
  return stats
}
if(require.main===module) check()
module.exports={accepted,check,explore}
