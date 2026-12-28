function build(input) {
  const source = input;
  let out = '', gap = false;
  for (let i=0; i<source.length;) {
    const c=source[i], comment=source.startsWith('--',i);
    if (/\s/.test(c)) { gap=true; i++; continue; }
    const start=i;
    if (comment) i+=2;
    const long=source[i]==='[' && /^\[(=*)\[/.exec(source.slice(i));
    if (long) {
      const end=']'+long[1]+']';
      i=source.indexOf(end,i+long[0].length);
      if (i<0) throw Error('String longa incompleta');
      i+=end.length;
    } else if (comment) {
      i=source.indexOf('\n',i);
      if (i<0) break;
    } else if (c==='"' || c==="'") {
      i++;
      while (i<source.length && source[i]!==c) i+=source[i]==='\\'?2:1;
      if (i>=source.length) throw Error('String incompleta');
      i++;
    } else {
      if (c.charCodeAt(0)===96) throw Error('Interpolação requer revisão');
      i++;
    }
    if (comment) { gap=true; continue; }
    if (gap && out && !/[({,;]/.test(out.at(-1)) && !/[)},;]/.test(c)) out+=' ';
    gap=false;
    out+=source.slice(start,i);
  }
  return {source,output:out.trim()+'\n'};
}

const fs=require('node:fs')
const seen=new Set()
const main=fs.readFileSync('Main.lua','utf8').replace(/\r\n/g,'\n')
const code=main.replace(/^-- @include ([\w/]+\.lua)\n/gm,(_,file)=>{
  if(seen.has(file)) throw Error('Inclusão duplicada '+file)
  seen.add(file)
  return fs.readFileSync(file,'utf8').replace(/\r\n/g,'\n').trimEnd()+'\n'
})
if(!seen.size || code.includes('-- @include')) throw Error('Manifesto inválido')
const {output}=build(code)
if(require.main===module){
  fs.writeFileSync('Loader.lua',output)
  console.log(seen.size,'arquivos integrados')
}
module.exports={code,output}

