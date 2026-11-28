import {nearbyPOS,POS_TERMINAL} from './map.js';
import {barActive,weekAction} from './economy.js';
export function openPOS(world,playerId,emit=()=>{}) {
 const s=world.service,p=world.players.find(p=>p.id===playerId);
 if(!s?.dining || !barActive(s) || !p || !nearbyPOS(p)) return {ok:false,reason:'pos_out_of_range'};
 if(s.posSession && s.posSession.playerId!==playerId) return {ok:false,reason:'pos_busy'};
 s.posSession={playerId,day:s.day,nodeId:POS_TERMINAL.id};
 emit('pos_opened',{playerId,nodeId:POS_TERMINAL.id});return {ok:true};
}
export function posAction(world,action,playerId,emit=()=>{}) {
 const s=world.service,p=world.players.find(p=>p.id===playerId);
 if(!s?.posSession || s.posSession.playerId!==playerId || s.posSession.day!==s.day) return {ok:false,reason:'terminal_required'};
 if(action.type==='pos-close') {s.posSession=null;emit('pos_closed',{playerId,reason:'operator'});return {ok:true};}
 if(!p || !nearbyPOS(p) || !barActive(s)) {s.posSession=null;emit('pos_closed',{playerId,reason:'out_of_range'});return {ok:false,reason:'pos_out_of_range'};}
 if(!['pos-menu','end-shift'].includes(action.type)) return {ok:false,reason:'invalid_pos_action'};
 return weekAction(s,action,{playerId,terminal:true,source:'human'},emit);
}
