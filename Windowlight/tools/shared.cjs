'use strict'
const fs=require('node:fs'),path=require('node:path')
const root=path.resolve(__dirname,'..'), main=path.join(root,'entry/src/main')
const ts=require(path.join(process.env.DEVECO_ROOT||'D:/DevEco Studio','plugins/openharmony/ace-server/node_modules/typescript'))
const text=f=>fs.readFileSync(f,'utf8')
function compile() {
  const code={}
  for (const part of ['game','view']) {
    for (const f of fs.readdirSync(path.join(main,'ets',part)).filter(f=>f.endsWith('.ets')).sort()) {
      const p=path.join(main,'ets',part,f)
      const opts={fileName:p+'.ts',reportDiagnostics:true,compilerOptions:{module:ts.ModuleKind.CommonJS,target:ts.ScriptTarget.ES2020}}
      const res=ts.transpileModule(text(p),opts)
      if(res.diagnostics.length) throw Error(p+res.diagnostics.map(d=>d.messageText))
      code[part+'/'+f.slice(0,-4)]=res.outputText.replaceAll(/require\("\.\/(.*?)"\)/g,'require("'+part+'/$1")').replaceAll('require("../','require("')
    }
  }
  return code
}
function js(code=compile()){
  return 'const factories={'+Object.keys(code).map(k=>JSON.stringify(k)+':function(exports,require){\n'+code[k]+'\n}').join(',\n')+
    '};const cache={};function use(k){if(!cache[k]){const e=cache[k]={};factories[k](e,use)}return cache[k]}\n'
}
function load(){return Function('"use strict";'+js()+';return use')()}
module.exports={text,root,main,load,compile,js}
