import { writeFileSync } from 'node:fs';
import { deflateSync } from 'node:zlib';

function be(v){const b=Buffer.alloc(4);b.writeUInt32BE(v>>>0);return b}
function chunk(kind,d){
    const buf=Buffer.concat([Buffer.from(kind),d]);
    let crc=-1;
    for(const byte of buf){
        crc^=byte;
        for(let i=0;i<8;i++)crc=(crc>>>1)^(crc&1?0xedb88320:0);
    }
    return Buffer.concat([be(d.length),buf,be(~crc)]);
}

export function sheet(W,H,columns,total,paint=null) {
const width=W*columns;
const height=H*Math.ceil(total/columns), stride=width*4+1;
const data=Buffer.alloc(height*stride);
// Tons de luz, meio-tom e oclusão. Um pixel de contorno para separar as camadas.
const palette = {
    ink:0x100e20, navy:0x141624, shorts:0x1a1c2e, pants:0x2b3050, fold:0x434969,
    seam:0x696c8b, night:0x343058, metal:0x9098ba, silver:0xd9e0f0, snow:0xffffff,
    peach:0xffc485, light:0xffdfae, shade:0xe88664, blush:0xc25450, skinLine:0x632c40,
    wine:0x711739, berry:0xba1541, red:0xff2244, scarlet:0xff563e, glint:0xff9780,
    pink:0xff007f, rose:0xff70a9, deep:0x133453, teal:0x00657d, sea:0x049cae,
    aqua:0x00d5df, cyan:0x00f0ff, mint:0x9bfff3,
    sun:0xffe600, warm:0xffa425, ochre:0xb95a2c, maple:0xe39352, deck:0x8e4739
};
// O atlas e a máscara recebem a mesma última pincelada, inclusive nas poses giradas.
// Estas chaves distinguem o tecido de faíscas e tiras de cor idêntica.
palette.fabricCyan=palette.cyan;
palette.fabricDark=palette.deep;
const fabric={fabricDark:1,teal:2,sea:3,aqua:4,fabricCyan:5,mint:6};
const mask=Buffer.alloc(height*stride);
let index=0;
const {sin,cos,round,hypot,PI}=Math, tau=PI*2;
const mix=(a,b,t)=>a+(b-a)*t;
function pixel(x,y,c) {
    if(paint) return paint(x,y,c);
    x+=W/2; y+=H;
    if(x<0||x>=W||y<0||y>=H) throw Error('Pose cortada '+index+' / '+x+' '+y);
    x+=(index%columns)*W; y+=Math.floor(index/columns)*H;
    if(!(c in palette)) throw Error("Cor inválida: "+c);
    const at=y*stride+1+x*4;
    data.writeUInt32BE(palette[c]*256+255,at);
    mask[at+3]=(fabric[c]||0)*40;
}
function stamp(x,y,rows,map) {
    rows.forEach((line,v)=>{
        for(let u=0;u<line.length;u++){
            const k=line[u];
            if(k!=='.') pixel(round(x)+u,round(y)+v,map[k]);
        }
    });
}
function save(path,maskPath) {
function write(file,bytes) {
const header=Buffer.concat([be(width),be(height),Buffer.from([8,6,0,0,0])]);
writeFileSync(file,Buffer.concat([Buffer.from('89504e470d0a1a0a','hex'),chunk('IHDR',header),
    chunk('IDAT',deflateSync(bytes,{level:9})),chunk('IEND',Buffer.alloc(0))]));

}
write(path,data);
if (maskPath) write(maskPath,mask);
}
return {save,stamp};
}
