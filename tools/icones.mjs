import {sheet} from './pixel_art.mjs';
// Insígnias legíveis a 1x. A silhueta do item repete a do HUD.
const icons={
 life:['.rrr..rrr.','rwwrrrrrsr','rwrrrrrrsr','rrrrrrrrrr','srrrrrrrss','.srrrrrrs.','..srrrrs..','...srrs...','....ss....'],
 stamina:['....yyy..','...ywy...','..ywy....','.ywyy....','yyyyyyyy.','...oyyy..','...yyo...','..oyo....','..yo.....','.o.......'],
 special:['....p.....','...pwp....','..prwrp...','.prwwwrp..','prwwwwwrp.','.prwwwrp..','..prwrp...','...pwp....','....p.....'],
 repair:['.....cc..c','....cwc..c','....cwcccw','....ccwcc.','...cccc...','..cwc.....','.cwc......','cwc.......','cc........'],
 red_jacket:['...rr..rr...','..rwsrrswr..','.rrwsyyswrr.','rrsrsyysrsrr','rrsrsyysrsrr','rsrrsyysrrsr','rsrrsyysrrsr','ssrrsyysrrss','..rwsyyswr..','..rrsyysrr..','..ssssssss..'],
 oxygen:['...cc...','..cwwc..','.cwwccc.','cwwccccc','cwcccccd','cccccccd','dccccccd','.dcccd..','..ddd...'],
 skate:['.........y','......yyy.','....yy..w.','..yyy.....','yy..w.....'],
 yoyo:['..pppp..','.prrwwp.','prrwwwrp','prrccrrp','prrccrrp','pprrrrrp','.pprrrp.','..pppp..'],
 bat:['.......yy.','......ywwy','.....ywwy.','....ywwy..','...oyyy...','...roy....','..oro.....','.oo.......','oo........','.o........']
};
for(const [key,rows] of Object.entries(icons)) {
  const b=sheet(12,12,1,1);
  const colors={c:'cyan',d:'teal',y:'sun',w:'snow',s:'wine',p:'pink',r:'red',o:'maple'};
  b.stamp(Math.floor(-rows[0].length/2),-6-Math.ceil(rows.length/2),rows,colors);
  b.save('art/icons/'+key+'.png');
}
