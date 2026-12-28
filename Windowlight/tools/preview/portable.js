const {Session}=use('game/Session'),{Journal}=use('game/Save'),{S,Cue}=use('game/Story')
const {FX,GAIN,musicGain}=use('game/Audio')
const {draw}=use('view/Director'),{LayerType,media,BRUSH,PRINT,CELL}=use('view/Layout')
const $=id=>document.getElementById(id)
const urls=Object.create(null)
function url(key) {
  if(urls[key])return urls[key]
  if(!pack[key])throw Error('Missing local file '+key)
  const types={mp3:'audio/mpeg',wav:'audio/wav',ttf:'font/ttf',webp:'image/webp',png:'image/png',svg:'image/svg+xml'}
  const bin=atob(pack[key]),bytes=new Uint8Array(bin.length)
  for(let i=0;i<bin.length;i++)bytes[i]=bin.charCodeAt(i)
  const result=URL.createObjectURL(new Blob([bytes],{type:types[key.split('.').pop()]}))
  urls[key]=result
  delete pack[key]
  return result
}
async function typeface(name,path){
  const f=new FontFace(name,'url('+url(path)+')')
  await f.load()
  document.fonts.add(f)
}
const warm=new Map()
const pending=[]
let preloadBusy=false
function prepare(art) {
  if(!art || warm.has(art))return
  const im=new Image()
  im.src=url(media(art))
  warm.set(art,im)
  im.decode().catch(()=>{})
  if(warm.size>8)warm.delete(warm.keys().next().value)
}
function preload(list) {
  for(const a of list)if(!warm.has(a)&&!pending.includes(a))pending.push(a)
  if(!preloadBusy)nextImage()
}
function nextImage(){
  if(!pending.length){preloadBusy=false;return}
  preloadBusy=true
  const task=()=>{prepare(pending.shift());nextImage()}
  if(window.requestIdleCallback)requestIdleCallback(task,{timeout:480});else setTimeout(task,80)
}
function neighbours(){
  if(g.home)return ['door','room','lookup','place2']
  const p=g.run.stage
  if(p<=S.Spell)return ['room','diary','place1']
  if(p<=S.Reader)return ['place1','place5','place2']
  if(p<=S.Located)return ['place6','street','place2']
  if(p<=S.Dates)return ['place2','lookup','place1b','place3']
  if(p<=S.Dot)return ['place3c','place3b','road','arrival','ghost']
  if(p<=S.VoiceB)return ['road','rental','place5','care']
  if(p<=S.LockedEnd)return ['place2','lights','road','place1','care']
  if(p<=S.Caught)return ['place1','place2','lookup','catch']
  return ['place2','lookup']
}
let g=new Session(),journal,saveRev=0,prevCut=-1,lastFrame=null,available=false
const backing={
  read(key){return localStorage.getItem('lantern.v2.'+key)||''},
  write(key,d){localStorage.setItem('lantern.v2.'+key,d)},
  async sync(){}
}
function connect(load) {
  try{
    journal=new Journal(backing,bad=>{if(bad!==g.bad){g.bad=bad;paint(false)}})
    const prior=journal.load()
    if(load){g=new Session(prior.book);if(prior.tip)g.toast(prior.tip)}
  }catch(e){g.bad=true}
}
connect(true)
let context=null,music=null,current='',voice=null,enabled=false
const fxDecoded={},playing=new Set()
function stopVoice(){
  try{if(voice)voice.stop()}catch(e){}
  voice=null
}
function halt(){
  if(music)music.pause()
  playing.forEach(a=>{try{a.stop()}catch(e){}})
  playing.clear();voice=null
}
function activate(){
  if(!context){
    const C=window.AudioContext||window.webkitAudioContext
    if(C)try{context=new C()}catch(e){}
  }
  enabled=true
  if(context && context.state==='suspended')context.resume().catch(()=>{})
}
function cue(c) {
  if(!g.book.effects || !context || !FX[c] || document.hidden || !enabled || g.panel==='pause')return
  if(c===Cue.Whisper)stopVoice()
  const id=g.cut
  function fire(buffer){
    if(id!==g.cut || !g.book.effects || document.hidden || g.panel==='pause')return
    const node=context.createBufferSource(),gain=context.createGain()
    gain.gain.value=GAIN[c];node.buffer=buffer;node.connect(gain);gain.connect(context.destination)
    playing.add(node)
    node.onended=()=>playing.delete(node)
    if(c===Cue.Whisper)voice=node
    node.start()
  }
  if(fxDecoded[c])fire(fxDecoded[c])
  else{
    // Offline bytes are decoded directly. No fetch, sockets or external requests.
    const key='sound/'+FX[c]+'.wav'
    if(!pack[key])return
    const text=atob(pack[key]),bytes=new Uint8Array(text.length)
    for(let i=0;i<text.length;i++)bytes[i]=text.charCodeAt(i)
    context.decodeAudioData(bytes.buffer).then(v=>{fxDecoded[c]=v;fire(v)}).catch(()=>{})
  }
}
function musicState(){
  if(!enabled)return
  if(document.hidden||g.panel==='pause'||$('portrait').hidden===false){halt();return}
  if(!g.book.effects)stopVoice()
  const want=g.track()
  if(current!==want){
    const prev=music
    if(prev){
      const start=performance.now(),level=prev.volume
      function fade(now){
        const p=1-Math.min(1,(now-start)/260)
        prev.volume=Math.max(0,Math.min(1,p*level))
        if(p>0&&!document.hidden)requestAnimationFrame(fade)
        else{prev.pause();prev.removeAttribute('src')}
      }
      requestAnimationFrame(fade)
    }
    music=null;current=want
    if(want){
      const m=new Audio(url('sound/'+want+'.mp3'))
      m.loop=true;m.preload='auto';m.volume=.01;music=m
      let t=performance.now()
      function fade(now) {
        if(music!==m)return
        m.volume=musicGain(want)*Math.max(.01,Math.min(1,(now-t)/720))
        if(now-t<720)requestAnimationFrame(fade)
      }
      requestAnimationFrame(fade)
    }
  }
  if(music&&music.paused)music.play().catch(()=>{})
}
let scale=1,rotated=false,forceTurn=false,pausedPortrait=false
function resize(){
  const r=$('safe').getBoundingClientRect()
  const tall=r.width<r.height
  rotated=tall&&forceTurn
  $('portrait').hidden=!tall || rotated
  pausedPortrait=!$('portrait').hidden
  scale=Math.min((rotated?r.height:r.width)/820,(rotated?r.width:r.height)/380)
  $('edge').style.transform='rotate('+(rotated?90:0)+'deg) scale('+scale+')'
  if(available)musicState()
}
$('picon').src=url('ink/crest.svg')
$('rotate').onclick=()=>{activate();forceTurn=true;resize()}
$('wide').onclick=async()=>{
  activate();forceTurn=true
  try{await document.documentElement.requestFullscreen();await screen.orientation.lock('landscape')}catch(e){}
  resize()
}
window.addEventListener('resize',resize)
document.addEventListener('fullscreenchange',resize)
function css(c){return c.length===9?'#'+c.slice(3)+c.slice(1,3):c}
function setPos(el,l) {
  const s=el.style
  s.left=l.x+'px';s.top=l.y+'px';s.width=l.w+'px';s.height=l.h+'px'
  if(l.radius)s.borderRadius=l.radius+'px'
  s.opacity=l.opacity
}
function layer(l) {
  const el=document.createElement(l.kind===LayerType.Image?'img':'div')
  el.className='visual'
  const s=el.style
  setPos(el,l)
  if(l.kind===LayerType.Text){
    el.classList.add('label')
    const span=document.createElement('span')
    span.textContent=l.text;el.appendChild(span)
    s.fontFamily=l.face===CELL?'"PingFang SC","Microsoft YaHei","Noto Sans CJK SC",sans-serif':l.face+',"Songti SC",SimSun,serif'
    s.fontSize=l.size+'px';s.lineHeight=l.line+'px';s.textAlign=['left','center','right'][l.align]
    s.color=css(l.ink)
  }else if(l.kind===LayerType.Image){
    el.src=url(l.asset);el.alt='';el.draggable=false
    s.objectFit=l.asset.startsWith('ink/')?'fill':'cover'
  }else if(l.kind===LayerType.Rect){
    s.backgroundColor=css(l.ink)
    if(l.rotate)s.transform='rotate('+l.rotate+'deg)'
    if(l.border)s.border=l.border+'px solid '+css(l.stroke)
  }else if(l.kind===LayerType.Shade){
    s.background='linear-gradient('+l.rotate+'deg,'+css(l.ink)+','+css(l.stroke)+')'
  }else if(l.kind===LayerType.Rain){
    el.classList.add('rain')
    for(let off of [-397,0])for(let i=0;i<26;i++){
      const dot=document.createElement('i')
      dot.style.cssText='left:'+((i*233+22)%899+(off===0?0:63))+'px;top:'+(off+(i*137+17)%397)+'px;height:'+(6+i*11%14)+'px;width:'+(i%3===0?.9:.56)+'px'
      el.appendChild(dot)
    }
  }
  if(l.motion.startsWith('ink')){
    el.classList.add('letter');s.animationDelay=Number(l.motion.slice(3))*82+'ms'
  }else if(l.motion)el.classList.add(l.motion)
  return el
}
function target(l) {
  const btn=document.createElement('button')
  btn.type='button';btn.setAttribute('aria-label',l.text);btn.dataset.action=l.action
  setPos(btn,l)
  let dwell=0
  function cancelDwell(){clearTimeout(dwell)}
  if(l.text==='辨认划痕'){
    btn.addEventListener('pointerenter',e=>{
      if(e.pointerType!=='mouse')return
      cancelDwell()
      dwell=setTimeout(()=>{
        if(btn.isConnected && btn.matches(':hover') && g.run.stage===S.Spell && !g.panel && !g.home)act(l.action)
      },760)
    })
    btn.addEventListener('pointerleave',cancelDwell)
    btn.addEventListener('pointerdown',cancelDwell)
  }
  btn.onclick=e=>{if(!e.detail||performance.now()>cancelClick)act(l.action)}
  return btn
}
function update(container,list,create) {
  const prior=new Map(Array.from(container.children,e=>[e._id,e]))
  let before=container.firstElementChild
  for(const item of list) {
    const key=item.id+(item.kind===LayerType.Target?item.text:'')
    const el=prior.get(key)||create(item)
    el._id=key;prior.delete(key)
    if(el!==before)container.insertBefore(el,before)
    before=el.nextElementSibling
  }
  prior.forEach(el=>el.remove())
}
function paint(sound=true) {
  const b=draw(g),cut=g.cut!==prevCut
  const base=url(media(b.base))
  const old=lastFrame
  if(cut || !old || g.panel==='collection')preload(neighbours())
  if(!old||old.base!==b.base){
    $('plate').style.backgroundImage=$('back').style.backgroundImage='url("'+base+'")'
  }
  if(cut || g.panel || b.drag!=='glass')lens.hidden=probe.hidden=true
  if(cut||g.panel&&g.panel!=='notes')stopVoice()
  update($('art'),b.layers,layer);update($('nav'),b.targets,target)
  $('stage').dataset.scene=g.home?'Title':S[g.run.stage]
  $('stage').dataset.panel=g.panel
  $('status').textContent=g.notice||b.layers.filter(q=>q.kind===LayerType.Text).map(q=>q.text).join('。')
  if(cut || g.panel || b.motion!==old?.motion){
    $('scene').getAnimations().forEach(a=>a.cancel())
    $('fade').getAnimations().forEach(a=>a.cancel())
    if(!b.calm && !g.panel) {
      if(cut)$('fade').animate([{opacity:.3},{opacity:0}],{duration:280,easing:'ease-out'})
      if(b.motion==='pull'){
        $('scene').animate([{transform:'scale(1)',opacity:1},{transform:'scale(.58)',opacity:.26}],{duration:720,easing:'ease-in-out',fill:'forwards'})
      }
      if(b.motion==='look')$('scene').animate([{transform:'translateY(-39px) scale(1.26)'},{transform:'none'}],{duration:750,easing:'ease-out'})
    }
  }
  prevCut=g.cut;lastFrame=b
  if(saveRev!==g.revision){
    saveRev=g.revision
    if(journal)journal.store(g.book)
  }
  musicState()
  if(sound)cue(g.cue)
}
function act(k){
  if(!available||document.hidden||pausedPortrait)return
  activate()
  if(k==='retry')connect(false)
  if(g.act(k))paint()
}
let pointer=null,cancelClick=0
const cord=document.createElement('div')
cord.className='cord'
$('scene').appendChild(cord)
cord.hidden=true
function localPoint(e) {
  const b=$('stage').getBoundingClientRect()
  return rotated ? {x:(e.clientY-b.top)/scale,y:(b.right-e.clientX)/scale}
    : {x:(e.clientX-b.left)/scale,y:(e.clientY-b.top)/scale}
}
const lens=document.createElement('div'),probe=document.createElement('div')
lens.className='lens';probe.className='probe'
$('scene').append(lens,probe)
function rest(){
  pointer=null;cord.hidden=lens.hidden=probe.hidden=true
}
rest()
function glass(x,y){
  if(!lastFrame.photo(x,y)){lens.hidden=probe.hidden=true;return}
  lens.hidden=probe.hidden=false
  const a=lens.style
  a.backgroundImage='url("'+url('street.webp')+'")'
  a.backgroundPosition=(57-(x-34)*2)+'px '+(57-(y-71)*2)+'px'
  a.left=(x>295?x-151:x+38)+'px';a.top=Math.min(255,Math.max(48,y-87))+'px'
  probe.style.left=(x-13)+'px';probe.style.top=(y-13)+'px'
}
function thread(e){
  const xy=localPoint(e),t=pointer.row>=0?{x:437,y:124+78*pointer.row}:lastFrame.silk
  cord.hidden=false
  cord.style.left=t.x+'px';cord.style.top=(t.y-1.2)+'px'
  const dx=xy.x-t.x,dy=xy.y-t.y
  cord.style.width=Math.hypot(dx,dy)+'px'
  cord.style.transform='rotate('+Math.atan2(dy,dx)+'rad)'
}
$('stage').addEventListener('pointerdown',e=>{
  if(!e.isPrimary || !lastFrame || e.button!==0){rest();return}
  activate()
  const button=e.target instanceof HTMLButtonElement?e.target:null
  const a=localPoint(e)
  pointer={id:e.pointerId,x:e.clientX,y:e.clientY,drag:lastFrame.drag,at:g.cut,button,scene:g.run.stage,panel:g.panel,row:lastFrame.binding(a.x,a.y)}
  if(pointer.drag==='thread' || pointer.drag==='bind'){
    if(pointer.row<0 && !(pointer.drag==='thread' && lastFrame.silk.starts(a.x,a.y)))pointer.drag=''
    else{$('stage').setPointerCapture(e.pointerId);thread(e)}
  }else if(pointer.drag==='glass'){
    if(!lastFrame.photo(a.x,a.y))pointer.drag=''
    else{$('stage').setPointerCapture(e.pointerId);glass(a.x,a.y)}
  }
})
$('stage').addEventListener('pointermove',e=>{
  if(!lastFrame)return
  if(pointer?.id===e.pointerId && ['thread','bind'].includes(pointer.drag) && lastFrame.drag===pointer.drag)thread(e)
  if(lastFrame.drag==='glass' && (e.pointerType==='mouse'||pointer?.drag==='glass')){
    const a=localPoint(e);glass(a.x,a.y)
  }
})
$('stage').addEventListener('pointerleave',()=>{lens.hidden=probe.hidden=true})
$('stage').addEventListener('pointercancel',rest)
$('stage').addEventListener('pointerup',e=>{
  if(!pointer||pointer.id!==e.pointerId)return
  const delta=(rotated?pointer.x-e.clientX:e.clientY-pointer.y)/scale
  const d=pointer.drag,at=pointer.at,btn=pointer.button,row=pointer.row
  const distance=Math.hypot(pointer.x-e.clientX,pointer.y-e.clientY)
  const same=g.cut===at&&g.run.stage===pointer.scene&&g.panel===pointer.panel
  rest()
  if(!same||!lastFrame)return
  if(d==='glass' && lastFrame.drag===d){
    const a=localPoint(e),k=lastFrame.detail(a.x,a.y)
    if(e.pointerType!=='mouse')cancelClick=performance.now()+440
    e.preventDefault()
    if(k)act(k)
    return
  }
  if(e.pointerType!=='mouse' && btn && btn===e.target && distance<16 &&
      Math.abs(delta)<24 && btn.isConnected && btn===document.elementFromPoint(e.clientX,e.clientY)){
    cancelClick=performance.now()+440
    e.preventDefault()
    act(btn.dataset.action)
    return
  }
  if(!d||lastFrame.drag!==d)return
  if(d==='thread'||d==='bind'){
    const a=localPoint(e),action=lastFrame.pair(a.x,a.y,row)
    if(action){
      if(e.pointerType!=='mouse')cancelClick=performance.now()+440
      act(action)
    }
    return
  }
  if(d==='up'&&delta< -28){
    cancelClick=performance.now()+260;act('u')
  }
})
window.addEventListener('keydown',e=>{
  if(!available||e.repeat||e.altKey||e.ctrlKey||e.metaKey)return
  if(e.key==='Escape'&&!pausedPortrait){
    if(g.back()){paint();e.preventDefault()}
    return
  }
  if(e.target instanceof HTMLButtonElement && ['Enter',' '].includes(e.key))return
  let k=''
  if(e.key==='ArrowLeft')k='prev'
  if(e.key==='ArrowUp')k='u'
  if([' ','Enter','ArrowRight'].includes(e.key)){
    const ok=lastFrame.targets.find(v=>['n','t','start','reveal','more'].includes(v.action))
    if(ok)k=ok.action
  }
  if(k&&lastFrame.targets.some(l=>l.action===k)){e.preventDefault();act(k)}
})
let now=performance.now()
document.addEventListener('visibilitychange',()=>{
  now=performance.now()
  if(document.hidden){
    rest();halt()
    if(!g.home&&!g.panel){g.act('pause');paint(false)}
  }else musicState()
})
window.addEventListener('pagehide',halt)
function tick(){
  const t=performance.now()
  if(available&&!document.hidden&&!pausedPortrait && g.tick(Math.min(420,t-now)))paint()
  now=t
}
resize()
Promise.allSettled([typeface(BRUSH,'fonts/brush.ttf'),typeface(PRINT,'fonts/serif.ttf')]).then(()=>{
  available=true;paint(false);$('loading').hidden=true;now=performance.now()
  setInterval(tick,65)
})
