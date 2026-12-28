'use strict'
const path=require('node:path'),fs=require('node:fs')
const {root,main,text,js,compile}=require('../shared.cjs')
const raw=path.join(main,'resources/rawfile')
const data={}
function pack(dir) {
  for (const ent of fs.readdirSync(dir,{withFileTypes:true}).sort((a,b)=>a.name.localeCompare(b.name))) {
    const f=path.join(dir,ent.name)
    if (ent.isDirectory()) {pack(f);continue}
    if (!/\.(png|webp|svg|mp3|wav|ttf)$/.test(f))continue
    const key=path.relative(raw,f).split(path.sep).join('/')
    data[key]=fs.readFileSync(f).toString('base64')
  }
}
pack(raw)
const licenses=['mashanzheng','notoserifsc'].map(k=>text(path.join(raw,'fonts',k+'-OFL.txt'))).join('\n')
const icon=fs.readFileSync(path.join(root,'AppScope/resources/base/media/bridge_icon.svg')).toString('base64')
const template=text(path.join(__dirname,'preview.html'))
const script=js(compile())+';const pack='+JSON.stringify(data)+';\n'+text(path.join(__dirname,'portable.js'))
const bundle=template.replace('{{icon}}',()=>icon).replace('{{css}}',()=>text(path.join(__dirname,'style.css')))
  .replace('{{licenses}}',()=>licenses.replaceAll('&','&amp;').replaceAll('<','&lt;'))
  .replace('{{js}}',()=>script.replace(/<\/script/gi,'<\\/script'))
const dst=path.resolve(process.argv[2]||path.join(root,'build/桥头楼上_离线试玩.html'))
fs.mkdirSync(path.dirname(dst),{recursive:true})
fs.writeFileSync(dst,bundle)
console.log('Offline HTML',dst,Buffer.byteLength(bundle),'bytes;',Object.keys(data).length,'resources')
