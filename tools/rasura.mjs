// Rasura. Desenho de produção em pixels inteiros. A única entrada é o traçado abaixo.
// Coordenadas relativas ao eixo da pelve em x. O chão fica entre as linhas 99 e 100.
import {createCanvas,ImageData} from '@napi-rs/canvas';
import {writeFileSync,mkdirSync} from 'node:fs';

const W=192,H=104, TAU=Math.PI*2;
const {sin,cos,round,min,max,abs,atan2,hypot}=Math;
const ink='171329',deep='2c2040',burg='711f41',red='de2846',lightR='ff4946',peach='ff9273';
const hair='fffafa',silver='c1cce8',slate='74779f',shadow='484267';
const skin='ffca85',blush='f39564',sienna='ad5052',fair='ffe3ac';
const yellow='ffce30',sun='fff687',ochre='e78025';
const jacket=['0e384f','0c596c','087e8a','0aa8a5','23d6c5','88fff0'];
const [j0,j1,j2,j3,j4,j5]=jacket;
const pants='232338',fold='35364f',seam='505574',sole='fffaef';
const table=new Map();
function color(c) {
  if(!table.has(c))table.set(c,parseInt('ff'+c.slice(4)+c.slice(2,4)+c.slice(0,2),16)>>>0);
  return table.get(c);
}
let pix,tf;
function reset() { pix=new Uint32Array(W*H); tf=[96,0,1,0,0,1]; }
function at(x,y,angle,fn,sx=1,sy=1) {
  const [tx,ty,a,b,c,d]=tf, save=tf;
  const u=cos(angle),v=sin(angle);
  tf=[tx+a*x+c*y,ty+b*x+d*y,(a*u+c*v)*sx,(b*u+d*v)*sx,(c*u-a*v)*sy,(d*u-b*v)*sy];
  fn();tf=save;
}
function pos(x,y){return [round(tf[0]+tf[2]*x+tf[4]*y),round(tf[1]+tf[3]*x+tf[5]*y)];}
function dot(x,y,c){if(x>=0&&x<W&&y>=0&&y<H)pix[y*W+x]=c;}
function line(x,y,x2,y2,c,w=1){
  const n=max(1,abs(x2-x),abs(y2-y));
  for(let i=0;i<=n;i++){
    const px=round(x+(x2-x)*i/n),py=round(y+(y2-y)*i/n);
    dot(px,py,c);
    if(w>1){dot(px+1,py,c);dot(px,py+1,c);}
    if(w>2){dot(px-1,py,c);dot(px,py-1,c);}
  }
}
function L(c,xy,w=1) {
  let p=pos(...xy.slice(0,2));
  for(let i=2;i<xy.length;i+=2){const q=pos(xy[i],xy[i+1]);line(...p,...q,color(c),w);p=q;}
}
// Rastreamento por linhas. Não há interpolação de cor nem bordas translúcidas.
function P(c,xy,edge=null){
  let vertices=[],lo=H,hi=0;
  for(let i=0;i<xy.length;i+=2){
    const [x,y]=pos(xy[i],xy[i+1]);vertices.push([x,y]);lo=min(lo,y);hi=max(hi,y);
  }
  for(let y=max(0,lo);y<=min(H-1,hi);y++){
    const xs=[];
    for(let i=0,j=vertices.length-1;i<vertices.length;j=i++){
      const [a,b]=vertices[i],[u,v]=vertices[j];
      if((b<=y)!=(v<=y))xs.push(a+(u-a)*(y-b)/(v-b));
    }
    xs.sort((a,b)=>a-b);
    for(let i=0;i<xs.length;i+=2)for(let x=round(xs[i]);x<=round(xs[i+1]);x++)dot(x,y,color(c));
  }
  for(let i=0;i<vertices.length;i++)line(...vertices[i],...vertices[(i+1)%vertices.length],color(edge||c));
}
function E(c,x,y,w,h,edge=null) {
  const xy=[]; for(let i=0;i<24;i++)xy.push(x+w*cos(TAU*i/24),y+h*sin(TAU*i/24));
  P(c,xy,edge);
}
function V(c,x,y){dot(...pos(x,y),color(c));}
function R(c,x,y,w,h){P(c,[x,y,x+w-1,y,x+w-1,y+h-1,x,y+h-1]);}
const O=(c,xy)=>P(c,xy,ink);
function between(p,q,fn){at(...p,atan2(q[1]-p[1],q[0]-p[0]),()=>fn(hypot(p[0]-q[0],p[1]-q[1])));}

