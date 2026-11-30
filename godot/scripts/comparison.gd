extends RefCounted
## Operator-supplied comparison inputs. Ordinary setup uses natural timing.
const MAX_DELAY_MS = 3000

static func parse(raw) -> Dictionary:
	if not raw is Dictionary or raw.keys().any(func(key): return not key in ["scenarioSeed","delayScheduleSeed","delaySamplesMs","pairId","conditionOrder"]): return {}
	if not integer_in(raw.get("scenarioSeed"),0,4294967295) or not integer_in(raw.get("delayScheduleSeed"),0,4294967295): return {}
	var samples=raw.get("delaySamplesMs",[])
	if not samples is Array or samples.is_empty() or not samples.all(func(value): return integer_in(value,1,MAX_DELAY_MS)): return {}
	var pair_id=raw.get("pairId","")
	var id_pattern=RegEx.new()
	id_pattern.compile("^[A-Za-z0-9_-]{0,32}$")
	if not pair_id is String or id_pattern.search(pair_id)==null: return {}
	var position=raw.get("conditionOrder")
	if position!=null and not integer_in(position,1,2): return {}
	return {"scenarioSeed":int(raw.scenarioSeed),"delayScheduleSeed":int(raw.delayScheduleSeed),"delaySamplesMs":samples.map(func(value): return int(value)),"pairId":pair_id,"conditionOrder":int(position) if position!=null else null}

static func integer_in(value,low: int,high: int) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value)==floor(float(value)) and value>=low and value<=high

static func delay_ms(settings: Dictionary,day: int,arrival: int,kind: String,turn: int) -> int:
	var key=JSON.stringify([settings.delayScheduleSeed,day,arrival,kind,turn])
	var index=key.sha256_buffer().decode_u32(0)%settings.delaySamplesMs.size()
	return settings.delaySamplesMs[index]
