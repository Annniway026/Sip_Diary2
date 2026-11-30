// Visible furniture, colliders, service approaches and navigation share this geometry.
export const MAP_VERSION='compact-colliders-v1';
export const MAP_SIZE=Object.freeze({width:1240,height:900});
export const FLOOR=Object.freeze({x:16,y:116,width:1208,height:768});
export const PLAYER_SPAWNS=[{x:280,y:610},{x:900,y:610}];
export const AREA_REACH=42;
export const WORK_AREA={x:40,y:490,width:1000,height:390};
export const inWorkArea=p=>p.x>=WORK_AREA.x&&p.x<=WORK_AREA.x+WORK_AREA.width&&p.y>=WORK_AREA.y&&p.y<=WORK_AREA.y+WORK_AREA.height;
export const ENTRANCE={x:1200,y:380};
export const BAR_GRID=Object.freeze({cell:104,topX:624,topY:470,rightX:1040,rightY:574});
export const PASSAGE=Object.freeze({x:416,y:426,width:208,height:206});
export const COUNTER_RETURN={id:'counter-return',rect:{x:40,y:470,width:376,height:104}};
export const WORK_SLOTS=Array.from({length:5},(_,i)=>({id:`slot-${i+1}`,label:`${i+1}`,x:378+i*76,y:742,rect:{x:340+i*76,y:650,width:76,height:60}}));
export const BAR_STATIONS=[
 // Historical counter-service fixture only; the playable game takes orders at seats.
 {id:'counter',legacy:true,label:'ORDER COUNTER',x:790,y:666,rect:{x:822,y:540,width:110,height:190}},
 {id:'glass',label:'GLASSES',x:230,y:655,rect:{x:100,y:620,width:100,height:70}},
 {id:'ice',label:'ICE',x:230,y:775,rect:{x:100,y:740,width:100,height:70}},
 {id:'work',label:'WORKSTATION',x:530,y:742,rect:{x:340,y:650,width:380,height:60}},
 {id:'materials',label:'INGREDIENTS',x:425,y:768,rect:{x:320,y:800,width:210,height:60}},
 {id:'sink',label:'SINK / DISCARD',x:675,y:768,rect:{x:600,y:800,width:150,height:60}},
 {id:'tap',label:'WATER TAP',x:845,y:768,rect:{x:810,y:800,width:70,height:60}},
];
export const BAR_SLOTS=[
 ...['seat-1','seat-2','seat-6','seat-7'].map((id,i)=>({id,kind:'bar',edge:'top',grid:{row:0,column:i},label:`BAR ${i+1}`,x:BAR_GRID.topX+(i+.5)*104,y:606,rect:{x:BAR_GRID.topX+i*104,y:470,width:104,height:104},customer:{x:BAR_GRID.topX+(i+.5)*104,y:445}})),
 ...['seat-8','seat-9','pos'].map((id,i)=>({id,kind:i===2?'terminal':'bar',edge:'right',grid:{row:i+1,column:4},label:i===2?'POS TERMINAL':`BAR ${i+5}`,x:BAR_GRID.rightX-34,y:626+i*104,rect:{x:BAR_GRID.rightX,y:574+i*104,width:104,height:104},...(i===2?{}:{customer:{x:BAR_GRID.rightX+137,y:626+i*104}})})),
];
export const BAR_SEATS=BAR_SLOTS.filter(t=>t.kind==='bar');
export const POS_TERMINAL=BAR_SLOTS.find(t=>t.kind==='terminal');
export const nearbyPOS=p=>inWorkArea(p)&&Math.hypot(p.x-POS_TERMINAL.x,p.y-POS_TERMINAL.y)<=28;
export const TABLE_SEATS=[200,620,1040].map((x,i)=>({id:`seat-${i+3}`,kind:'table',label:`TABLE ${i+1}`,x,y:272,rect:{x:x-80,y:166,width:160,height:74},customer:{x,y:136}}));
export const DINING_SEATS=[...BAR_SEATS,...TABLE_SEATS];
export function areaDistance(p,a){const r=a.rect;return Math.hypot(Math.max(r.x-p.x,0,p.x-r.x-r.width),Math.max(r.y-p.y,0,p.y-r.y-r.height));}
export const nearbyArea=(p,includeLegacy=false)=>BAR_STATIONS.filter(a=>(!a.legacy||includeLegacy)&&areaDistance(p,a)<=AREA_REACH).sort((a,b)=>areaDistance(p,a)-areaDistance(p,b)||Math.hypot(p.x-a.x,p.y-a.y)-Math.hypot(p.x-b.x,p.y-b.y))[0]||null;
export const nearbySlot=p=>WORK_SLOTS.filter(a=>areaDistance(p,a)<=AREA_REACH).sort((a,b)=>Math.hypot(p.x-a.x,p.y-a.y)-Math.hypot(p.x-b.x,p.y-b.y))[0]||null;
export const canServeSeat=(p,t)=>Math.hypot(p.x-t.x,p.y-t.y)<=(t.kind==='bar'?24:32)&&(t.kind==='bar'?inWorkArea(p):!inWorkArea(p));
export const nearbySeat=p=>DINING_SEATS.filter(t=>canServeSeat(p,t)).sort((a,b)=>Math.hypot(p.x-a.x,p.y-a.y)-Math.hypot(p.x-b.x,p.y-b.y))[0]||null;
export const COLLIDERS=[COUNTER_RETURN,...BAR_STATIONS.filter(t=>!t.legacy&&t.id!=='work'),...WORK_SLOTS,...BAR_SLOTS,...TABLE_SEATS];
export function canStandAt(p,radius=18){
 if(p.x<FLOOR.x+radius||p.x>FLOOR.x+FLOOR.width-radius||p.y<FLOOR.y+radius||p.y>FLOOR.y+FLOOR.height-radius)return false;
 return COLLIDERS.every(a=>areaDistance(p,a)+1e-8>=radius);
}
export function segmentClear(a,b,radius=18){
 const n=Math.max(1,Math.ceil(Math.hypot(b.x-a.x,b.y-a.y)/4));
 for(let i=0;i<=n;i++)if(!canStandAt({x:a.x+(b.x-a.x)*i/n,y:a.y+(b.y-a.y)*i/n},radius))return false;
 return true;
}
export function moveOnFloor(p,dx,dy,radius=18){
 const n=Math.max(1,Math.ceil(Math.max(Math.abs(dx),Math.abs(dy))/4));
 for(let i=0;i<n;i++){
  const x=Math.max(FLOOR.x+radius,Math.min(FLOOR.x+FLOOR.width-radius,p.x+dx/n));
  if(canStandAt({x,y:p.y},radius))p.x=x;
  const y=Math.max(FLOOR.y+radius,Math.min(FLOOR.y+FLOOR.height-radius,p.y+dy/n));
  if(canStandAt({x:p.x,y},radius))p.y=y;
 }
}
export function routePosition(route,progress){
 const lengths=route.slice(1).map((p,i)=>Math.hypot(p.x-route[i].x,p.y-route[i].y));let remaining=Math.min(1,Math.max(0,progress))*lengths.reduce((n,d)=>n+d,0);
 for(let i=0;i<lengths.length;i++){if(remaining<=lengths[i]){const t=lengths[i]?remaining/lengths[i]:1;return{x:route[i].x+(route[i+1].x-route[i].x)*t,y:route[i].y+(route[i+1].y-route[i].y)*t};}remaining-=lengths[i];}return route.at(-1);
}
// Public-aisle routes avoid all furniture and stay outside the work area.
export function customerRoute(t){
 if(t.edge==='right')return[ENTRANCE,{x:1190,y:380},{x:1190,y:t.customer.y},t.customer];
 if(t.kind==='table')return[ENTRANCE,{x:1200,y:320},{x:t.rect.x-36,y:320},{x:t.rect.x-36,y:t.customer.y},t.customer];
 return[ENTRANCE,{x:t.customer.x,y:380},t.customer];
}
