'use strict'
// Node executes the same ArkTS source as the packaged game. Only device IO and elapsed time are mocked.
const {load,main,root}=require('../tools/shared.cjs')
const use=load(),fs=require('node:fs'),path=require('node:path')
const assert=require('node:assert/strict')
const {S,Cue,Run,step,replay,rewind,ending,cutMs}=use('game/Story')
const {Library,Journal,encode,decode}=use('game/Save')
const {Session}=use('game/Session')
const {draw}=use('view/Director')
const {messages,notes,PEOPLE,REPLIES,WISH}=use('game/Script')
const {media,LayerType}=use('view/Layout')
const {scoreFor,FX}=use('game/Audio')
const {accepted,explore}=require('./paths.cjs')
const {pathFor,configs}=require('./routes.cjs')
const results=[]
function confirm(type,id,scope,input,expect,got){
  results.push({id,type,scope,input,expected:expect,actual:got,ok:got===expect})
  assert.equal(got,expect,id)
}
const normal=(...a)=>confirm('正常',...a)
const edge=(...a)=>confirm('边界',...a)
const abnormal=(...a)=>confirm('异常',...a)
const paths=configs.map(a=>pathFor(...a))
function at(id,p){
  const x=paths[id]
  const r=replay(x.v,'*'+x.rows.map(a=>a.k).join(''))
  return p===undefined?r:rewind(r,p)
}
class MockBacking{
  constructor(){this.slots={a:'',b:''};this.fail=false;this.paused=false;this.failRead=false;this.n=0}
  read(k){if(this.failRead)throw Error('read interrupted');return this.slots[k]}
  write(k,v){this.slots[k]=v}
  async sync(){
    this.n++
    if(this.fail)throw Error('no space')
    if(this.paused)await new Promise(r=>this.resume=r)
  }
}
const flush=()=>new Promise(resolve=>setImmediate(resolve))
function cases(){
  const stats={nodes:0},full=[]
  for(let i=0;i<2;i++)explore(new Run(i),stats,full)
  normal('N01','状态遍历','从两个入口穷举可达状态，反向检查每处均能收束','4 种选择，2 个收尾',new Set(full.map(r=>r.volume+'/'+r.reply)).size+' 种选择，'+new Set(full.map(ending)).size+' 个收尾')
  const g=new Session()
  g.act('start')
  normal('N02','默认入口','空记录第一次点开始故事','Threshold',S[g.run.stage])
  for(const k of 'aab')g.act(k)
  g.tick(1450);g.act('a');g.act('n');g.act('c')
  normal('N03','开场','水纹、遗照、黄纸、辨认划痕、放下、翻日记','Diary',S[g.run.stage])
  g.tick(4319)
  edge('B01','拉远之前','日记停留 4319 毫秒','Diary / 0',S[g.run.stage]+' / '+g.beat)
  g.tick(1)
  edge('B02','拉远起点','再过 1 毫秒','Diary / 1',S[g.run.stage]+' / '+g.beat)
  g.act('pause');g.tick(100000)
  edge('B03','暂停时钟','拉远时暂停并等待 100 秒','Diary',S[g.run.stage])
  g.act('close');g.tick(880);g.tick(700)
  normal('N04','删评','锁文后 700 毫秒','Comments / 1',S[g.run.stage]+' / '+g.beat)
  g.tick(2400)
  normal('N05','手记','评论消失以后','Deleted / 这不是小说。',S[g.run.stage]+' / '+notes(g.run).at(-1).body.match(/这不是小说。/)[0])
  const safe=at(0,S.Answer),care=at(1,S.Answer)
  normal('N06','第一句话','先确认现场，再与先回应文字比较','1 条，无回复 / 3 条，池塘线索',messages(safe,S.Answer).length+' 条，'+(messages(safe,S.Answer).every(a=>a.who!==0)?'无回复':'有回复')+' / '+messages(care,S.Answer).length+' 条，'+(messages(care,S.Answer).at(-1).text.includes('池塘')?'池塘线索':'未知'))
  normal('N07','独立篇目','分别保存提问、辨认收件人', 'Question / Recipient',(()=>{
    const b=new Library();b.storeRun(at(0,S.Question));b.storeRun(at(1,S.Recipient));const t=decode(encode(b))
    return S[t.file(0).stage]+' / '+S[t.file(1).stage]
  })())
  const q=new Session()
  for(let i=0;i<4;i++)q.book.storeRun(at(i))
  q.run=q.book.file(1)
  const saved=encode(q.book)
  q.act('collection')
  q.act('end0')
  while(q.run.stage!==S.End)q.act(cutMs(q.run.stage)?'t':'n')
  q.act('home')
  normal('N08','回放隔离','回放第一篇结尾后返回收藏','2 / 进度不变',q.book.unlocked()+' / '+(saved===encode(q.book)?'进度不变':'进度变化'))
  q.act('close');q.act('start');q.act('forks');q.act('street');q.act('yes')
  normal('N09','回到分岔','从古城照片处重读','Street / 2',S[q.run.stage]+' / '+q.book.unlocked())
  q.act('pause');q.act('restart');q.act('close');q.act('close')
  edge('B04','取消确认','打开重读对话框再取消','Street',S[q.run.stage])
  q.act('pause');q.act('restart');q.act('yes')
  normal('N10','重读','第二篇重新开始后检查收藏','Threshold / 2',S[q.run.stage]+' / '+q.book.unlocked())
  abnormal('E01','无效入口','尝试读出篇号 2 与不存在的旧入口','拒绝',!replay(2,'*')&&!new Session().act('vol2')?'拒绝':'通过')
  let r=at(0,S.Portrait)
  abnormal('E02','物件次序','先触碰黄纸','Portrait / 不变',S[step(r,'b').run.stage]+' / '+(step(r,'b').run.trace===r.trace?'不变':'改变'))
  r=at(0,S.Street)
  r=step(r,'b').run
  edge('B05','照片','先点箱子，反复点同一处','2 / 不可继续',step(r,'b').run.bits+' / '+(step(r,'n').ok?'允许':'不可继续'))
  r=at(0,S.Align)
  abnormal('E03','错配后重试','先选水下，再选楼上','Align / Resonance',S[step(r,'b').run.stage]+' / '+S[step(step(r,'b').run,'c').run.stage])
  r=at(1,S.Key)
  abnormal('E04','跳过抬头','直接要求翻页','Key',S[step(r,'n').run.stage])
  const m=new Session()
  m.home=false
  m.run=at(0,S.Ticket)
  const b=draw(m)
  edge('B06','连线边缘','手指刚好离开车票，在古城卡片边缘松开','true / b',b.silk.starts(315,268)+' / '+b.pair(354,195))
  abnormal('E05','越界连线','屏外松开','空',b.pair(821,398)||'空')
  m.act('notes')
  const before=m.run.trace
  m.act('b')
  abnormal('E06','浮层穿透','手记打开时发送下层答案','拒绝',before===m.run.trace?'拒绝':'改变')
  m.act('close');m.act('b')
  normal('N11','行程对应','核对古城以后','Street',S[m.run.stage])
  const dd=new Library()
  dd.storeRun(at(3))
  const broken=JSON.parse(encode(dd))
  broken.current[1]='*t'
  abnormal('E07','损坏存档','把第二篇第一步伪造成自动切镜','拒绝',!decode(JSON.stringify(broken))?'拒绝':'通过')
  const x=JSON.parse(encode(dd))
  x.keepsakes[0]=x.keepsakes[1]
  abnormal('E08','结局证据','把接钥匙的路径放进锁文格','拒绝',decode(JSON.stringify(x))?'通过':'拒绝')
  const raw=[null,'','{','{"version":1}',Array(5001).join('z'),JSON.stringify({...dd,effects:1}),JSON.stringify({...dd,volume:42}),JSON.stringify({...dd,serial:-3})]
  abnormal('E09','格式验证','空值、截断、错误版本、超长、偏好类型、索引与序号错误','8 个均被拒绝',raw.filter(a=>!decode(a)).length+' 个均被拒绝')
  m.book.calm=true;m.run=at(0,S.Silence);m.beat=1;m.tick(99999)
  edge('B07','手动模式','沉默镜头停留 99 秒','Silence',S[m.run.stage])
  normal('N12','结尾顺序','逐项比对最后五个场景','锁文独立 / 钥匙独立',(()=>{
    const tracks=paths.map(v=>v.rows.map(a=>a.p))
    for(const i of [0,2])assert.deepEqual(tracks[i].slice(-5),['Bridge','Lights','Care','Running','LockedEnd'])
    for(const i of [1,3])assert.deepEqual(tracks[i].slice(-5),['Whistle','Key','See','Caught','Blessing'])
    return '锁文独立 / 钥匙独立'
  })())
  const phone=new Session();phone.home=false;phone.run=at(0,S.Dot);phone.beat=1
  phone.tick(1749)
  const prev=phone.beat;phone.tick(1)
  edge('B08','等一个句号','第 1749 毫秒与第 1750 毫秒','1 / 2 / 。',prev+' / '+phone.beat+' / '+messages(phone.run,S.Dot).at(-1).text)
  normal('N13','无声模式','关闭音乐和音效后查看黄纸','无声，保留字幕',(()=>{
    const l=new Session();l.home=false;l.run=at(0,S.Spell);l.book.music=false;l.book.effects=false;l.tick(2000)
    return (l.track()?'有声':'无声')+'，'+(draw(l).layers.some(a=>a.text.includes('我今天没有往水里去'))?'保留字幕':'缺字幕')
  })())
  const script=[]
  for(let p=S.At;p<=S.Ask;p++){
    for(const a of messages(phone.run,p))script.push('【'+PEOPLE[a.who]+'】：'+a.text)
  }
  const supplied='5fbb082032ae7f5c746c850fc24d3c1cb0ece52e0bf3638c21079b91f624ae79'
  const normalized=script.join('').replace(/\s/g,'')
  const digest=require('node:crypto').createHash('sha256').update(normalized).digest('hex')
  normal('N16','第 306 页','合并发言人、标点与正文，忽略空白，对照补页转写的摘要','13 条，475 字符，一致',script.length+' 条，'+normalized.length+' 字符，'+(digest===supplied?'一致':'不同'))
  const hidden=new Session()
  hidden.home=false;hidden.run=at(1,S.Dot);hidden.beat=1
  hidden.act('notes')
  const active=draw(hidden)
  edge('B10','提前翻看','等待句号的第一条消息期间打开手记','不提前揭晓',active.layers.some(l=>l.text==='一个句号')?'提前揭晓':'不提前揭晓')
  hidden.act('log')
  assert(!draw(hidden).layers.some(l=>l.text==='。'))
  hidden.act('close');hidden.tick(1800);hidden.act('notes')
  normal('N17','消息解锁','句号到达之后重新查看手记','一个句号',draw(hidden).layers.find(l=>l.text==='一个句号')?.text||'空')
  const playback=new Session()
  playback.home=false;playback.memory=true;playback.beat=3
  const playbackChecks=[[0,S.Bridge],[0,S.LockedEnd],[1,S.Key],[1,S.Caught]].every(([no,p])=>{
    playback.run=at(no,p)
    const top=draw(playback).layers.filter(l=>l.kind===LayerType.Text && l.y<=40 && l.x<300)
    return top.length===1 && top[0].text==='结尾回放'
  })
  edge('B11','回放标题','在收藏中回看桥、锁文、抬头和接钥匙','只显示回放标题',playbackChecks?'只显示回放标题':'重叠')
  additions()
  return stats
}
function additions() {
  function view(v,p){
    const b=new Library()
    b.storeRun(at(v,p))
    const g=new Session(b)
    g.act('start')
    return g
  }
  const script=g=>draw(g).layers.filter(l=>l.kind===LayerType.Text).map(l=>l.text).join('').replace(/\s+/g,'')
  const sc=view(0,S.Scar)
  const marked=()=>script(sc).includes('听话就不会挨打')?'可读':'淡去'
  const t=[marked()]
  sc.tick(3800);sc.act('pause');sc.tick(7000);sc.act('close');t.push(marked())
  sc.tick(600);sc.tick(200);t.push(marked());sc.act('again');t.push(marked())
  edge('B12','划痕时钟','进入、停顿后暂停、恢复淡去、重读','可读 / 可读 / 淡去 / 可读',t.join(' / '))
  const old=view(0,S.Byline)
  assert(!script(old).includes('陈文逸'))
  assert(!notes(old.run).some(n=>n.body.includes('陈文逸')))
  old.act('a')
  normal('N18','校报落款','翻开前隐藏，翻开后核对姓名和工作室','陈曦 / 陈文逸 / 工作室',
    ['陈曦','陈文逸','工作室'].filter(s=>script(old).includes(s)).join(' / '))
  const pages=['Scar','Byline','Margin','Recipient','Ponds','At','Dot','Danger','Facing','Unsent','Choice']
  const indices=pages.map(p=>paths[0].rows.findIndex(row=>row.p===p))
  assert(indices[0]>=0&&indices.every((n,i)=>!i||n>indices[i-1]))
  normal('N19','铺垫','核对四条路径的 11 个先后节点','顺序一致',
    paths.every(a=>pages.every((p,i)=>a.rows[indices[i]].p===p))?'顺序一致':'顺序错误')
  let r=at(0,S.Street)
  for(const order of ['abc','acb','bac','bca','cab','cba']){
    let q=r
    for(const c of order)q=step(q,c).run
    assert.equal(step(q,'n').run.stage,S.Route)
  }
  normal('N20','观察顺序','任意次序标出照片三处','6 种均可继续','6 种均可继续')
  r=at(0,S.Route)
  const e=step(r,'e').run
  abnormal('E13','地图','跨站，走错后核对，点下车处回头','拒绝 / 拒绝 / 回到起点',
    [step(r,'b').ok?'通过':'拒绝',step(e,'n').ok?'通过':'拒绝',step(e,'0').run.trace===r.trace?'回到起点':'没退回'].join(' / '))
  const trial=view(1,S.Why)
  for(let i=0;i<240;i++)trial.act(i%2?'a':'b')
  trial.act('f');trial.act('d');trial.act('n')
  assert.equal(trial.run.stage,S.Why)
  const redo=decode(encode(trial.book)).file(1)
  edge('B13','重复改选','连续改第一条 240 次，再填错末条并读档','adf / 3',redo.draft+' / '+(redo.trace.length-at(1,S.Why).trace.length))
  trial.act('e');trial.act('n')
  normal('N21','回复连线','只改末条，保留其余答案','Archive',S[trial.run.stage])
  trial.act('c');trial.act('a');trial.act('n')
  assert.equal(trial.run.stage,S.Archive)
  trial.act('b')
  abnormal('E14','圈选上限','已经圈了两条，试着圈第三条','ac',trial.run.draft)
  trial.act('a');trial.act('b');trial.act('n')
  normal('N22','旧消息','逆序圈选、取消、纠正后提交','Contrast',S[trial.run.stage])
  const a=view(1,S.Recipient)
  for(const k of ['a','b','n'])a.act(k)
  assert.equal(a.run.stage,S.Recipient)
  a.act('c')
  normal('N23','留言出现条件','核对错误后将红线连到受访家长','Ponds',S[a.run.stage])
  const pond=view(1,S.Danger)
  assert(script(pond).includes('陈曦！')&&!script(pond).includes('跟我回去'))
  pond.tick(1850)
  assert(script(pond).includes('跟我回去。家里的事，轮不到别人管。'))
  pond.act('n')
  assert(script(pond).includes('没有应声')&&!script(pond).includes('你把她藏哪儿了？'))
  assert(!notes(pond.run).some(n=>n.body.includes('你把她藏哪儿了？')))
  pond.tick(1849)
  assert(!script(pond).includes('你把她藏哪儿了？'))
  pond.tick(1)
  edge('B15','池塘静默','先显示沉默，停顿后才出现追问','1850 ms 后出现',script(pond).includes('你把她藏哪儿了？')?'1850 ms 后出现':'未出现')
  pond.tick(1850);pond.act('n');pond.tick(1000)
  assert(script(pond).includes('原来日记里说的‘他’……'))
  normal('N24','池塘与草稿','先喊名字，后问话，群里留下半句','未发送',script(pond).includes('未发送')?'未发送':'已发出')
  pond.act('n');pond.act('b')
  const thread=use('game/Script').logPages(pond.run).flatMap(p=>messages(pond.run,p)).map(l=>l.text).join('')
  abnormal('E15','草稿隔离','群聊回看不应含未发送草稿或定性旁白','无',/原来日记里说的|就是施暴者/.test(thread)?'有':'无')
  for(const i of [0,1,2,3]){
    const g=view(i,S.End)
    const before=encode(g.book)
    g.act('cross');g.act('close')
    assert.equal(encode(g.book),before)
    const oldReply=g.run.reply
    g.act('cross');g.act('through')
    assert.equal(g.run.stage,S.VoiceC)
    assert.equal(g.run.reply,oldReply)
    assert.equal(g.run.volume,1-paths[i].v)
    g.book.calm=true;g.act('reveal');g.act('n')
    assert.equal(g.run.stage,g.run.volume===0?S.Bridge:S.Whistle)
    assert.equal(g.book.unlocked(),1)
  }
  normal('N25','换篇接读','从任一结尾进入另一个结尾，保留原回应且不自动解锁','四条均符合','四条均符合')
  const d=view(1,S.Diary);d.tick(4320);d.act('pause');d.act('settings');d.act('motion');d.act('close');d.act('close')
  assert(draw(d).targets.some(v=>v.action==='t'));d.act('t')
  edge('B14','切镜中换模式','日记拉远时暂停改手动模式，继续翻页','Comments',S[d.run.stage])
  const busy=view(0,S.Street)
  busy.act('c');busy.act('b');busy.act('a')
  const beforeLook=encode(busy.book)
  const clueText=script(busy).includes('校服和校报里')
  assert.equal(draw(busy).detail(329,115),'look2')
  assert(busy.act('look2'))
  normal('N27','重看照片','最后找到书包，点已标出的钟楼','书包 / 钟楼 / 存档未变',
    [clueText?'书包':'遗漏',script(busy).includes('古城只有')?'钟楼':'遗漏',beforeLook===encode(busy.book)?'存档未变':'变化'].join(' / '))
  const saved=decode(encode(busy.book))
  normal('N26','照片续读','按钟楼、箱子、书包顺序观察并读档','7',String(saved.file(0).bits))
  const yesterday=JSON.parse(encode(saved));yesterday.version=1
  abnormal('E16','旧存档隔离','错误版本不能覆盖新数据','拒绝',decode(JSON.stringify(yesterday))?'通过':'拒绝')
}
async function dataCases(){
  const dev=new MockBacking(),alerts=[]
  const j=new Journal(dev,bad=>alerts.push(bad))
  const b=j.load().book
  b.storeRun(at(0,S.Paper));j.store(b);await flush()
  b.storeRun(at(0,S.Ticket));j.store(b);await flush()
  normal('N14','双槽读档','写入黄纸、行程，重新创建存储服务','Ticket',S[new Journal(dev,()=>{}).load().book.file(0).stage])
  dev.slots.b='--'
  const fallback=new Journal(dev,()=>{}).load()
  abnormal('E10','损坏回退','损坏最新一份，旧槽有效','Paper / 有提示',S[fallback.book.file(0).stage]+' / '+(fallback.tip?'有提示':'无提示'))
  dev.slots.a='{'
  const clean=new Journal(dev,()=>{}).load()
  abnormal('E11','双槽损坏','两份均损坏','空书架 / 有提示',(clean.book.current.every(s=>s==='')?'空书架':'有旧值')+' / '+(clean.tip?'有提示':'无提示'))
  dev.slots.a='';dev.slots.b=''
  const f=new Journal(dev,bad=>alerts.push(bad))
  const data=f.load().book
  data.storeRun(at(1,S.Ticket));f.store(data);await flush()
  dev.fail=true;data.storeRun(at(1,S.Answer));f.store(data);await flush()
  abnormal('E12','磁盘异常','模拟刷新失败','已告警 / Ticket',(alerts.at(-1)?'已告警':'未告警')+' / '+S[new Journal(dev,()=>{}).load().book.file(1).stage])
  dev.fail=false;f.store(data);await flush()
  normal('N15','恢复写入','解除写入失败后重试','告警解除 / Answer',(!alerts.at(-1)?'告警解除':'告警未解除')+' / '+S[new Journal(dev,()=>{}).load().book.file(1).stage])
  const busy=new MockBacking(),jf=new Journal(busy,()=>{})
  busy.paused=true;data.storeRun(at(1,S.Choice));jf.store(data)
  data.storeRun(at(1,S.Answer));jf.store(data);data.storeRun(at(1,S.Caught));jf.store(data)
  busy.paused=false;busy.resume();await flush()
  edge('B09','并发刷新','首次写入阻塞期间连续更新两次','2 次刷新 / Caught',busy.n+' 次刷新 / '+S[new Journal(busy,()=>{}).load().book.file(1).stage])
}
async function run(){
  const stats=cases();await dataCases()
  const result={command:'node tests/modules.cjs',stats,total:results.length,passed:results.filter(t=>t.ok).length,results}
  console.log(result.passed+'/'+result.total,'checks OK',stats)
  if(process.argv.includes('--report')){
    const out=path.join(root,'docs/verification')
    fs.mkdirSync(out,{recursive:true})
    fs.writeFileSync(path.join(out,'modules.json'),JSON.stringify(result,null,2)+'\n')
    const body=['# 核心规则与存档模块测试','','在工程根目录执行 '+String.fromCharCode(96)+'node tests/modules.cjs --report'+String.fromCharCode(96)+'。使用内存读写替身、手动时钟和实际 ArkTS 规则，逐项断言，失败时返回非零退出码。','','通过 '+result.passed+' / '+result.total+' 项。另穷举 '+stats.nodes+' 个可达状态，含两个起点、每种可改的作答和完成的分支。','','| 编号 | 类别 | 对象 | 输入或操作 | 预期 | 实际 |','|---|---|---|---|---|---|',...results.map(v=>'| '+[v.id,v.type,v.scope,v.input,v.expected,v.actual].join(' | ')+' |'),'']
    fs.writeFileSync(path.join(out,'模块实测.md'),body.join('\n'))
  }
}
run().catch(e=>{console.error(e);process.exitCode=1})
