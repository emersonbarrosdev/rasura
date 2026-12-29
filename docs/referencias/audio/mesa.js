'use strict'
const $ = selector => document.querySelector(selector)
const {packs,rows,wave}=biblioteca
let version='a', filter='Seleção', clip=null, focusButton=null
const position=$('#seek'), toggle=$('#toggle'), message=$('#message')
const tracks=Object.fromEntries(['a','b','c'].map(id=>[id,new Audio('ensaio/'+id+'.ogg')]))
const labels=['Seleção','Trilhas','Rasura','Interface Sounds','Impact Sounds','RPG Audio','OpenGameArt','Freesound','Todos']
const marks=[[0,'Remada'],[1.68,'Pulo'],[2.36,'Pouso'],[4,'Coleta'],[4.62,'Roda'],[5.15,'Io-iô'],[6.13,'Soco'],[6.89,'Taco'],[7.99,'Reparo'],[9.15,'Véspera'],[11.64,'Esquiva'],[13,'Combo']]
const time=n=>'0:'+String(Math.floor(n)).padStart(2,'0')
const clean=str=>str.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g,'').trim()
function volume(){
  for(const a of [...Object.values(tracks),clip])if(a)a.volume=Number($('#volume').value)/100
}
$('#volume').oninput=volume
volume()
function muteClip(){
  if(clip){clip.pause();clip=null}
  if(focusButton){
    focusButton.classList.remove('playing')
    focusButton.firstChild.textContent='▶'
    focusButton=null
  }
}
function listen(player){
  player.play().catch(e=>{
    if(e.name!=='AbortError'){
      message.textContent='Falha de reprodução. Confira o arquivo e abra a página no Chrome ou Edge.'
      muteClip()
    }
  })
}
function draw(){
  const a=tracks[version]
  const t=a.currentTime
  const running=!a.paused
  position.value=t
  $('#time').textContent=time(t)+' / 0:16'
  toggle.textContent=running?'Ⅱ':'▶'
  toggle.setAttribute('aria-label',running?'Pausar ensaio':'Tocar ensaio')
  const c=$('canvas'),ctx=c.getContext('2d'),bins=wave[version]
  ctx.clearRect(0,0,c.width,c.height)
  bins.forEach((v,i)=>{
    const width=c.width/bins.length,h=Math.min(76,3+v*1.25)
    ctx.fillStyle=i/bins.length<t/16?'#ff697a':'#ebc3aa'
    ctx.fillRect(i*width,(c.height-h)/2,width*.66,h)
  })
  ctx.fillStyle='#fff'
  ctx.fillRect(Math.min(998,t/16*c.width),0,2,c.height)
  for(const [i,btn] of [...$('#marks').children].entries()){
    btn.classList.toggle('on',t>=marks[i][0]&&t<(marks[i+1]?.[0]??16))
  }
}
for(const player of Object.values(tracks)){
  for(const ev of ['play','pause','ended','timeupdate','seeked'])player.addEventListener(ev,draw)
}
toggle.onclick=()=>{
  muteClip()
  const a=tracks[version]
  if(a.paused)listen(a)
  else a.pause()
}
position.oninput=()=>{muteClip();tracks[version].currentTime=Number(position.value);draw()}
for(const btn of document.querySelectorAll('#versions button')){
  btn.onclick=()=>{
    muteClip()
    const prev=tracks[version],resume=!prev.paused,t=prev.ended?0:prev.currentTime
    if(version===btn.dataset.id)return
    prev.pause()
    version=btn.dataset.id
    for(const other of document.querySelectorAll('#versions button'))other.setAttribute('aria-pressed',other===btn)
    tracks[version].currentTime=t
    if(resume)listen(tracks[version])
    draw()
  }
}
for(const [t,name] of marks){
  const btn=document.createElement('button')
  btn.textContent=name
  btn.onclick=()=>{muteClip();tracks[version].currentTime=t;listen(tracks[version]);draw()}
  $('#marks').append(btn)
}
function playItem(item,button){
  tracks[version].pause()
  const same=button===focusButton
  muteClip()
  if(same)return
  focusButton=button
  button.classList.add('playing')
  button.firstChild.textContent='■'
  clip=new Audio(item.file)
  clip.onended=()=>{if(focusButton===button)muteClip()}
  volume()
  listen(clip)
}
function render(){
  const needle=clean($('#search').value)
  const body=$('#rows')
  body.replaceChildren()
  for(const btn of $('#filters').children)btn.setAttribute('aria-pressed',btn.textContent===filter)
  let count=0
  for(const row of rows) {
    if(row.duplicate)continue
    const [pack,author,url]=packs[row.key]
    if(filter!=='Todos' && !(filter==='Seleção'&&row.pick) && !(filter==='Trilhas'&&row.track) && filter!==row.group)continue
    if(!clean([pack,author,row.file,row.group,row.name].join(' ')).includes(needle))continue
    count++
    const tr=body.insertRow()
    const btn=document.createElement('button')
    btn.className='rowplay'
    const play=document.createElement('span')
    play.textContent='▶'
    btn.append(play,row.name)
    btn.onclick=()=>playItem(row,btn)
    tr.insertCell().append(btn)
    const source=document.createElement('a')
    source.textContent=row.group==='Freesound'||row.group==='OpenGameArt'?author:pack
    source.title=pack+' · '+author
    source.href=url
    source.target='_blank'
    source.rel='noopener'
    tr.insertCell().append(source)
    tr.insertCell().textContent=(row.ms/1000).toFixed(2).replace('.',',')+' s'
    const file=document.createElement('a')
    file.href=row.file
    file.className='file'
    file.textContent=row.file.split('/').at(-1)
    file.download=file.textContent
    tr.insertCell().append(file)
  }
  $('#count').textContent=count+' / '+rows.filter(r=>!r.duplicate).length
  message.textContent=count?'Selecione o nome para ouvir ou clique no arquivo para salvá-lo. A busca omite dois passos repetidos no carpete.':'Nenhum resultado neste filtro. Tente Todos ou outra palavra.'
}
for(const label of labels){
  const b=document.createElement('button')
  b.textContent=label
  b.onclick=()=>{muteClip();filter=label;render()}
  $('#filters').append(b)
}
$('#search').oninput=()=>{muteClip();if($('#search').value.trim())filter='Todos';render()}
draw()
render()
