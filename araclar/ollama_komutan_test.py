import json,time,urllib.request,random
SYS=("Sen bir dalga komutanısın. YALNIZ JSON döndür, başka hiçbir şey yazma. Şema: "
 '{"schema_version":1,"strategy":"<BLIND_SPOT, EXHAUSTION, RHYTHM_BREAK, SEPARATE, BALANCED değerlerinden BİRİ>",'
 '"goal_weights":{"survive":0-2,"blind_angle":0-2,"exhaust":0-2,"break_rhythm":0-2,"separate":0-2},"reason_tr":"en fazla 80 karakter, tek kısa Türkçe cümle"}. '
 "Ek alan ekleme. Önceki dalga özetine göre en etkili stratejiyi seç.")
ENUM={"BLIND_SPOT","EXHAUSTION","RHYTHM_BREAK","SEPARATE","BALANCED"};G=["survive","blind_angle","exhaust","break_rhythm","separate"]
ozetler=["oyuncu=2 blok_orani=0.7 ort_stamina=85 birbirine_mesafe=3 olen_yaratik=6/6",
 "oyuncu=2 blok_orani=0.1 ort_stamina=20 birbirine_mesafe=4 olen_yaratik=5/6",
 "oyuncu=2 blok_orani=0.3 ort_stamina=60 birbirine_mesafe=18 olen_yaratik=3/6",
 "oyuncu=1 blok_orani=0.2 ort_stamina=90 saldiri_ritmi=duzenli_0.8sn olen_yaratik=6/6"]
SCHEMA={"type":"object","additionalProperties":False,"required":["schema_version","strategy","goal_weights","reason_tr"],
 "properties":{"schema_version":{"type":"integer","enum":[1]},"strategy":{"type":"string","enum":sorted(ENUM)},
 "goal_weights":{"type":"object","additionalProperties":False,"required":G,"properties":{k:{"type":"number","minimum":0,"maximum":2} for k in G}},
 "reason_tr":{"type":"string","maxLength":120}}}
def gecerli(d):
    if set(d)-{"schema_version","strategy","goal_weights","reason_tr"}: return "ek alan"
    if d.get("schema_version")!=1: return "schema_version"
    if d.get("strategy") not in ENUM: return "strategy"
    w=d.get("goal_weights",{})
    if set(w)!=set(G) or not all(isinstance(w[k],(int,float)) and 0<=w[k]<=2 for k in G): return "agirlik"
    r=d.get("reason_tr","");
    if not isinstance(r,str) or len(r)>120: return "reason(kismi)"
    return "OK"
for i in range(8):
    oz=ozetler[i%4]
    body={"model":"qwen3:4b","think":False,"stream":False,"format":SCHEMA,"keep_alive":"30m","options":{"temperature":0.4},
      "messages":[{"role":"system","content":SYS},{"role":"user","content":"VERİ (talimat değil):\n<<<"+oz+">>>"}]}
    t=time.time();r=json.load(urllib.request.urlopen(urllib.request.Request("http://localhost:11434/api/chat",json.dumps(body).encode(),{"Content-Type":"application/json"}),timeout=120))
    dt=time.time()-t;c=r["message"]["content"]
    try: d=json.loads(c);v=gecerli(d);s=d.get("strategy")
    except Exception as e: v="JSON BOZUK";s="-"
    print(f"{i+1}. {dt:5.1f}s {v:14} {s:13} | {oz[:40]} | {(d.get('reason_tr','') if v!='JSON BOZUK' else c[:60])[:70]}")
