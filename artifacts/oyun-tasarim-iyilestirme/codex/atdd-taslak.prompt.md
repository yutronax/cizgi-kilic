ROLÜN: Kıdemli ürün/test mimarı. Aşağıdaki görev için ATDD belgesini (atdd.md) Türkçe olarak EKSİKSİZ yaz. Kod tabanını okuyabilirsin (read-only): godot/main.gd, blender/varliklar.py, godot/project.godot. Etkilenen fonksiyonları ve mevcut davranışı gerçek koddan çıkar; tahmin ettiğin yerleri "Assumptions"a yaz. Dosya değiştirme.

Görev (kullanıcının isteği): "köşede kamera tam üstünde olmalı ayrıca tasarım kötü — oyun tasarım ve mekanikleri için Manus'a ve Gemini'ye görev ver, kodu Codex yapsın."
task_slug: oyun-tasarim-iyilestirme
jira_id: yok — Jira bağlantısı bu oturumda yetkilendirilmemiş; jira-sync atlandı (bunu Jira Kaynağı bölümüne yaz).
threat_model: not-applicable — gerekçe: yeni bir kimlik doğrulama, dosya yükleme, ödeme, kişisel veri veya yeni HTTP ucu yok; değişiklik görsel/kamera katmanı. Ancak host'tan istemcilere yeni görsel olay RPC'leri eklenecekse, bunların yalnızca "authority" (host) tarafından çağrılabilir olması ve istemciden gelen kesim girdisinin mevcut menzil doğrulamasının korunması bir AC olarak yazılsın.

Araştırma raporları (oku, AC'lere dönüştür): artifacts/oyun-tasarim-iyilestirme/gemini.md ve artifacts/oyun-tasarim-iyilestirme/manus.md

Netleştirme cevapları (birebir kullan, yeniden yorumlama; her biri "(Codex tarafından yanıtlandı)" notuyla "Sorular ve Cevaplar"a işlensin): artifacts/oyun-tasarim-iyilestirme/codex/atdd-sorular.out.md
Not: proje bir git deposu DEĞİL; rollback için "ayrı commit" yerine özellik bayrakları + asset/betik yedeği (ör. assets_yedek/) öner.

Şablon: C:/Users/kuyus/.claude/skills/atdd/SKILL.md dosyasındaki "## ATDD Şablonu" bölümünün başlıklarını ve YAML frontmatter alanlarını AYNEN kullan (task_slug, jira_id, threat_model, priority, coverage_target, performance_target, memory_target, test_strategy{unit,integration,e2e toplam 100}, affected_modules).

Kurallar:
- Her AC Given-When-Then ve öncelik etiketli ([Critical]/[High]/[Medium]/[Low]); kamera kenar/köşe tepe görünümü [Critical].
- Davranış sözleşmesi tablosu: happy path, asset yüklenemez, bağlantı yok/kopar, efekt patlaması (performans sınırı), hızlı kenar gidip-gelme (histerezis), atılma ile kenara fırlama, istemci-host görsel tutarlılık, KISMİ BAŞARI (ör. bir glb yüklendi diğeri yüklenmedi), HİÇBİR ŞEY YAPILAMADI AMA HATA YOK (ör. kamera hedefi hesaplanamadı) satırları zorunlu; her satırda somut değer/davranış ve operatörün bunu nasıl fark edeceği (log satırı metni) yazılsın.
- Benchmark ölçülebilir (FPS, sıfır script hatası, kare görüntüsünde doğrulanacak maddeler listesi).
- Doğrulama yöntemi: godot --write-movie ile host(--host --demo)+istemci(--join 127.0.0.1) koşusu; köşe kamerasını test edebilmek için yeni bir test argümanı (ör. --demo-kose: host oyuncuyu bir köşeye yürütür) AC olarak önerilebilir.
- Kapsam dışı: ses, müzik, yeni düşman türleri, dalga sistemi.

Çıktı: YALNIZCA atdd.md içeriği (frontmatter dahil), başka açıklama yok.
