import {FLOOR,canStandAt,segmentClear} from './map.js';
const CELL=20,RADIUS=18;
const points=[],index=new Map(),graph=[];
for(let y=FLOOR.y+RADIUS,row=0;y<=FLOOR.y+FLOOR.height-RADIUS;y+=CELL,row++)for(let x=FLOOR.x+RADIUS,col=0;x<=FLOOR.x+FLOOR.width-RADIUS;x+=CELL,col++){
 const p={x,y,col,row};if(canStandAt(p)){index.set(`${col},${row}`,points.length);points.push(p);}
}
for(const p of points)graph.push([-1,0,1].flatMap(dx=>[-1,0,1].flatMap(dy=>{
 if(!dx&&!dy)return[];const id=index.get(`${p.col+dx},${p.row+dy}`);return id!==undefined&&segmentClear(p,points[id])?[{id,cost:Math.hypot(dx,dy)*CELL}]:[];
})));
function nearest(p){
 const col=Math.round((p.x-FLOOR.x-RADIUS)/CELL),row=Math.round((p.y-FLOOR.y-RADIUS)/CELL),candidates=[];
 for(let dx=-2;dx<=2;dx++)for(let dy=-2;dy<=2;dy++){const id=index.get(`${col+dx},${row+dy}`);if(id!==undefined)candidates.push({id,distance:Math.hypot(p.x-points[id].x,p.y-points[id].y)});}
 return candidates.sort((a,b)=>a.distance-b.distance).find(c=>segmentClear(p,points[c.id]))?.id;
}
const fields=new Map();
function field(target){
 const key=`${target.x},${target.y}`;if(fields.has(key))return fields.get(key);
 const goal=nearest(target);if(goal===undefined)return null;
 const distance=new Float64Array(points.length).fill(Infinity),next=new Int32Array(points.length).fill(-1),heap=[];
 const push=(id,cost)=>{let i=heap.length;heap.push({id,cost});while(i){const p=(i-1)>>1;if(heap[p].cost<=cost)break;heap[i]=heap[p];i=p;}heap[i]={id,cost};};
 const pop=()=>{const first=heap[0],last=heap.pop();if(heap.length){let i=0;while(i*2+1<heap.length){let c=i*2+1;if(c+1<heap.length&&heap[c+1].cost<heap[c].cost)c++;if(heap[c].cost>=last.cost)break;heap[i]=heap[c];i=c;}heap[i]=last;}return first;};
 distance[goal]=0;push(goal,0);
 while(heap.length){const n=pop();if(n.cost!==distance[n.id])continue;for(const e of graph[n.id]){const cost=n.cost+e.cost;if(cost<distance[e.id]){distance[e.id]=cost;next[e.id]=n.id;push(e.id,cost);}}}
 const result={next,distance,goal};if(fields.size>=64)fields.delete(fields.keys().next().value);fields.set(key,result);return result;
}
export function findPath(start,target){
 if(!canStandAt(start)||!canStandAt(target))return[];
 if(segmentClear(start,target))return[{x:target.x,y:target.y}];
 const f=field(target);let id=nearest(start);if(!f||id===undefined||!Number.isFinite(f.distance[id]))return[];
 const path=[];for(let n=0;n<points.length;n++){path.push({x:points[id].x,y:points[id].y});if(id===f.goal)break;id=f.next[id];if(id<0)return[];}
 path.push({x:target.x,y:target.y});return path;
}
export function navigationWaypoint(start,target){
 if(segmentClear(start,target))return target;
 const path=findPath(start,target);for(let i=Math.min(12,path.length-1);i>=0;i--)if(segmentClear(start,path[i])&&Math.hypot(start.x-path[i].x,start.y-path[i].y)>1)return path[i];return null;
}