// O rosto tem três vistas. A mecha branca passa à frente do fecho do boné.
function head(x,y,{view=1,tilt=0,wind=0,mood='calm',cap=0}={}){
 at(round(x),round(y),tilt,()=>{
  const profile=view===1,back=view===-1,center=view===0;
  O(slate,[-13,-19,9,-20,15,-14,14,-8,16,-5,12,-5,13,-1,6,-4,-6,0,-10,-2,-15,-1+wind,-13,-6,-19,-4+wind,-15,-11,-18,-10+wind]);
  P(silver,[-14,-15,4,-12,-4,-3,-11,-6,-15,-4+wind,-12,-10,-16,-8+wind]);
  if(!back){
   O(blush,[-11,-18,10,-21,15,-15,15,-6,12,-1,8,1,1,1,-6,-2,-10,-8]);
   P(skin,[-6,-15,12,-17,14,-12,14,-5,10,-1,4,0,-2,-2,-6,-7]);
   P(fair,[3,-13,13,-15,14,-7,12,-3,8,-2,3,-4]);
   const eyes=profile?[3,13]:center?[-5,7]:[-2,10];
   const clenched=['pain','effort','angry'].includes(mood);
   for(let k=0;k<eyes.length;k++){
    const ex=eyes[k],slim=profile&&k===1;
    if(mood==='blink'||mood==='pain')L(ink,[ex-2,-7,ex,-8,ex+1,-7],2);
    else {
     if(!slim)R(sole,ex-2,-11,5,6);
     R(deep,ex-(slim?0:1),-11,slim?2:4,6);
     R('483f7c',ex,-8,slim?1:2,3);
     V('72aeed',ex,-6);V(hair,ex,-10);
     L(ink,[ex-(slim?0:3),-11,ex,-12,ex+(slim?1:2),-12],slim?1:2);
    }
    L(burg,[ex-(slim?0:2),-14-(clenched&&!k?1:0),ex+(slim?1:2),-14+(clenched&&!k?2:0)]);
    if(!k) L(blush,[ex-3,-4,ex,-4]);
   }
   const mouth=profile?9:center?1:5;
   if(mood==='pain'||mood==='effort'){
    P(burg,[mouth-3,-4,mouth+1,-5,mouth+2,-4,mouth+1,-2,mouth-2,-2]);
    L(sole,[mouth-2,-4,mouth+1,-4]);
   }else L(sienna,[mouth-2,-3,mouth,-3,mouth+1,mood==='smile'?-4:-3]);
   const ear=profile?-7:-10;
   E(blush,ear,-7,3,4,ink); L(fair,[ear-1,-8,ear,-9,ear+1,-8]); V(sienna,ear+1,-6);
   O(silver,[ear-4,-18,ear+5,-20,ear+4,-14,ear+3,-8,ear+1,-5,ear-1,-12,ear-4,-10,ear-3,-13,ear-8,-10+wind]);
   P(hair,[ear-3,-16,ear+3,-17,ear+2,-9,ear,-14,ear-4,-13]);
   O(silver,[ear+2,-20,11,-22,17,-17,19,-13,14,-15,11,-16,8,-11,7,-16,1,-14,-1,-10,-2,-15,ear+2,-13]);
   P(hair,[-4,-19,12,-20,16,-16,11,-18,9,-15,8,-18,3,-17,0,-14,0,-17,-4,-16]);
  } else {
   P(silver,[-13,-19,13,-19,14,-7,11,-4,10,-8,7,-3,0,-6,-4,-2,-5,-6,-11,-4,-10,-9,-14,-7]);
   L(hair,[-11,-16,-12,-12,-11,-13,-7,-12,9,-14,13,-11],2);
  }
  at(0,-cap,0,()=>{
   const brim=back?0:(center?-4:-6);
   if(!back){
    O(burg,[-12,-20,-18,-17,-24,-14,-25,-12,-20,-12,-12,-14,-8,-16]);
    L(lightR,[-23,-14,-17,-16,-12,-17],2);
   }
   O(red,[-14,-16,-14,-24,-11,-29,-6,-32,-2,-33,6,-33,11,-31,14,-28,15,-23,15,-19,7,-20,-3,-19,-10,-16]);
   P(burg,[-13,-17,-13,-24,-10,-28,-9,-25,-9,-20,-5,-19]);
   P(lightR,[-6,-30,-1,-32,6,-32,10,-30,12,-27,3,-28,-5,-26]);
   L('ff8264',[-4,-30,0,-31,5,-31]); L(burg,[brim,-19,brim-1,-25,brim+1,-30,brim+4,-32]);
   R(ink,-2,-35,6,2);L(lightR,[-1,-34,2,-34]);V(burg,5,-27);
   if(back){
    O(burg,[-15,-20,-6,-21,7,-21,15,-19,17,-16,12,-14,-1,-13,-12,-14,-17,-16]);
    P(lightR,[-14,-19,-4,-20,8,-20,14,-18,9,-16,-9,-16]);
    V(yellow,0,-26);
   } else {
    const k=profile?9:center?1:6;
    O(deep,[k-5,-20,k-4,-24,k-1,-26,k+3,-26,k+5,-23,k+5,-20]);
    O(silver,[k-4,-22,k,-27,k+2,-29,k+1,-26,k+9,-29,k+6,-25,k+9,-23,k+3,-24,k,-21]);
    L(hair,[k-2,-23,k+2,-25,k+6,-27],2);
    O(red,[k-6,-20,k-2,-22,k+6,-22,k+6,-19,k-6,-18]);
    L(peach,[k-4,-20,k+4,-21]); V(ink,k,-20);V(ink,k+3,-20);
    L(ink,[-13,-16,-7,-18,k-5,-18]);
   }
  });
 });
}

