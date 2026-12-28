'use strict'
// Check the exact order in which facts first become readable in play, in the notebook
// and in the read-back log. Also visit all four chapter bookmarks in every branch.
const assert=require('node:assert/strict'),path=require('node:path'),fs=require('node:fs')
const {root,load}=require('../tools/shared.cjs')
const use=load(),{Session}=use('game/Session')
const {notes,logPages,messages}=use('game/Script')
const {S,ending}=use('game/Story')
const {draw}=use('view/Director'),{LayerType}=use('view/Layout')
const {decode,encode}=use('game/Save')
const {pathFor,configs,prepare}=require('./routes.cjs')
const facts=[
  ['划痕','听话就不会挨打','Scar'],
  ['父亲落款','陈文逸','Byline'],
  ['工作室','陈文逸工作室','Byline'],
  ['旧纸条','不要告诉他','Margin'],
  ['未读留言','我等你到日落','Ponds'],
  ['回家要求','跟我回去','Danger'],
  ['第二次追问','你把她藏哪儿了','Facing'],
  ['草稿','原来日记里说的','Unsent']
]
const visible=g=>draw(g).layers.filter(l=>l.kind===LayerType.Text).map(l=>l.text).join(' ').replace(/\s+/g,'')
const first={}
let bookmarks=0,saves=0
for(const [v,reply] of configs) {
  const name=String(v+1)+reply,run=pathFor(v,reply),g=new Session()
  g.book.instant=g.book.calm=true
  g.act('books');g.act('vol'+v)
  const found={}
  function observe(){
    const r=g.run
    const notesText=notes(r,g.waiting()).map(m=>m.body).join(' ')
    const sent=logPages(r,g.waiting()).flatMap(q=>messages(r,q)).map(l=>l.text).join(' ')
    const all=(visible(g)+' '+notesText+' '+sent).replace(/\s+/g,'')
    if(r.stage<S.Byline||r.stage===S.Byline&&!r.bits)assert(!all.includes('陈文逸'))
    assert(!sent.includes('原来日记里说的'))
    assert(!all.includes('施暴者'))
    for(const [id,part,want] of facts) {
      if(!found[id]&&all.includes(part)){
        assert.equal(S[r.stage],want,id+' revealed in '+S[r.stage])
        found[id]=want
      }
    }
  }
  for(const row of run.rows){
    assert.equal(S[g.run.stage],row.p)
    prepare(g)
    observe()
    assert(g.act(row.k))
    const saved=decode(encode(g.book))
    assert(saved)
    assert.deepEqual(saved.file(v),g.run)
    saves++
  }
  assert.equal(ending(g.run),v)
  assert.equal(Object.keys(found).length,facts.length)
  first[name]=found
  for(const [key,to] of [['group',S.Joined],['street',S.Street],['mystery',S.Question],['reply',S.Choice]]){
    const copy=new Session(decode(encode(g.book)))
    const go=k=>assert(copy.act(k),k)
    go('start');go('forks');go(key)
    assert.equal(copy.panel,'redo')
    go('yes')
    assert.equal(copy.run.stage,to)
    assert.equal(copy.book.unlocked(),1)
    const body=notes(copy.run,copy.waiting()).map(x=>x.title+' '+x.body).join('')
    if(to<S.Ponds) assert(!body.includes('我等你到日落'))
    if(to<S.Unsent) assert(!body.includes('你把她藏哪儿了'))
    if(to<S.Byline) assert(!body.includes('陈文逸'))
    assert(!body.includes('我的第一句话'))
    assert.equal(copy.run.reply,0)
    assert(decode(encode(copy.book)))
    bookmarks++
  }
}
const detail={paths:configs.length,factsPerPath:facts.length,restoredTurns:saves,chapterResets:bookmarks,appearance:first}
console.log('Continuity verified',saves,'turns,',bookmarks,'bookmarks,',facts.length*configs.length,'first appearances')
if(process.argv.includes('--report'))fs.writeFileSync(path.join(root,'docs/verification/continuity.json'),JSON.stringify(detail,null,2)+'\n')
