extends Node
## Optional direct native HTTP adapter. Credentials come from operator environment.
## Offline authored mode never uses this node. Reservations survive game resets.
signal completed(request_id: String,order_id: String,result: Dictionary)
var attempts=0
var reserved=0.0
var active_requests: Array=[]

func configured() -> bool:
	return OS.get_environment("SIPDIARY_API_KEY")!="" and OS.get_environment("SIPDIARY_MODEL")!="" and rates_valid()

func rates_valid() -> bool:
	for key in ["SIPDIARY_INPUT_USD_PER_MILLION","SIPDIARY_OUTPUT_USD_PER_MILLION"]:
		var value=OS.get_environment(key)
		if not value.is_valid_float() or not is_finite(float(value)) or float(value)<0: return false
	return true

func cancel_all():
	for http in active_requests:
		http.cancel_request(); http.queue_free()
	active_requests.clear()

func dispatch(request: Dictionary):
	if not configured(): completed.emit(request.request_id,request.encounter_id,{"reason":"provider-not-configured"}); return
	var input_rate=float(OS.get_environment("SIPDIARY_INPUT_USD_PER_MILLION"))
	var output_rate=float(OS.get_environment("SIPDIARY_OUTPUT_USD_PER_MILLION"))
	var reservation=(2400*input_rate+160*output_rate)/1000000.0
	if attempts>=84 or reserved+reservation>0.25:
		completed.emit(request.request_id,request.encounter_id,{"reason":"reservation-cap"}); return
	var safe_context={"customer":request.customer_id,"context":request.context,"decisions":request.decisions,"expressions":request.expressions}
	var prompt=JSON.stringify(safe_context)
	if prompt.to_utf8_buffer().size()+128>2400: completed.emit(request.request_id,request.encounter_id,{"reason":"input-cap"}); return
	attempts+=1; reserved+=reservation
	var body={"model":OS.get_environment("SIPDIARY_MODEL"),"store":false,"response_format":{"type":"json_object"},"max_completion_tokens":160,"messages":[{"role":"system","content":"Return JSON only: {\"decision\": one allowed decision, \"dialogue\": a brief present reaction}. For arrival/recommendation copy the matching expression exactly. For conversation react in character to the current choice. No history claims, numbers, prices, promises, free items, or changes to game state. Hard restrictions always apply."},{"role":"user","content":prompt}]}
	var http=HTTPRequest.new()
	add_child(http); active_requests.append(http); http.timeout=3.0; http.body_size_limit=16384
	http.request_completed.connect(func(status,code,_headers,data):
		active_requests.erase(http)
		var answer={"reason":"service-unavailable"}
		if status==HTTPRequest.RESULT_SUCCESS and code==200:
			var envelope=JSON.parse_string(data.get_string_from_utf8())
			if envelope is Dictionary:
				var usage=envelope.get("usage",{})
				var valid=usage is Dictionary and valid_count(usage.get("prompt_tokens"),2400) and valid_count(usage.get("completion_tokens"),160)
				var choices=envelope.get("choices",[])
				if valid and choices is Array and choices.size()==1 and choices[0] is Dictionary:
					var choice=choices[0]
					var msg=choice.get("message",{})
					var content=msg.get("content","") if msg is Dictionary else ""
					var selection=JSON.parse_string(content) if content is String else null
					if choice.get("finish_reason","")=="stop" and selection is Dictionary and selection.size()==2 and selection.get("decision","") in request.decisions and selection.get("dialogue") is String:
						answer={"reply":{"request_id":request.request_id,"customer_id":request.customer_id,"encounter_id":request.encounter_id,"state_version":request.state_version,"response_id":selection.decision,"referenced_event_ids":request.eventIds.duplicate(),"dialogue":selection.dialogue},"usage":{"model":OS.get_environment("SIPDIARY_MODEL"),"inputTokens":usage.prompt_tokens,"outputTokens":usage.completion_tokens,"costUsd":(usage.prompt_tokens*input_rate+usage.completion_tokens*output_rate)/1000000.0,"reservedUsd":reserved}}
				else: answer={"reason":"invalid-usage-or-output"}
		completed.emit(request.request_id,request.encounter_id,answer)
		http.queue_free())
	var error=http.request("https://api.openai.com/v1/chat/completions",["Content-Type: application/json","Authorization: Bearer "+OS.get_environment("SIPDIARY_API_KEY")],HTTPClient.METHOD_POST,JSON.stringify(body))
	if error!=OK:
		active_requests.erase(http); http.queue_free(); completed.emit(request.request_id,request.encounter_id,{"reason":"service-unavailable"})

func valid_count(value,cap: int) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value)==floor(float(value)) and value>=0 and value<=cap