// Tênis em apoio, no calcanhar, na ponta ou no ar. A coordenada é a base da sola.
function shoe([x,y,a=0,back=false],far=false) {
 if(back){
  at(x,y,0,()=>{
   O(red,[-5,-1,-5,-9,-3,-11,3,-11,5,-9,5,0,-5,0]);
   R(burg,-4,-6,9,4);R(lightR,-3,-8,7,4);L(sole,[-4,-9,4,-9]);
   R(sole,-4,-2,9,2);V(peach,1,-6);
  });return;
 }
 const heel=a<0?-5:9, lift=abs(sin(a)*heel);
 at(round(x),round(y-lift),a,()=>{
  O(far?burg:red,[-5,-1,-5,-9,-3,-10,2,-10,4,-6,8,-5,9,-3,9,0,-4,0]);
  P(far?red:lightR,[-3,-8,1,-8,4,-5,6,-4,-1,-4,-3,-6]);
  L(far?silver:sole,[-4,-2,8,-2],2);
  L(far?slate:hair,[-3,-9,1,-9]);L(sole,[1,-7,3,-7]);L(sole,[2,-5,5,-5]);
  V(peach,-2,-7); L(ink,[-4,0,9,0]);V(ink,9,-1);
 });
}
function leg(hip,k,foot,far) {
 const [x,y,a=0]=foot;
 const ankle=[x+sin(a)*7,y-abs(sin(a)*(a<0?-5:9))-7*cos(a)];
 between(k,ankle,l=>{
  O(far?sienna:blush,[-2,-4,l,-3,l,3,-2,4]);
  P(far?blush:skin,[0,-3,l-1,-2,l-1,0,0,1]);
  P(far?silver:sole,[l-5,-3,l,-3,l,3,l-4,3],ink);
  L(slate,[l-4,2,l,2]);
 });
 between(hip,k,l=>{
  O(far?pants:fold,[-4,-5,2,-7,l-5,-7,l,-5,l+1,-2,l+1,5,l-2,7,4,7,-4,5]);
  P(far?deep:pants,[-2,4,3,-1,l-4,-3,l,0,l,5,l-3,6,2,6]);
  L(far?fold:seam,[2,-5,l-4,-5,l-2,-4],2);
  L(ink,[l-2,-5,l-2,5]);
  if(!far && l>=8) {
   O(fold,[l-9,-1,l-4,-1,l-4,5,l-9,5]);
   L(seam,[l-8,0,l-5,0]);V('ff4764',l-7,4);
  }
 });
 shoe(foot,far);
}
function arm(shoulder,elbow,hand,far=false,open=false){
 const [u,v,w,h]=far?[j0,j1,j2,j3]:[j1,j2,j4,j5];
 between(shoulder,elbow,l=>{
  O(v,[-4,-3,-1,-6,4,-6,l,-5,l+2,-1,l+2,4,l-2,6,1,6,-4,3]);
  P(w,[-3,-3,1,-5,5,-5,l,-3,l-3,-1,l,2,1,2,-3,0]);
  L(h,[-2,-3,1,-4,5,-4]);L(u,[3,5,l-1,4,l,2]);V(h,0,-2);
 });
 between(elbow,hand,l=>{
  O(v,[-3,-3,l-4,-4,l-2,-2,l-2,3,0,5,-4,2]);
  P(w,[-3,-2,0,-4,l-5,-3,l-5,1,-1,2,1,0]);
  L(h,[0,-3,l-6,-2]); L(u,[-2,3,l-5,3]);
  O(pants,[l-7,-4,l-2,-4,l-1,4,l-6,4]);
  L(slate,[l-6,3,l-6,-3]);
  if(!far){R('14ecfd',l-5,-2,3,4);V(hair,l-4,-2);V(j2,l-3,1);}
  O(far?blush:skin,[l-2,-3,l+2,-3,l+4,-1,l+3,3,l,4,l-3,2]);
  L(far?sienna:blush,[l-1,2,l+2,2]);V(fair,l,-2);
  if(open){
   L(ink,[l+2,-3,l+6,-2,l+5,2,l+2,3],2);
   L(skin,[l+1,-2,l+5,-1],2);L(skin,[l,1,l+4,2]);
  } else {
   L(sienna,[l-1,-1,l+1,0]);V(sienna,l+2,2);
  }
 });
}
function jacketBody([x,y],[sx,sy],view,wind,twist=0){
 const angle=atan2(sx-x,y-sy), l=hypot(sx-x,y-sy);
 at(x,y,angle,()=>{
  O(j1,[-11,-2,-12,-8,-10,-14,-12,-l,-8,-l-4,5,-l-4,10,-l,11,-9,10,-2,5,1,-7,1]);
  P(j3,[-10,-5,-9,-l+3,-5,-l-1,5,-l-1,9,-l+5,9,-6,6,-3,-6,-2]);
  P(j4,[-8,-l+3,-1,-l,8,-l+2,6,-7,1,-6,-2,-10,-8,-8]);
  P(j2,[-10,-8,-2,-11,-5,-7,4,-8,-3,-4,-10,-4]);
  L(j0,[-10,-3,2,-2,9,-4]); L(j4,[-8,-2,-1,-1]);
  O(j2,[-8,-l+6,-14-wind,-l+2,-16-wind,-l-3,-10,-l-6,4,-l-6,9,-l-2,6,-l+3]);
  L(j4,[-13-wind,-l-2,-9,-l-4,-4,-l-4],2);
  L(j1,[-12-wind,-l,-9,-l+3,-6,-l+3]);
  if(view===-1){
   O(j3,[-9,-l-2,10,-l-2,7,-l+4,1,-l+7,-6,-l+5]);L(j5,[-7,-l,6,-l]);
   L(j1,[-5,-12,4,-8,8,-10]); return;
  }
  const off=view===1?5+twist:view===0?0:3;
  at(off,0,0,()=>{
   O(ochre,[-4,-l-2,4,-l-2,5,-2,-5,0,-3,-11]);
   P(yellow,[-2,-l+2,3,-l+1,4,-5,0,-4,2,-6,-3,-5]);
   L(sun,[-1,-l+3,2,-l+3]);L(sun,[3,-l+8,3,-9]);
   O(blush,[-4,-l-4,4,-l-4,3,-l,-1,-l+1,-4,-l]);
   L(j5,[-5,-l+2,-5,-10]);L(j1,[-6,-l+2,-8,-l+6,-7,-l+9]);
   L(silver,[-7,-l+3,-7,-l+7]);V(sole,-7,-l+7);
   if(view!==1){L(j5,[6,-l+2,7,-8]);L(j0,[6,-5,9,-6]);}
  });
 });
}
// Cada pose é um novo desenho de corpo inteiro. A câmera e a física não dependem do traço.
function draw(o={}) {
 const {hip=[0,70],shoulder=[hip[0]+2,hip[1]-22],face=[shoulder[0]+2,shoulder[1]-1],
  view=2, wind=0,near=[[-11,81],[-12,99]],far=[[11,81],[10,99]],
  front=[[-15,58],[-15,69]],rear=[[15,57],[17,68]],open=false,top=false}=o;
 const [x,y]=hip,[sx,sy]=shoulder;
 const d=view===1?5:8;
 const twist=round(o.twist||0), roll=twist*.55;
 const left=()=>arm([sx-d+twist,sy+2-roll],...front,false,open);
 const right=()=>arm([sx+d+twist,sy+2+roll],...rear,true,open);
 const close=()=>leg([x-4,y],...near,false);
 if(!o.backHand)right();
 leg([x+4,y],...far,true);
 E(pants,x,y,10,7,ink);
 if(!o.highLeg)close();
 jacketBody(hip,shoulder,view,wind,twist);
 if(o.highLeg)close();
 if(o.backHand)right();
 if(!top)left();
 head(...face,o);
 if(top)left();
}
function idle(i=0){
 const y=[0,0,1,1,1,1,0,0][i],s=[0,1,1,2,1,1,0,0][i];
 draw({hip:[0,70+y],shoulder:[1,48+s],face:[3,47+y],mood:i===5?"blink":"calm",wind:i===7?-1:0,
 front:[[-13,59+s],[-14,69+s]],rear:[[14,57+y],[15+(i===4?1:0),68+y]]});
}

