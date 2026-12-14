# F2.9 görev paketi — Godot EVREN HTTP isteği bağlanmıyor (Haiku, caveman full)

Kök: `C:\Users\kuyus\OneDrive\Belgeler\Masaüstü\fortnite`. ÖNCE `DURUM.md` oku.

## Belirti
Gerçek oyunda: `KOMUTAN_CAGRI wave=1` → `EVREN_HTTP_ERROR code=0 fallback=planner` (`godot/ai/evren_komutan.gd` ~92, `_gonder` ~261-265).
Aynı anahtar (`~/.config/evren/api_key`) + model `deepseek-v4.1-flash` + `https://evren-llmapi.ssyz.org.tr/v1/chat/completions` Python'dan ÇALIŞIYOR (`python -I ~/.claude/skills/ai-araclari/evren_ask.py -m deepseek-v4.1-flash "Sadece OK yaz."` → OK). Sorun Godot tarafında.
`response_code=0` Godot'da genelde isteğin hiç tamamlanmadığı demek; asıl bilgi `request_completed(result, ...)` içindeki **result** enum'unda (RESULT_CANT_CONNECT, RESULT_TLS_HANDSHAKE_ERROR, RESULT_TIMEOUT, RESULT_CANT_RESOLVE, RESULT_BODY_SIZE_LIMIT_EXCEEDED...).

## Teşhis (önce bunu yap, sonucu rapora yaz)
1. `grep -n "HTTPRequest\|request_completed\|timeout\|_http" godot/ai/evren_komutan.gd godot/main.gd` — HTTPRequest düğümü sahne ağacına ekleniyor mu (`add_child`)? Ağaçta değilse istek çalışmaz. `request()` dönüş değeri OK mı? timeout kaç sn?
2. Hata logunu genişlet: `EVREN_HTTP_ERROR code=<http> result=<result adı> wave=<n>` (anahtar/başlık ASLA loglanmaz).
3. Küçük bir teşhis betiği: `godot/tests/evren_canli.gd` (SceneTree, `-s` ile koşar): gerçek anahtarla tek istek atar, `result` + `response_code` + gövdenin ilk 200 karakterini yazar (anahtarı yazmaz), 60 sn bekler. Koş: `godot --headless --path godot -s res://tests/evren_canli.gd`. Bu betik normal test suite'ine EKLENMEZ (ağ ister).

## Düzeltme
Teşhise göre: HTTPRequest'i ağaca ekle / timeout 60 sn / TLS (`TLSOptions.client()`) / doğru başlıklar (`Content-Type: application/json`, `Authorization: Bearer <anahtar>`) / gövde boyut sınırı. Cevap gelince mevcut şema doğrulaması → `_komutan_uygula` yolu çalışmalı.
Birim testi: sahte (mock) `request_completed` ile result≠SUCCESS → log'da result adı; SUCCESS+geçerli JSON → strateji uygulanır.

## Kanıt
1. `evren_canli.gd` çıktısı: `result=SUCCESS code=200` + kısa gövde.
2. Gerçek oyun: host `godot --path godot --write-movie <TMP>/h.png --fixed-fps 10 --quit-after 1200 -- --host --demo`. Log: `EVREN_STRATEGY_APPLIED strategy=<X> wave=<n>` en az 1; `error|leak` yalnız beklenen ağ satırları dışında 0. `grep DUSUNCE | awk '{print $3}' | sort | uniq -c` dağılımı. Strateji değişince bir kareye BAK (HUD "Strateji: <X>"), `artifacts/yaratik-zihni/kanit/f29_host.png` olarak kopyala.
3. Demo 2. dalgaya ulaşmıyorsa, dalga 1 cevabı geldiğinde ilk dalgada da uygulanmasına izin VERME (ATDD: sonraki dalga) — onun yerine demo modunda dalga süresini kısalt ya da test için `--dalga-hizli` bayrağı ekle (yalnız --demo ile).

## Kurallar
Silme yok; `godot/main.gd` ≥ 1717 satır; satır sonlarını değiştirme; `# Uyarlandı:` notu; 3 test koşusu FAIL 0; kapı GEÇTİ (`git worktree add ../f29-once HEAD` + `python -I ~/.claude/skills/referans-kod/kontrol.py --proje godot --yedek ../f29-once/godot --repolar artifacts/samuray-yaratik/referans/repolar --repolar artifacts/oyun-tasarim-iyilestirme/referans/repolar --repolar artifacts/dojo-3-tus/referans/repolar`, sonra worktree kaldır). Anahtar hiçbir dosyaya/loga girmez. COMMIT/PUSH YAPMA. Rapor: `artifacts/yaratik-zihni/f29-rapor.md` (teşhis: result adı ve kök neden; düzeltme; kanıtlar). DURUM.md F2.9 + Günlük.
