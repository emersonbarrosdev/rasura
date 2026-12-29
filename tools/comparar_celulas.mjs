// Compare RGBA das células inteiras, ignorando apenas as células vazias de fim de folha.
import {createCanvas,loadImage} from '@napi-rs/canvas';
import {readdirSync} from 'node:fs';
import {createHash} from 'node:crypto';
import {join} from 'node:path';
const dir=process.argv[2];
if(!dir) throw Error('Informe a pasta de PNGs da versão anterior');
async function each(folder,only,cb) {
 for(const name of readdirSync(folder).filter(p=>p.endsWith('.png')&&only.test(p))){
  const img=await loadImage(join(folder,name));
  const ctx=createCanvas(img.width,img.height).getContext('2d');
  ctx.drawImage(img,0,0);
  const [w,h]=name.startsWith('portrait_')?[56,56]:name.startsWith('skate_slide')?[64,20]:name.startsWith('yoyo_flight')?[32,32]:[192,104];
  if(img.width%w||img.height%h)throw Error(name);
  for(let y=0;y<img.height;y+=h)for(let x=0;x<img.width;x+=w){
    const d=ctx.getImageData(x,y,w,h).data;
    if(!d.some(Boolean))continue;
    cb(createHash('sha256').update(d).digest('hex'),name);
  }
 }
}
const before=new Set();
await each(dir,/.*/,h=>before.add(h));
if(!before.size)throw Error('Amostra vazia');
console.log(before.size+' desenhos distintos na amostra anterior');
let copied=0;
for(const folder of ['art/sprites/player','assets/rasura/sheets','assets/rasura/portraits']){
 const summary={};
 await each(folder,/.*/,(h,name)=>{
  const item=summary[name]??={cells:0,same:0};
  item.cells++;
  if(before.has(h)){item.same++;copied++;}
 });
 let cells=0;
 for(const [name,item] of Object.entries(summary)){
   cells+=item.cells;
   console.log(name,item.same+' iguais em '+item.cells);
 }
 console.log(folder,cells);
}
if(copied)process.exitCode=1;