// Cada apoio atravessa 26,8 ou 30,6 unidades de mundo. A 134/204 px/s,
// cada novo quadro corresponde a um passo físico a 60 Hz na Fase 01.
function stride(i,run=false) {
 const n=run?9:12, j=i%n, swap=i>=n, t=j/n;
 const q=TAU*t;
 const dip=sin(q-.14);
 const h=round(70+(run?2.65:1.35)*dip);
 const hx=run?-3:-1;
 const twist=cos(Math.PI*(t-.09))*(swap?1:-1)*2;
 const hip=[hx-round(.55*twist),h], shoulder=[(run?6:3)+round(.5*twist),h-(run?19:22)];
 // O calcanhar entra primeiro. O metatarso sustenta a saída.
 const x=round((run?20:23)-j*(run?204:134)/30);
 const foot=[x,99,(run?[-.20,-.08,0,0,0,.12,.34,.72,1.06]:[-.21,-.09,0,0,0,0,0,0,0,.1,.29,.48])[j]];
 const knee=run?
   [[16,79],[17,79],[16,80],[13,81],[9,82],[3,82],[-3,81],[-9,79],[-14,77]]:
   [[15,80],[14,81],[13,82],[11,82],[9,83],[7,83],[5,83],[3,82],[0,82],[-4,81],[-7,80],[-10,79]];
 if(run&&j===8){foot[0]=-30;foot[1]=96;}
 // Os pontos de passagem são baixos. A flexão aumenta apenas no sprint.
 const free=run?
  [[-29,91,1.2],[-26,87,1.27],[-21,85,1.21],[-15,86,1.04],[-8,89,.79],[1,90,.55],[9,91,.24],[15,93,-.06],[19,96,-.26]]:
  [[-26,98,.56],[-25,98,.62],[-22,98,.61],[-17,97,.55],[-12,96,.47],[-6,95,.36],[0,94,.22],[6,94,.1],[11,94,-.06],[16,95,-.17],[20,96,-.22],[22,97,-.22]];
 const swingK=run?[[-13,76],[-9,77],[-3,79],[4,78],[9,76],[14,74],[17,73],[19,74],[18,76]]:
  [[-11,79],[-9,80],[-6,81],[-2,81],[2,81],[6,81],[10,81],[12,80],[14,80],[16,79],[16,78],[16,79]];
 const stance=[knee[j],foot], swing=[swingK[j],free[j]];
 function hands(side){
  const a=cos(Math.PI*(t-.08))*side, s=shoulder[1];
  const elbow=run?[round(-1+14*a),round(s+12-3*a*a+2*a)]:[round(11*a-1),round(s+11-3*a*a)];
  const hand=run?[round(10+23*a),round(s+16-8*a*a-5*a)]:[round(4+22*a),round(s+22-6*a*a-4*a)];
  return [elbow,hand];
 }
 draw({hip,shoulder,twist,face:[run?12:6,h-(run?20:23)],view:1,
   tilt:run?.09:0,wind:round((run?-2:-1)+sin(q-.6)),cap:run&&dip<-.82?1:0,
   near:swap?swing:stance,far:swap?stance:swing,
   front:hands(swap?1:-1),rear:hands(swap?-1:1)});
}

// Locomoção baixa. Os pulsos e os joelhos trocam o apoio em lados opostos.
function low(i){
 const j=i%12,q=j*TAU/12, swap=i>=12;
 const planted=round(15-j*76/30), loose=round(-15*cos(q/2));
 const a=[[12+round(planted*.45),84],[planted,99]];
 const b=[[8+round(loose*.53),82-round(4*sin(q/2))],[loose,97-round(4*sin(q/2)),sin(q/2)*.48]];
 const up=round(cos(q));
 const hand=s=>[[4+round(s*9*cos(q/2)),84],[10+round(s*12*cos(q/2)),91-round(3*max(0,s*sin(q/2)))]];
 draw({hip:[-9,80+up],shoulder:[7,75+up],face:[13,78+up],view:1,tilt:.05,
   near:swap?b:a,far:swap?a:b,front:hand(swap?1:-1),rear:hand(swap?-1:1),open:true});
}
function takeoff(i){
 const t=i;
 draw({hip:[-2,72-t*8],shoulder:[1,50-7*t],face:[5,48-7*t],wind:t*2,cap:t,
  near:[[-10,82-5*t],[-17,98-3*t,.57]],far:[[17,71-11*t],[10,87-13*t,.33]],
  front:[[-17,56+t],[-25,62-t*7]],rear:[[20,51-9*t],[25,45-20*t]],open:true});
}
function flight(i){
 // O boné sobe uma linha enquanto o quadril continua sua trajetória.
 const z=[60,61,64,67,70][i], r=i;
 draw({hip:[0,z],shoulder:[1-r*2,z-19],face:[3-r*2,z-18],tilt:-.05+r*.06,cap:r<=1?2:1,
  mood:r>=3?'effort':'calm',wind:-3,open:true,
  far:[[14,z+1],[21+r,76+4*r,-.34]],near:[[2+r,z+11],[r*4-4,85+3*r,.15-.1*r]],
  front:[[-15-r,z-16],[-24-r,z-25+5*r]],rear:[[18,z-16],[26-r,z-26+5*r]]});
}
function land(t=0){
 draw({hip:[0,80-t*4],shoulder:[8,65-t*7],face:[12,66-t*8],mood:t?'calm':'blink',tilt:.13,
   near:[[-14,82],[-13,99]],far:[[17,81],[12,99]],open:true,
   front:[[-3,79-7*t],[1,92-16*t]],rear:[[22,72-6*t],[30,77-14*t]]});
}
function turn(i){
 draw({hip:[0,74-i*2],shoulder:[5,54-i*3],face:[9,54-i*3],view:i?1:2,wind:1,
  near:[[-12,84],[-18+i*5,99]],far:[[16,83],[23-i*5,99,-.21]],
  front:[[-11,62],[-17,54+i*10]],rear:[[21,61],[26,56+i*7]],open:true});
}
function dash(i){
 draw({hip:[-5,70-i],shoulder:[14-i*2,57-i*3],face:[21-i*2,56-i*3],view:1,tilt:.13,mood:'angry',wind:-4,
  near:[[-21,76-i*3],[-37+i*3,94-i*2,1.05]],far:[[14,68+i],[5+i*7,86+i*5,.35-i*.26]],
  front:[[-7,57+i*3],[-24,52+i*6]],rear:[[24,66],[33+i,54-i*2]]});
}
function punch(i,cross=false){
 const dx=[0,-3,7,5,1][i]+(cross?2:0);
 const p=[[-16,62],[-4,54]], guard=[[19,59],[19,47]];
 const q=cross?[[[18,59],[20,48]],[[15,59],[13,46]],[[30,50],[50,48]],[[27,53],[40,49]],guard]:
  [p,[[-18,62],[-10,54]],[[22,53],[41,51]],[[19,56],[31,55]],p];
 draw({hip:[round(dx*.5),72],shoulder:[dx,51],face:[dx+4,50],view:i===2?1:2,
  mood:i===2?'effort':'angry',tilt:dx*.014,wind:-1,
  near:[[-11+dx,83],[-16,99,dx>4?.31:0]],far:[[16+dx*.4,81],[14,99]],
  front:cross?p:q[i],rear:cross?q[i]:guard,top:!cross&&i>=2,backHand:cross});
}
// Pré-carga, câmara, extensão de calcanhar, recolhimento, guarda.
// O pé de base não se move durante os dez desenhos. Contato em t=150–200 ms.
function kick(i,air=false){
 const n=air?min(9,i):i;
 const lean=[0,1,-2,-5,-9,-12,-11,-6,-2,0][n];
 const lift=air?round(8+6*sin(Math.PI*i/11)):0;
 const hipY=[72,74,70,68,67,66,66,68,71,72][n]-lift;
 const bodyX=[0,-2,-5,-5,-1,1,1,-2,-4,-1][n],s=hipY-20;
 const knee=[[14,81],[16,80],[14,70],[15,61],[18,58],[21,59],[20,60],[16,63],[13,72],[14,81]][n];
 const foot=[[12,99,0],[12,97,.14],[7,87,.6],[8,78,.64],[27,73,-.12],[42,59,-1.22],[39,60,-1.14],[17,78,.3],[7,88,.3],[12,99,0]][n];
 const x=bodyX+lean;
 draw({hip:[bodyX,hipY],shoulder:[x,s],face:[x+5,max(37,s-2)],tilt:lean*.011,
  mood:n===5?'effort':'angry',wind:-1,highLeg:true,
  far:air?[[-15,hipY+8],[-21+i,84+round(4*cos(i)),.8]]:[[-6,82],[-10,99]],
  near:[[knee[0],knee[1]-lift*.6],[foot[0],foot[1]-lift+(air&&n>3&&n<7?11:0),foot[2]]],
  front:[[x-14,s+10],[x-8+lean*1.18,s-1-lean*1.17]],rear:[[x+18,s+10],[x+23,s-2]],top:true});
}

