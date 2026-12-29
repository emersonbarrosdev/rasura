// Da raiz do projeto, execute node docs/referencias/audio/mix.mjs com FFmpeg no PATH.
// Ensaio sonoro de 16 s. Os tempos representam ações de uma volta curta imaginada.
import { execFileSync } from 'node:child_process'
import { mkdirSync } from 'node:fs'
import { fileURLToPath } from 'node:url'
process.chdir(fileURLToPath(new URL('.',import.meta.url)))
mkdirSync('ensaio',{recursive:true})
const hz = 44100
const cache = new Map()
function read(file){
  if (!cache.has(file)){
    const data = execFileSync('ffmpeg',['-v','error','-xerror','-i',file,'-ac','2','-ar',String(hz),'-f','f32le','-'],{maxBuffer:40*1024*1024,windowsHide:true})
    cache.set(file,new Float32Array(data.buffer,data.byteOffset,data.length/4))
  }
  return cache.get(file)
}
const original = name => '../../../assets/sons/'+name+'.wav'
const impact = name => 'kenney/impact-sounds/impact'+name+'.ogg'
const real = id => 'freesound/'+id+'.mp3'
for (const version of ['a','b','c']){
  const layers = version !== 'a'
  const music = version === 'c'
  const buffer = new Float32Array(hz*16*2)
  function play(file,start,gain,length=20,offset=0,fadeIn=.001,fadeOut=.012){
    const data = read(file)
    const base = Math.round(offset*hz)
    const at = Math.round(start*hz)
    const frames = Math.min(data.length/2-base,Math.round(length*hz),buffer.length/2-at)
    if(frames<=0)throw Error('Trecho vazio em '+file)
    for(let i=0;i<frames;i++){
      const v=gain*Math.min(1,i/(hz*fadeIn),(frames-1-i)/(hz*fadeOut))
      for(let j=0;j<2;j++)buffer[2*(at+i)+j]+=data[2*(base+i)+j]*v
    }
  }
  const game = (name,start,gain,...args) => play(original(name),start,gain,...args)
  play(music?'opengameart/synthwavehouse_0.ogg':original('cais'),0,music ? .21 : .49,9.78,0,.2,.62)
  play(music?'opengameart/Boss Fight 2.ogg':original('linha_87'),9.15,music ? .21 : .31,6.85,0,.47,.55)
  game('chuva',0,.14,8,0,.18,.45)
  game('remada',.42,.54)
  for(const [at,duration] of [[.47,1.42],[2.56,1.18]]){
    if(layers) play(real(688733),at,4.4,duration,0,.055,.085)
    else {
      game('asfalto',at,.43,1,0,.055,.01)
      game('asfalto',at+.99,.43,duration-.99,0,.01,.075)
    }
  }
  game('pop',1.87,.6)
  game('pulo',1.93,.48)
  game('trucks',2.51,layers ? .38 : .74)
  if(layers)play(impact('Plank_medium_002'),2.51,.5)
  game('derrapar',3.66,.45)
  game('coleta',4.15,.56)
  game('sinal',4.82,layers ? .42 : .7)
  if(layers)play('kenney/interface-sounds/switch_002.ogg',4.82,.46)
  game('ioio',5.36,.57)
  if(layers)play(real(467208),5.39,1.65,.51,2.61,.008,.08)
  game('bloqueio',5.74,.62)
  if(layers)play(impact('Metal_light_001'),5.74,.32)
  game('soco',6.32,.52)
  game('impacto',6.43,layers ? .48 : .94)
  if(layers)play(impact('Punch_medium_001'),6.42,.47)
  game('taco',7.03,.53)
  game('impacto',7.19,layers ? .5 : 1)
  if(layers)play(real(201217),7.17,.48,.4,6.75,.004,.09)
  game('oficina',8.14,layers ? .47 : .62)
  if(layers){
    play('kenney/rpg-audio/metalLatch.ogg',8.12,.35)
    play(real(649092),8.29,.48,.45,10.73,.008,.085)
  }
  game('rugido',9.64,.53)
  for(const t of [10.8,11.19,11.58])game('salva',t,.39)
  game('barra',11.77,.84)
  if(layers)play('opengameart/whoosh2_0.wav',11.76,1.22,.23,4.46,.02,.08)
  game('ruptura',12.34,.55)
  game('soco',13.22,.52)
  game('impacto',13.33,layers ? .48 : .94)
  if(layers)play('opengameart/hits/hit03.mp3.flac',13.31,.53,.42,.03,.007,.06)
  game('taco',13.83,.5)
  game('impacto',14,layers ? .43 : 1)
  if(layers)play(impact('Punch_heavy_001'),13.99,.5)
  game('ruptura',14.55,.55)
  // Compensação medida em LUFS integrados para igualar o volume entre as versões.
  const gain=10**({a:0,b:-1,c:-1.7}[version]/20)
  for(let i=0;i<buffer.length;i++)buffer[i]*=gain
  let peak=0
  for(const sample of buffer)peak=Math.max(peak,Math.abs(sample))
  console.log(version,'pico',peak.toFixed(3))
  if(peak>.96)throw Error('Ajuste o ganho antes de exportar')
  execFileSync('ffmpeg',['-v','error','-y','-f','f32le','-ac','2','-ar',String(hz),'-i','-','-c:a','libvorbis','-q:a','5','ensaio/'+version+'.ogg'],{input:Buffer.from(buffer.buffer),windowsHide:true})
}
