'use strict'
// Keep the visible controls, images and text in sync with the two readings.
const assert=require('node:assert/strict'), fs=require('node:fs'),path=require('node:path')
const {root,load,main}=require('../tools/shared.cjs')
const {createHash}=require('node:crypto')
const use=load(),{Run,step,S,ENDINGS,TITLES}=use('game/Story')
const {Session,firstBeat}=use('game/Session'),{Library}=use('game/Save')
const {draw}=use('view/Director'),{LayerType,media}=use('view/Layout')
const {accepted}=require('./paths.cjs')
const checksum=createHash('sha256')
const seen=new Set(),images=new Set(),queue=[new Run(),new Run(1)]
let samples=0
function audit(game) {
  const frame=draw(game)
  const data=JSON.stringify(frame)
  checksum.update(data)
  samples++
  const art=frame.layers.filter(l=>l.kind===LayerType.Image).map(l=>l.asset).concat([media(frame.base)])
  for (const f of art) {
    if(!images.has(f))assert(fs.existsSync(path.join(main,'resources/rawfile',f)),f)
    images.add(f)
  }
  return frame.targets.map(t=>t.action)
}
assert.deepEqual(ENDINGS,['断章','接住钥匙的人'])
assert.deepEqual(TITLES,ENDINGS)
const full=new Library()
for (let j=0;j<queue.length;j++) {
  const r=queue[j],id=[r.volume,r.stage,r.bits,r.draft,r.reply].join('/')
  if(seen.has(id))continue
  seen.add(id)
  for(const calm of [false,true]) {
    const b=new Library();b.storeRun(r);b.instant=b.calm=calm
    const g=new Session(b);g.home=false;g.beat=firstBeat(r,b.instant)
    audit(g)
    if(r.stage===S.End){full.storeRun(r);g.act('cross');audit(g)}
    else {
      g.act('help');audit(g)
      if(g.act('solution'))audit(g)
    }
  }
  for (const key of accepted(r))queue.push(step(r,key).run)
}
for(const book of [new Library(),full]){
  const g=new Session(book)
  audit(g)
  g.act('books')
  assert.deepEqual(audit(g).filter(k=>k.startsWith('vol')),['vol0','vol1'])
  g.act('close');g.act('collection')
  const ends=audit(g).filter(k=>k.startsWith('end'))
  if(book===full)assert.deepEqual(ends,['end0','end1'])
  else assert.equal(ends.length,0)
}
const detail={states:seen.size,renderedFrames:samples,referencedArt:images.size,frameDigest:checksum.digest('hex'),titles:TITLES}
console.log(JSON.stringify(detail))
if(process.argv.includes('--report'))fs.writeFileSync(path.join(root,'docs/verification/edition.json'),JSON.stringify(detail,null,2)+'\n')