// A linha superior da lixa é y=89. Os eixos ficam a 20 px do meio.
// O pino claro gira dentro da roda, sem girar a silhueta externa do pneu.
function deck(x=0,y=89,angle=0,i=0,spin=1,flip=1){
 at(x,y,angle,()=>{
  for(const axle of [-21,20]){
   R(ink,axle-4,3,9,4);L(silver,[axle-3,4,axle+3,4]);
   E(yellow,axle,7,3,3,ink);
   E('c65e37',axle,7,1,1);V(sole,axle+round(1.6*cos(i*1.6)),7+round(1.6*sin(i*1.6)));
  }
  O(deep,[-31,-3,-26,0,26,0,31,-3,31,0,27,3,-26,3,-31,0]);
  L('b57563',[-30,-1,-26,2,26,2,30,-1]);L(slate,[-25,1,25,1]);
  V(sole,-17,1);V(sole,16,1);
 },spin,flip);
}
function boardFace(x,y,angle,scaleY=1){
 at(x,y,angle,()=>{
  O(fold,[-32,-4,-28,-8,27,-8,32,-4,32,4,28,8,-27,8,-32,4]);
  O(pants,[-30,-3,-27,-6,26,-6,30,-3,30,4,27,6,-27,6,-30,3]);
  L(red,[-10,2,-5,-3,3,2,8,-2,6,-4,3,-3,-5,2,-8,0],2);
  L(yellow,[-9,1,-6,-1,-2,1,2,0,5,-2],1);
  for(const ax of [-20,20]){
   R(ink,ax-2,-7,5,15);R(slate,ax-1,-5,3,11);L(sole,[ax,-4,ax,3]);
   for(const side of [-1,1]){E(ochre,ax,side*6,3,2,ink);V(sun,ax-1,side*6-1);}
  }
 },1,scaleY);
}
function rider(i=0,brake=false){
 const action=brake?[4,6,7,9,0][i]:i;
 const p=action;
 const push=[[ -15,88],[-10,84,.2],[-3,82,.16],[6,85,.08],[10,92,-.04],
  [3,99],[-13,99,.21],[-30,98,.61],[-32,94,.87],[-31,89,.95],[-27,86,.82],[-22,85,.68],
  [-18,84,.44],[-15,85,.28],[-14,87,.08]][p]||[-15,88];
 const drive=p<15?sin(Math.PI*p/15)**2:0;
 const glide=p<15?0:sin((p-15)*Math.PI/9)**2;
 const h=round(66-2*drive+2*glide), sx=round(6+drive*10);
 deck(0,89,0,i);
 const kneeX=round((push[0]+2)*.56+drive*6);
 draw({hip:[0,h],shoulder:[sx,h-17+4*drive],face:[sx+4,h-18+4*drive],
   view:p>3&&p<11?1:2,wind:round(-drive*3),tilt:.05+drive*.10,
   near:[[kneeX,75+5*drive],push],far:[[19,71+glide*2],[13,88]],
   front:[[-11,57+3*drive],[-21-drive*5,65-drive*11+glide*3]],
   rear:[[21+3*drive,54+glide],[33+drive*5,62+glide*4-drive*6]],open:true});
}
function mount(i){
 if(i===6){rider();return;}
 const f=i/6;
 const x=round(26*(1-f)), a=[-1.04,-.93,-.69,-.42,-.16,0][i];
 // O maior dos dois contatos (tail ou roda) repousa no chão.
 const y=(i===2?98:99)-round(max(-31*sin(a),-21*sin(a)+10*cos(a)));
 const fx=round(x-11*cos(a)+f*24);
 const fy=round(y+(fx-x)*Math.tan(a))-1;
 deck(x,y,a,i);
 draw({hip:[-3,70+round(5*sin(f*Math.PI))-i],shoulder:[5,50+round(8*sin(f*Math.PI))],
  face:[9,49+round(8*sin(f*Math.PI))],tilt:(1-f)*.22,
  near:[[-10,82-i],[-15,i<5?99:93]],far:[[11,81-i*2],[fx,fy-round(5*sin(a)),a]],
  front:[[-12,56],[-13-i,66]],rear:[[17,56],[x+5,y-5-i*4]],open:true});
}
function trick(i,shove=false,short=false){
 const t=short?[.22,.51,.76][i]:i/23;
 if(t===0||t===1){rider();return;}
 const p=max(0,min(1,(t-.18)/.64)),jump=sin(p*Math.PI),load=sin(t*Math.PI)**2-jump;
 const y=round(89-15*jump), spin=p*TAU;
 if(!shove && abs(sin(spin))>.39)boardFace(0,y,cos(spin)*.26,max(.19,abs(sin(spin))));
 else deck(0,y,shove?.18*sin(spin):-.38*sin(spin),i,shove?max(.09,abs(cos(spin))):1,shove?1:cos(spin));
 const h=round(66+25*load-11*jump),cy=round(h-18+12*load);
 draw({hip:[-1,h],shoulder:[5,cy],face:[9,max(37,cy)],tilt:.12+load*.45,wind:-2,
  far:[[17,h+4-9*jump],[13,y-1-14*jump,-.34*jump]],near:[[-9,h+6-6*jump],[-15,y-1-7*jump,.42*jump]],
  front:[[-11,cy+6],[-23,cy+15-18*jump]],rear:[[21,cy+6],[32,cy+12-16*jump]],open:true});
}

