// Borrador do cais. Desenho em pixels inteiros e apoio na linha 56.
import {createCanvas} from '@napi-rs/canvas'
import {writeFileSync,mkdirSync} from 'node:fs'
import {join} from 'node:path'

export function bake(stage) {
  const dir = join(stage,'art/criaturas')
  mkdirSync(dir,{recursive:true})
  const canvas = createCanvas(56*4,56*4), pen = canvas.getContext('2d')
  const key='#08091b', deep='#181634', vio='#42346a', light='#745291',
    edge='#d484aa', page='#f8dbac', teal='#4bffe6', hot='#ff4881'
  const box=(x,y,w,h,color)=>{pen.fillStyle=color;pen.fillRect(Math.round(x),Math.round(y),w,h)}
  function oval(x,y,rx,ry,color){
    for(let i=-ry;i<=ry;i++){
      const d=Math.round(rx*Math.sqrt(1-(i/(ry+.24))**2))
      box(x-d,y+i,d*2+1,1,color)
    }
  }
  function stroke(points,thick,color) {
    for(let i=1;i<points.length;i++){
      const [x,y]=points[i-1], dx=points[i][0]-x,dy=points[i][1]-y
      const n=Math.max(Math.abs(dx),Math.abs(dy),1)
      for(let j=0;j<=n;j++)oval(x+dx*j/n,y+dy*j/n,thick,thick,color)
    }
  }
  const states=[['enemy_patrol',4],['enemy_attack',4],['enemy_block_backstep',3],['enemy_hurt_ko',3]]
  let tres='[gd_resource type="SpriteFrames" format=3]\n[ext_resource type="Texture2D" path="res://art/criaturas/borrador.png" id="1"]\n'
  const animations=[]
  states.forEach(([name,n],r)=>{
    const frames=[]
    for(let f=0;f<n;f++){
      const id='p'+r+f
      tres+='[sub_resource type="AtlasTexture" id="'+id+'"]\natlas = ExtResource("1")\nregion = Rect2('+[f*56,r*56,56,56].join(', ')+')\n'
      frames.push('{"duration": 1.0, "texture": SubResource("'+id+'")}')
      pen.save()
      pen.translate(56*f,56*r)
      const low=r===3&&f===2, lunge=r===1&&f===2, guard=r===2&&f===0
      const x=28+(r===1?[1,3,-7,-2][f]:r===3?[4,6,1][f]:0)
      const y=[[31,30,32,30],[34,36,33,31],[35,29,33],[30,40,49]][r][f]
      const ink=r===3?hot:r===1? '#ff9945':teal
      // Cauda de nanquim e pingos soltos, atrás da máscara.
      const tail=[[x+8,y+7],[42,y+5],[48,y-2],[49,Math.max(8,y-12+f*2)]]
      stroke(tail,3,key);stroke(tail,2,vio);stroke(tail.slice(2),0,edge)
      oval(51,y-15+f*2,1,2,ink)
      if(!low){
        for(const side of [-1,1]){
          const stride=r===0?[4,0,-4,0][f]*side:0
          const sole=52-(r===0&&((side<0&&f===1)||(side>0&&f===3))?3:0)
          const toe=x+side*9+stride
          const leg=[[x+side*5,y+8],[x+side*11,y+12],[toe,sole],[toe-5,sole]]
          stroke(leg,3,key);stroke(leg,2,deep);stroke(leg.slice(-2),1,vio)
          box(toe-7,sole,3,2,page);box(toe-3,sole,2,2,page)
        }
        for(const side of [-1,1]){
          // Orelhas em pontas de pena, dois reflexos de tinta.
          const horn=[[x+side*9,y-5],[x+side*13,y-12],[x+side*13,y-17],[x+side*10,y-21+f]]
          stroke(horn,3,key);stroke(horn,2,vio);stroke(horn.slice(2),1,light)
          box(x+side*10-1,y-22+f,3,2,page)
        }
      }
      const a=low?18:15,b=low?6:(guard?12:14)
      oval(x,y,a,b,key);oval(x,y-1,a-1,b-1,vio);oval(x,y+1,a-2,b-2,deep)
      if(!low) {
        stroke([[x-12,y-7],[x-6,y-12],[x+3,y-13],[x+8,y-10]],1,light)
        box(x-5,y-13,6,1,edge);box(x+10,y-6,2,3,edge)
        oval(x-3,y,11,9,key)
        for(const side of [-1,1]){
          const ex=x-3+side*5
          oval(ex,y-1,3,3,ink);box(ex-1,y-2,2,4,page)
          stroke([[ex-side*3,y-3],[ex+side*3,y-6]],1,key)
          if(guard)stroke([[x+side*10,y+9],[x+side*4,y+3],[x+side*2,y-3]],1,teal)
        }
        for(let i=0;i<4;i++)box(x-9+i*3,y+5,2,i%2+2,page)
        for(let i=0;i<3;i++)box(x-6+i*5,y+9,3,5+(i+f)%3,deep)
        if(lunge){
          stroke([[x-4,y+3],[x-12,y+3],[3,y+7]],2,key)
          stroke([[x-4,y+2],[x-12,y+2],[3,y+6]],1,hot)
          box(1,y+5,5,2,page)
        }
      } else {
        for(let i=1;i<7;i++)oval(3+7*i,43-i%3*6,1,2,vio)
        box(17,48,7,1,hot);box(29,48,6,1,hot)
      }
      pen.restore()
    }
    animations.push('{"name": &"'+name+'", "speed": 10.0, "loop": '+(r===0)+', "frames": ['+frames.join(', ')+']}')
  })
  writeFileSync(join(dir,'borrador.png'),canvas.toBuffer('image/png'))
  writeFileSync(join(dir,'borrador.tres'),tres+'[resource]\nanimations = ['+animations.join(',\n')+']\n')
}

bake(process.cwd())
