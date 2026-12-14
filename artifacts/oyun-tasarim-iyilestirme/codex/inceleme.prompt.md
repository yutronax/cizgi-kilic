ROLÜN: pipeline'ın `red-team` adımı — bağımsız inceleme. Kodu DEĞİŞTİRME. artifacts/oyun-tasarim-iyilestirme/atdd.md, plan.md, code_diff.md ve godot/*.gd, godot/tests/calistir.gd, blender/varliklar.py dosyalarını incele. Önceki sürüm yedek/oncesi-tasarim/ altında (karşılaştırma için).

Doğrulama sonuçları (Claude çalıştırdı):
- Headless testler: 42/42 PASS, çıkış 0.
- Blender modelleri sorunsuz üretildi; Godot import hatasız.
- Host(--host --demo --demo-kose)+istemci(--join --demo) --write-movie koşusu: çalışma sırasında script hatası yok. Köşede kamera tepeye çıkıyor, merkeze dönünce normal açıya iniyor. Çıkışta (--quit-after) "N RID allocations ... leaked at exit", "25 ObjectDB instances were leaked at exit" hataları var.
- Görsel gözlem: renk paleti soluk/mor-gri, zemin koyu; görüş konisi arena dışına taşıyor; köşe tepe görünümünde oyuncu ekranın alt kenarına yakın kalıyor (merkezde değil).

İncele (8 alan: security, correctness, architecture, maintainability, performance, reliability, readability, gereksiz karmaşıklık) + kapsam ve risk. Özellikle: host otoritesi/menzil doğrulaması korunmuş mu, görsel RPC'ler authority-only mi, hit-stop simülasyonu durduruyor mu, mevcut özellikler (kol IK, eklem sınırı, atılma, görüş konisi, X kombo, --demo) bozulmuş mu, çıkıştaki sızıntıların nedeni.

Çıktı: artifacts/oyun-tasarim-iyilestirme/red_team.json'a YAZMA (read-only'sin); bunun yerine yanıtında JSON ver: {"bulgular":[{"alan","ciddiyet":"critical|high|medium|low","dosya","satir","ozet","oneri"}],"karar":"gecti|duzeltme-gerekli"} ve altına 5 satırlık Türkçe özet.