// A mão do io-iô coincide com GRIP. A linha e o carretel têm vida própria na cena.
function cast(i){
 const grip=[[-30,44],[30,56],[38,50],[40,50],[34,56],[26,54]][i];
 draw({hip:[0,72],shoulder:[i?6:-3,51],face:[i?10:0,50],view:i?1:2,
   near:[[-9,82],[-15,99]],far:[[17,81],[14,99]],top:true,
   front:[[i?16:-18,52],grip],rear:[[13,61],[16,54]],open:i>0&&i<5});
}
function bat(i){
 const grip=[[-10,56],[-13,51],[7,53],[24,56],[18,52],[12,52]][i];
 const ang=[-2,-1.09,-2.7,-.35,-2.92,-2.68][i];
 const view=i===4?-1:i===3?1:2;
 function wood(){
  at(...grip,ang,()=>{
   O('ba6036',[-10,-2,6,-2,31,-4,40,-4,42,-2,42,2,39,4,31,4,8,2,-10,2]);
   L('edaa58',[0,-1,32,-2,40,-2],2); L('ffe391',[16,-1,37,-2]);
   L(deep,[-9,2,-9,-2],2);L(burg,[24,-2,23,3],2);
  });
 }
 if(i===3||i===4) {
   const base=i===3?25:5;
   at(base,54,-.2,()=>{
    for(let u=0;u<64;u++){
     const a=(i===3?-0.16:.15)+u*.045;
     const xx=round(41*cos(a)),yy=round(13*sin(a));
     E(u<28?'78faff':'21c4da',xx,yy,1,1);
     V(sole,xx,yy-1);V('ff548e',xx+1,yy+3);
    }
   });
 }
 const shift=[-2,-4,0,7,3,1][i];
 const o={hip:[shift,72],shoulder:[shift,51],face:[shift+2,50],view,
   front:[[grip[0]*.55-6,62],grip],rear:[[11,60],[grip[0]+4,grip[1]+2]],
   near:[[-11,82],[-14,99]],far:[[16,82],[14,99]],top:true,
   mood:i===3?'effort':'angry'};
 if(i===4){wood();draw(o);}
 else {draw(o);wood(); arm([shift-6,52],...o.front);}
}
function toss(i) {
 const x=i===0?-20:i===1?-21:23,y=i===0?52:i===1?45:50;
 if(i<2)boardFace(x,y,i?-.82:1.14);
 draw({hip:[i?0:-3,i===1?76:71],shoulder:[i===2?9:-2,i===1?55:50],
  face:[i===2?14:3,i===1?54:49],view:i?1:2,
  near:[[-10,82],[-16,99]],far:[[15,82],[13,99]],front:[[i===2?16:-14,60],[x,y]],
  rear:[[19,57],i===2?[26,64]:[16,46]],top:true,open:i===2});
}
function hurt(i){
 const x=[-7,-12,-5][i],y=[51,54,52][i];
 draw({hip:[-2,y+21],shoulder:[x,y],face:[x-2,y-1],tilt:-.29,mood:'pain',
   near:[[-14,83],[-18,99]],far:[[13,79],[19,93-i*2,-.3]],
   front:[[-21,62],[-27,51+i*6]],rear:[[11,53],[20,40+i*8]],open:true});
}
function fallBack(i,drown=false){
 const lift=drown?12:0;
 const y=[70,75,82,89,90,91][i]-lift;
 const x=[-3,-4,-2,1,1,1][i],s=[-13,-19,-21,-22,-23,-23][i];
 const top=[51,56,68,79,78,77][i]-lift;
 const bend=[-.3,-.48,-.86,-1.22,-1.47,-1.55][i];
 const f=i>=4;
 draw({hip:[x,y],shoulder:[s,top],face:[s-3,top+(f?-3:0)],tilt:bend,view:2,mood:i===5?'blink':'pain',
  near:[[13,y-(f?0:4)],[f?31:20,(f?91:[99,94,89,96][i])-lift,f?-1.45:-.51]],
  far:[[12,y-(f?3:12)],[f?29:28,(f?86:[85,79,73,83][i])-lift,-.85]],
  front:[[s+1,min(94-lift,top+13)],f?[-4,92-lift]:[s-10,min(94-lift,top+14+i*4)]],
  rear:[[s+15,top-1],[s+18,(drown?top-17:top-8)+i*2]],open:true,top:true});
}
function bail(i){
 if(i===0){hurt(1);return;}
 draw({hip:[-5,92],shoulder:[-14,71],face:[-13,71],tilt:-.18,mood:i===1?'pain':'angry',
  near:[[10,88],[26,98,-.4]],far:[[6,76],[21,90,-.3]],
  front:[[-21,82],[-26,92]],rear:[[6,73],[18,65+i*5]],open:true});
}
function pickup(i){
 const dy=[4,13,19,14,4,0][i], x=round(dy*.6);
 const grip=[[17,69],[21,83],[21,94],[23,71],[21,48],[17,61]][i];
 const [gx,gy]=i>1?grip:[21,96];
 O(slate,[gx-5,gy,gx,gy-4,gx+5,gy-2,gx+4,gy+2,gx-3,gy+3]);L(silver,[gx-3,gy,gx+3,gy-2],2);
 if(i===4) {L(yellow,[26,33,26,44],2);L(sun,[21,38,31,38]);}
 draw({hip:[-2,70+dy*.69],shoulder:[2+x,49+dy],face:[6+x,48+dy],tilt:dy*.013,
  far:[[16,86],[14,99]],near:[[-7,81+dy*.3],[-12,99]],
  rear:[[18,58+dy],grip],front:[[-11,59+dy],[-8,71+dy*.45]],backHand:true});
}
function power(i){
 const high=[0,-7,11,15,6,0][i],h=70-high;
 if(i>0&&i<5){
  for(let k=0;k<16;k++){
   const a=TAU*k/16, x=round(34*cos(a)), y=round(51+36*sin(a));
   const c=k%3?'40fff1':'ff3374';L(c,[x,y,x+cos(a)*6,y-7],2);V(sole,x,y-1);
  }
 }
 draw({hip:[0,h],shoulder:[0,h-20],face:[1,max(37,h-19)],view:0,mood:i===2?'effort':i===3?'blink':'calm',
  near:[[-13,h+10],[-16,99-max(0,high),high>0?.25:0]],far:[[13,h+10],[14,99-max(0,high)]],
  front:[[-17,h-12],[-22,h-5-high]],rear:[[17,h-12],[22,h-5-high]],open:i===3});
}
function gesture(i,ride,pick) {
 const u=sin(i/11*Math.PI), f=round(4*u),shift=ride?-5:0;
 const hand=pick?[[16,67],[18,61],[19,51],[11,47],[8,45],[8,45],[8,44],[14,44],[25,45],[25,46],[20,56],[16,66]][i]:
 [[16,68],[18,60],[21,50],[18,40],[16,34],[16,32],[17,33],[18,32],[19,36],[22,49],[16,62],[16,68]][i];
 if(ride)deck();
 const y=48+shift+round(u);
 draw({hip:[0,70+shift],shoulder:[ride?5:1,y],face:[3,y-1],tilt:.11*sin(i*.67),
   view:f>=3?0:2,mood:i===4?'blink':i>5?'smile':'calm',top:true,
   near:ride?[[-8,76],[-15,88]]:undefined,far:ride?[[18,73],[13,88]]:undefined,
   front:[[-14,58+shift],[-14,67+shift]],rear:[[14+f,59+shift-f*3],[hand[0],hand[1]+shift]],open:pick&&i>=8});
 if(i>0&&i<11)arm([8,50+shift],[14+f,59+shift-f*3],[hand[0],hand[1]+shift],false,pick&&i>=8);
}
// De costas. A travessa avança 3 pixels por quadro. Mão e pé opostos sustentam o peso.
function climb(i,top=false){
 const j=i%8,side=i<8&&!top?1:-1, phase=j/8;
 const planted=75+j*3,swing=99-j*3,dx=round(2*cos(phase*Math.PI)*side);
 const h=61+round(1.5*sin(phase*TAU))+ (top?round(7*phase):0);
 function step(s){
   const y=s===side?planted:swing;
   const away=s===side?0:round(4*sin(phase*Math.PI));
   return [[s*(11+away),h+max(4,(y-h)*.44)],[s*(10+away),y,0,true]];
 }
 function reach(s){
   const y=s!==side?planted:swing;
   return [[s*(17+(s===side?3:0)),h-17],[s*19,y-51]];
 }
 draw({hip:[dx,h],shoulder:[dx,h-19],face:[dx,max(37,h-19)],view:-1,wind:round(phase*2),
    near:step(-1),far:step(1),front:reach(-1),rear:reach(1),backHand:true});
 boardFace(dx,h-7,-.86,.72);
}
function swim(i){
 const t=i*TAU/12,w=round(1.5*cos(2*t));
 const stroke=a=>[[19+round(14*cos(a)),78+round(11*sin(a))],[20+round(26*cos(a-.33)),74+round(14*sin(a-.33))]];
 draw({hip:[-9,76+w],shoulder:[13,75+w],face:[20,76+w],view:1,tilt:.05,wind:-1,
   near:[[-21,78+3*sin(t)],[-33,85+6*sin(t),1]],far:[[-21,79-3*sin(t)],[-35,84-6*sin(t),1.16]],
   front:stroke(t),rear:stroke(t+Math.PI),open:true,top:sin(t)>-.3});
}
function render(fn){reset();fn();return new Uint8ClampedArray(pix.buffer);}
function review(name,frames,cols=8,scale=2,width=92){
 const rows=Math.ceil(frames.length/cols), canvas=createCanvas(width*cols,H*rows),ctx=canvas.getContext("2d");
 const tmp=createCanvas(W,H),draw=tmp.getContext("2d");
 for(const [i,img] of frames.entries()){
  const x=i%cols*width,y=Math.floor(i/cols)*H;
  ctx.fillStyle=(i+Math.floor(i/cols))%2?'#525167':'#414157';ctx.fillRect(x,y,width,H);
  ctx.fillStyle='#9287a5';ctx.fillRect(x,y+100,width,1);
  draw.putImageData(new ImageData(img,W,H),0,0);ctx.drawImage(tmp,96-width/2,0,width,H,x,y,width,H);
 }
 const dest=createCanvas(canvas.width*scale,canvas.height*scale),out=dest.getContext('2d');
 out.imageSmoothingEnabled=false;out.drawImage(canvas,0,0,dest.width,dest.height);
 writeFileSync('build/qa/'+name+'.png',dest.toBuffer('image/png'));
}
const frames=(n,fn)=>Array.from({length:n},(_,i)=>render(()=>fn(i)));

// Relação estável entre índices de célula e o SpriteFrames do treino.
// Células desocupadas são transparentes. Nunca lemos PNGs da instalação anterior.
const names=['sheet_movimento_combate','sheet_especiais_travessia','sheet_estados_loot'];
const atlas=[Array(134),Array(60),Array(129)];
function fill(s,start,n,fn){frames(n,fn).forEach((img,i)=>atlas[s][i+start]=img);}
function drawActions(){
 fill(0,0,5,i=>idle(i+1));fill(0,5,2,takeoff);fill(0,7,1,flight);fill(0,8,1,()=>land(1));fill(0,9,1,land);
 fill(0,10,1,()=>idle(6));fill(0,11,3,dash);fill(0,14,1,bail);fill(0,15,1,idle);
 fill(0,16,4,punch);fill(0,20,1,()=>toss(2));fill(0,24,2,toss);
 fill(0,26,1,()=>boardFace(0,52,-.19));
 fill(0,27,3,i=>trick(2-i,false,true));fill(0,30,2,i=>bail(i+1));fill(0,32,1,()=>idle(7));
 fill(0,33,24,stride);fill(0,57,18,i=>stride(i,true));
 fill(0,75,2,i=>{if(i)turn(1);else land(1);});fill(0,77,4,i=>flight(i+1));
 fill(0,81,24,rider);fill(0,105,5,i=>rider(i,true));fill(0,110,2,turn);
 fill(0,112,10,kick);fill(0,122,12,i=>kick(i,true));
 fill(1,0,6,bat); fill(1,6,6,cast);
 fill(1,12,6,i=>{
   if(i<2)punch(i+1,i===1);
   else if(i===2)kick(3);
   else if(i<5)kick(i+2);
   else punch(0);
 });
 fill(1,24,12,swim);fill(1,36,16,climb);fill(1,52,8,i=>climb(i,true));
 fill(2,0,6,fallBack);fill(2,6,6,i=>fallBack(i,true));
 fill(2,12,6,pickup);fill(2,18,6,power);fill(2,24,2,i=>low(i*6));
 fill(2,26,7,mount);fill(2,33,24,trick);fill(2,57,24,i=>trick(i,true));
 for(let j=0;j<4;j++)fill(2,81+12*j,12,i=>gesture(i,j>=2,j%2===1));
}
function sheet(path,arr,mask=false,columns=8,wide=W,high=H,cx=96,cy=52){
 const cols=min(columns,arr.length);
 const canvas=createCanvas(wide*cols,high*Math.ceil(arr.length/cols)),ctx=canvas.getContext('2d');
 const tones=new Map(jacket.map((c,i)=>[color(c),40*(i+1)]));
 arr.forEach((rgba,i)=>{
  if(!rgba)return;
  const tile=rgba.slice(),pixels=new Uint32Array(tile.buffer);
  if(mask)for(let p=0;p<pixels.length;p++)pixels[p]=(tones.get(pixels[p])||0)<<24;
  const left=cx-wide/2,top=cy-high/2;
  ctx.putImageData(new ImageData(tile,W,H),wide*(i%cols)-left,high*Math.floor(i/cols)-top,left,top,wide,high);
 });
 writeFileSync(path+'.png',canvas.toBuffer('image/png'));
}
function portraits(i){
 jacketBody([-1,85],[0,58],2,0);head(0,57,{view:2,mood:'smile'});
 const jaw=[0,2,4,1][i];
 if(jaw){
  R(burg,3,53,5,jaw);L(hair,[4,53,6,53]);if(jaw>2)L(peach,[4,56,6,56]);
 }
}
function exportArt(){
 const out='art/sprites/player/',m='art/masks/',aux='tools/folhas/';
 for(const path of [out,m,aux,'build/qa/'])mkdirSync(path,{recursive:true});
 drawActions();
 for(const [s,name] of names.entries()){
   sheet(out+name,atlas[s]);sheet(m+name,atlas[s],true);
 }
 const lowCycle=frames(24,low),cross=frames(5,i=>punch(i===4?0:i,true)),reaction=frames(3,hurt);
 for(const [key,arr] of Object.entries({crouch_walk:lowCycle,combo_2:cross,hurt:reaction})){
  sheet(aux+key,arr);sheet(aux+key+'_mask',arr,true);
 }
 sheet(aux+'portrait',frames(4,portraits),false,4,56,56,96,44);
 sheet(out+'skate_slide',[render(()=>deck(0,50))],false,1,64,20);
 sheet(out+'yoyo_flight',[render(()=>{
  E(ink,0,52,14,14);E('0bd5ec',0,52,12,12);E(sun,0,52,10,10);
  E(deep,0,52,9,9);E('ff236a',0,52,6,6);E('42fff1',0,52,3,3);L(sole,[-10,48,-8,45,-5,43],2);
 })],false,1,32,32);
 const rows=atlas.flat().filter(Boolean).concat(lowCycle,cross,reaction);
 let overflow=0;
 for(const [s,arr] of [...atlas,lowCycle,cross,reaction].entries()){
   arr.forEach((rgba,i)=>{
    if(!rgba)return;
    const px=new Uint32Array(rgba.buffer);
    if(px.slice(0,W).some(Boolean)||px.slice(100*W).some(Boolean)){
     console.log('Revisar margens',s,i,[...px.entries()].filter(([n,c])=>n>=19200&&c).map(([n])=>[n%192-96,Math.floor(n/192)]).slice(0,5));overflow++;
    }
   });
 }
 if(overflow)throw new Error('Quadro fora da margem de segurança');
 console.log(rows.length+' células de origem + 4 expressões');
 review('rasura_passo',[...atlas[0].slice(33,57)],6,3,88);
 review('rasura_acoes',[atlas[0][15],atlas[0][33],atlas[0][65],atlas[0][6],atlas[0][79],lowCycle[4],
  atlas[0][18],cross[2],atlas[0][117],atlas[0][12],atlas[1][3],atlas[1][8],
  atlas[2][28],atlas[0][81],atlas[0][89],atlas[2][41],atlas[1][37],atlas[1][25],
  atlas[2][15],atlas[2][20],reaction[1],atlas[2][1],atlas[2][5],atlas[2][100]],6,2,132);
}
exportArt();
