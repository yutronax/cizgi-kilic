# Manus — yeni ATDD/pipeline akışı (atdd-pipeline-raporu.md)

Tek geliştirici için ATDD ve kodlama hattı
Karar özeti
Claude Code orkestratör olarak kalır; kod ve test dosyalarını üretmez. Codex planlar, testleri ve uyarlama kodunu yazar. Testler ise Codex'in sandbox'ında değil, Godot ve Blender'ın kurulu olduğu Windows çalışma kopyasında tek bir doğrulanabilir test komutuyla çalışır. Başarısızlıkta ham günlük ve ortam bilgisi dosyaya alınır; özet Codex'e bir kez verilir. Test çalıştırıcısı veya raporlama adımı hata verirse sonuç BAŞARISIZ sayılır, hiçbir belirsiz durum başarıya yükseltilmez.
Akışın ana değişikliği, işin başında küçük/büyük sınıflandırması; araştırma, lisans ve test edilebilirlik kapıları; Jira ile yedek için fail-closed davranışı; her aşamanın makinece doğrulanabilen dosya ve sonuç üretmesidir. Harici modelleri her aşamaya eklemek yerine yalnız eksik uzmanlık veya bağımsız ikinci görüş gerektiğinde kullanın.
Roller ve ortak dosya düzeni
•
Claude Code: İş akışını yürütür, soruları kullanıcıya yöneltir, dosyaları ve kapıları denetler. Kod/test dosyası yazmaz ve testlerin geçtiğini kendisi varsaymaz.
•
Codex CLI (low): Onaylı sözleşmeden plan, test taslağı ve lisanslı referanslardan uyarlama üretir. Çalıştırma ortamı Godot/Blender gerektiriyorsa yereldeki test sonucunu girdi olarak alır.
•
Windows yerel doğrulayıcı: Godot, Blender, linter, test koşucusu ve kapı betiklerini çalıştırır. Komutlar sabitlenmiş ve repo içinde belgelenmiş olmalıdır.
•
Harici araştırma araçları: Gemini/Manus GitHub keşfi; gh yerel doğrulaması. EVREN, Gemini, ChatGPT veya Perplexity belirli araştırma/ikinci görüş görevleri için seçilir. Aynı soruyu beş sisteme birden göndermeyin. Claude yalnız yapılandırılmış özeti okur.
•
Jira: Issue numarasıyla iş kimliği. Jira erişimi yoksa Jira adımı atlanmaz; iş bloke edilir veya açıkça tanımlı çevrimdışı istisna kaydı gerekir.
Her iş için work/<slug>/ altında bu dosyaları tutun: request.md, questions.md, atdd.md, threat-model.md, research.md, sources.lock.json, plan.md, test-plan.md, test çıktısı test-results/, verification.md, red-team.md, decision-log.md. Geçici yedekler repo dışındaki backups/<slug>/<timestamp>/ içinde oluşturulur. Klasör isimleri örnektir; ekipte tek bir adlandırma seçilip sabitlenmelidir.
Adım adım akış
0. Giriş, hızlı yol sınıflandırması ve dal/çalışma alanı
•
Sorumlu/araç: Claude; Git ve küçük bir pipeline betiği.
•
Girdi: Kullanıcı isteği, repo durumu, mevcut issue ve değişen dosya sayısı.
•
İş: Slug oluştur. Kirli çalışma ağacı veya çözülmemiş değişiklik varsa dur. İşi küçük, normal veya yüksek risk olarak etiketle. Küçük iş; tek modül, dış arayüz/veri şeması değişikliği yok, ağ/kimlik/para/veri silme yok, çok oyunculu otorite veya eşzamanlılık davranışı değişmiyor ve geri alma basit ise seçilebilir.
•
Çıktı: work/<slug>/request.md, iş sınıfı ve decision-log.md başlangıcı.
•
Geçiş kapısı: Slug benzersiz; repo temiz veya değişiklikler sahiplenilmiş; iş sınıfı gerekçeli.
•
Hata: Belirsiz değişiklik sahipliği ya da büyük/riskli kapsam varsa hiçbir dosya değiştirme; kullanıcıya kapsamı netleştir.
1. Jira kimliği ve güvenli başlangıç yedeği
•
Sorumlu/araç: Claude; Jira entegrasyonu/CLI ve Git.
•
Girdi: Slug, repo ve issue.
•
İş: Jira issue yarat/bağla ve erişimi doğrula. Başlangıçta git commit/hash, branch, çalışma ağacı durumu ve yedek manifesti al. Yedek klasörünü mkdir ile çakışmada hata verecek şekilde oluştur; üzerine yazma yok. Kopya gerekiyorsa benzersiz zaman damgalı klasöre kopyala ve dosya hash'lerini manifestte tut.
•
Çıktı: request.md içinde Jira URL/ID; backups/<slug>/<timestamp>/manifest.json ve decision-log.md kaydı.
•
Geçiş kapısı: Jira okuma/yazma yetkisi doğrulandı (veya onaylı çevrimdışı istisna mevcut); yedek manifesti ile git referansı mevcut; yedek hedefi önceden var değil.
•
Hata: Jira yetkisiz, issue bulunamıyor veya yedek doğrulaması başarısızsa BLOCKED. Sessizce atlama yok. Yedek başarısızken kaynak dosyaya dokunma.
2. ATDD keşfi ve gereksinim soruları
•
Sorumlu/araç: Claude kolaylaştırır; Codex low ilk taslak/boşluk analizi yapar. Kullanıcı iş davranışını onaylar. Karmaşık teknik belirsizlikte yalnız ilgili dış araç ikinci görüş verir.
•
Girdi: request.md, ilgili kod ve issue.
•
İş: Kullanıcının mesajında açıkça karara bağlanmış noktaları ayır; tekrar sorma. Eksikse kısa ve kümelenmiş sorular sor. Normal/yüksek işte amaç 8–12 konu başlığıdır: persona, hedef, happy path, edge case, davranış sözleşmesi, başarı ölçütü, kapsam dışı, bağımlılıklar, performans/güvenlik, rollback, onay sahibi, test kapsamı. Soruların sayısı değil, kararların netliği kapıdır. Küçük işte yalnız eksik kritik noktalar sorulur.
•
Codex'e devredilebilecekler: Mevcut koddan varsayımları ve açık soruları bulma, mevcut davranışı özetleme. Codex, kullanıcı adına ürün kararını kesinleştiremez.
•
Çıktı: questions.md; kabul edilmiş kararlar atdd.md içine taşınır.
•
Geçiş kapısı: Açık kalan her sorunun sahibi ve çözüm zamanı belirli; ürün davranışı gerektiren sorular kullanıcıca yanıtlı. Model tahmini kullanıcı onayı yerine geçmez.
•
Hata: Cevap alınmayan nokta kapsamı, güvenliği veya veri kaybını etkiliyorsa dur. Düşük etkili varsayım ise açıkça atdd.md içinde varsayım olarak işaretlenip onaya sunulur.
3. Davranış sözleşmesi ve ATDD onayı
•
Sorumlu/araç: Codex atdd.md taslağını yazar; Claude dosyayı şartlara göre denetler; kullanıcı onaylar.
•
Girdi: request.md, questions.md, Jira kabul kriterleri.
•
İş: Tabloda en az şu durumları somutlaştır: happy path; geçersiz girdi; kaynak yok; yetkisiz; dış bağımlılık hatası; zaman aşımı; kısmi başarı; hiçbir şey yapılamadı ama hata yok. Her satırda tetikleyici, gözlenebilir dönüş/oyun davranışı, yan etki, beklenen log/telemetri ve test kanıtı bulunmalı. Godot çok oyunculu işinde istemci/host otoritesi, tekrar deneme/idempotency, bağlantı kopması ve eşzamanlı istekleri ilgiliyse açıkça yaz.
•
Çıktı: Taslak atdd.md; kullanıcı onayı ve tarih/hash decision-log.md içinde.
•
Geçiş kapısı: Tüm uygulanabilir sözleşme satırları doldurulmuş; kapsam dışı, başarı ölçütü, rollback ve onay sahibi açık; threat-model tetikleyicileri taranmış; kullanıcı hard-stop onayı verilmiş.
•
Hata: Eksik davranış veya onay yoksa planlamaya geçme. Claude yalnız eksikleri işaretler, Codex taslağı düzeltir.
4. Tehdit modeli ve referans kod araştırması
Bu iki iş, onaylanmış sözleşmeden sonra paralel yürüyebilir. Kod yazımından önce ikisi de tamamlanır.
4A — Tehdit modeli
•
Sorumlu/araç: Claude kontrol listesi; Codex düşük seviyeli bileşen/veri akışı envanteri çıkarabilir; güvenlik ikinci görüşü gerekiyorsa seçilmiş EVREN/Gemini/ChatGPT/Perplexity.
•
Girdi: Onaylı atdd.md, ilgili sistem tasarımı ve etkilenen dosyalar.
•
İş: Ağ, çok oyunculu güven/otorite, kimlik/izin, kullanıcı girdisi, gizli bilgi, dış servis, dosya/varlık yükleme, ekonomi/ödeme veya kalıcı veri tetikleyicilerini kontrol et. Etkilenen tehditler, azaltım ve testleri kaydet.
•
Çıktı: threat-model.md.
•
Geçiş kapısı: Tetikleyici taraması tamam; her önemli risk için azaltım, kabul eden kişi veya kapsam dışı gerekçesi var. Güvenlik riski boş bırakılmışsa blokla.
•
Hata: Belirsiz güven sınırı veya kritik açıklıkta kodlama başlamaz.
4B — Açık kaynak referansı bulma ve lisansı doğrulama
•
Sorumlu/araç: Gemini veya Manus keşif; gh ve git ile yerelde doğrulama; lisans dosyası ve gerektiğinde hukuki/kurumsal politika sahibi incelemesi.
•
Girdi: Kabul edilmiş davranış, teknoloji/versiyon kısıtları, atdd.md.
•
İş: Önce GitHub'da aynı mekanik/benzer uygulama ara. Repo URL, commit SHA, alt dizin/dosya, lisans SPDX, lisans dosyası hash'i ve indirme tarihi sources.lock.json içinde kaydet. gh repo view/git ile repo ve commit doğrula; lisansı dosyadan kontrol et. MIT/Apache-2.0/CC0 dışındaki veya belirsiz lisanslı kaynak kullanılmaz. Apache-2.0 NOTICE/attribution koşullarını da koru. CC0 kod dışı örneklerde yerel politika uyumunu ayrıca değerlendir.
•
Önemli kural: “Sıfırdan kod yok” yaklaşımı, referans bulmayı zorunlu kılar; fakat rastgele veya uyumsuz kodu almayı gerektirmez. Uygun referans yoksa BLOCKED; kullanıcı açıkça istisna onayı vermedikçe Codex'ten sıfırdan uygulama istenmez.
•
Çıktı: research.md, sources.lock.json, third_party/ altında indirilen kaynak veya salt okunur cache; lisans metni/NOTICE saklama.
•
Geçiş kapısı: Kaynak erişilebilir ve commit sabitlenmiş; lisans izinli ve doğrulanmış; sürüm ve bağımlılıklar uyumlu; hangi mekanizmanın uyarlanacağı açıklanmış.
•
Hata: gh doğrulaması, lisans veya erişim başarısızsa kaynak kullanılmaz. Aynı mekanik için başka aday araştırılır; yoksa kullanıcıya istisna kararı sorulur.
5. Plan ve izlenebilirlik matrisi
•
Sorumlu/araç: Codex low plan.md yazar; Claude gereksinim ve risk izlenebilirliğini kontrol eder.
•
Girdi: Onaylı atdd.md, threat-model.md, sources.lock.json, repo mimarisi.
•
İş: Her gereksinimi dosya/modül, test adı, referans kaynağı ve kabul kanıtıyla eşle. Dosya değişiklik listesi, sıra, bağımlılık, migrasyon, rollback, test komutları ve beklenen test sayısını yaz. Referans bulunmayan davranış için plan adımı oluşturma; istisna onayı gerekir.
•
Çıktı: plan.md, test-plan.md.
•
Geçiş kapısı: Her kabul ölçütünün test/kanıt karşılığı var; değişikliklerin tamamı kaynak ve dosyaya bağlı; yerel Windows test komutları çalıştırılabilir; kapsam büyümesi için onay var.
•
Hata: Test edilemeyen ölçüt, bulunmayan referans veya çalıştırma ortamı belirsizse planı düzelt; uygulamaya geçme.
6. Test öncelikli uygulama
•
Sorumlu/araç: Codex low testleri ve uyarlama kodunu yazar; Claude orkestre eder. Superpowers TDD yalnız disiplin/yönlendirme katmanı olarak kullanılabilir.
•
Girdi: Onaylı plan, sources.lock.json, kaynak kod ve lisanslı referans.
•
İş sırası: (1) Codex testleri yazar. (2) Windows/Godot test koşucusu değişiklik öncesi aynı testlerin RED olduğunu kanıtlar. (3) Codex yalnız sabitlenmiş referans içeriğinden uyarlama yapar. (4) Her değiştirilmiş/eklenmiş fonksiyona # Uyarlandı: <repo>@<sha>/<dosya> (MIT|Apache-2.0|CC0) gibi doğrulanabilir not ekler. Dosya düzeyinde lisans/NOTICE yükümlülüğünü de korur. Test, araç yapılandırması gibi fonksiyon olmayan dosyalara kuralı gelişigüzel uygulamayın; kural kapsamını açık tanımlayın.
•
Çıktı: Test/kod diff'i; test-results/red.json; referans kaydı.
•
Geçiş kapısı: RED sonucu gerçek test başarısızlığıdır, koşucu çökmesi değildir; adaptasyon kaynağı kilit dosyasıyla eşleşir; not denetimi geçer; kullanıcı onaylı kapsam dışına çıkılmamıştır.
•
Hata: Test koşucusu çökerse RED kanıtı sayılmaz. Kod test edilmeden GREEN aşamasına geçmez. Kaynakla ilişkilendirilemeyen yeni mantık engellenir.
7. Yerel doğrulama, hata geri beslemesi ve GREEN
•
Sorumlu/araç: Claude komutları başlatır; Windows yerel betikleri çalıştırır; Codex hatayı düzeltir. Codex sandbox'ında Godot çalıştırmaya güvenilmez.
•
Girdi: Kod/test diff'i, sabitlenmiş test komutları, Godot/Blender sürüm bilgisi.
•
İş: Her koşu temiz süreçte çalışır. Betik önce sürüm ve bağımlılıkları doğrular, sonra testleri çalıştırır, çıkış kodu, stdout/stderr, süre, test sayısı, başarısızlık sayısı ve rapor dosyasını alır. Koşucu çıktısı yoksa veya rapor eksikse başarısız say. Ham günlük test-results/run-<id>.log, makinece okunur sonuç test-results/run-<id>.json olur. Codex'e ham günlüğün ilgili bölümü, komut, commit/diff hash'i ve ortam sürümü bir hata paketi olarak verilir. Aynı hatada en fazla bir teşhis-düzeltme turu; sonra yeni başarısızlık raporu ve insan kararı. Sınırsız ping-pong yok.
•
Çıktı: Her çalıştırma için test JSON/log; verification.md taslağı.
•
Geçiş kapısı: Her zorunlu suite çalıştı; exit code sıfır; runner_status=completed; sıfır test başarısızlığı; minimum test sayısı ve rapor var; önceden başarısız olan ilgili test GREEN oldu. runner_status=crashed|timeout|missing daima başarısız.
•
Hata: Tek kontrollü düzeltme turundan sonra hâlâ başarısızsa BLOCKED; kapsamı küçültme veya testi atlama Claude tarafından yapılamaz. Kullanıcıya hata paketiyle eskale et.
8. Refactor, bağımsız doğrulama ve red-team
•
Sorumlu/araç: Codex refactor önerip uygular; yerel koşucu testleri yeniden çalıştırır; Claude denetler; gerekirse harici model ikinci görüş verir.
•
Girdi: GREEN diff, test raporları, atdd.md, threat modeli.
•
İş: Refactor yalnız davranış değişmeden yapılır ve bütün testler yeniden çalışır. Red-team incelemesini 8 alanda kaydet: (1) gereksinim/atlanan durum, (2) güvenlik/izin, (3) istemci-host otoritesi ve çok oyunculu exploit, (4) hata/zaman aşımı/kısmi başarı ve idempotency, (5) eşzamanlılık/yarış ve performans, (6) kaynak/lisans/NOTICE, (7) test kalitesi ve koşucu güvenilirliği, (8) log/gözlemlenebilirlik, rollback ve veri kaybı.
•
Çıktı: red-team.md, nihai verification.md.
•
Geçiş kapısı: Her alanda bulgu veya “uygulanamaz” gerekçesi; yüksek/kritik bulgu çözülmüş ya da kullanıcı tarafından açıkça kabul edilmiş; son refactor sonrası bütün kapılar yeniden yeşil.
•
Hata: Açık yüksek/kritik bulguda commit yok. Refactor testi bozarsa önceki doğrulamaya dönülür ve yeniden çalıştırılır.
9. Commit, Jira kapatma ve postmortem
•
Sorumlu/araç: Claude kontrol eder, git commit'i yetki verilen otomasyon/kişi yapar; Codex dosya yazmazsa postmortem taslağını da üretebilir. Jira güncellemesi Claude/CLI.
•
Girdi: Tüm yeşil raporlar, temiz diff incelemesi, issue ID.
•
İş: Kaynak notları, lisans dosyaları, test kanıtı ve yedek hash'lerini commit öncesi kontrol et. Commit mesajına issue ID ekle. Jira'ya commit SHA, test sonucu ve kapanış notu yaz. Kısa postmortem'de beklenen/gerçekleşen, öğrenilen ve süreç iyileştirmesi kaydedilir.
•
Çıktı: Commit SHA; güncel Jira kaydı; postmortem.md; decision-log.md tamamlanır.
•
Geçiş kapısı: Commit öncesi tüm zorunlu kontroller yeşil; commit SHA mevcut; Jira güncellemesi doğrulanmış veya ayrıca bloke kaydı açılmış.
•
Hata: Jira kapanışı başarısızsa commit'i silme/geri alma yok; issue açık bırakılır ve hata kaydedilir. Önceden onaylı offline kapanış süreci yoksa iş tamamlandı diye işaretlenmez.
Birleştirme, paralellik ve hızlı yol
Güvenli paralellik: ATDD hard-stop onayından sonra tehdit modeli ve referans araştırması birbirinden bağımsız yürüyebilir. ATDD taslağı hazırlanırken Codex mevcut kod/bağımlılık envanterini çıkarabilir; ancak kullanıcı yanıtı yerine geçemez. Yeşil testten sonra red-team ile bağımsız lisans/diff kontrolü farklı gözlemcilerce paralel yapılabilir. Sonuçlar commit kapısından önce birleştirilir.
Birleştirilebilir adımlar: Sorular ve gereksinim boşluk analizi tek bir keşif oturumunda toplanabilir. Jira issue bağlantısı ve yedek/manifest tek başlangıç kapısı altında yönetilir, fakat ayrı alt kontroller olarak raporlanır. Refactor sonrası verify tek yerel komutla tekrarlanabilir. Red-team ve son doğrulamayı tek rapor dosyasında tutabilirsiniz; kararları ayrı başlıklar olsun.
Atlanabilir veya kısaltılabilir: Küçük işte tam 8–12 soru, ayrı postmortem toplantısı, çoklu dış model ikinci görüşü ve geniş tehdit modeli atlanabilir; yine de kısa ATDD, ilgili güvenlik tetikleyici kontrolü, referans/lisans kapısı, test, yedek, Jira, diff ve commit kapıları kalır. Salt belge/yorum değişikliğinde kod testleri yerine markdown/link/lint kontrolü kullanılır. Hızlı yol; tek modül, dış davranış değişmiyor, ağ/kimlik/veri şeması/çok oyunculu otorite değişmiyor, test eklemek basit ve rollback kolay ise uygulanır. Bu koşullardan biri bozulursa normal hatta dönülür.
Asla atlanmayan kapılar: Jira/istisna kaydı; güvenli yedek veya geri dönüş referansı; lisans doğrulaması ve kaynak notu; gerçek koşucu tamamlandı kanıtı; kapsam ve diff incelemesi; başarısız koşucunun başarısız sayılması; kullanıcı ATDD onayı (iş davranışı değişiyorsa).
Eklenti ve skill yerleşimi
Eklenti/skill
	
Kullanılacağı yer
	
Sınır ve çakışma yönetimi


Karpathy Skills
	
Codex/Claude proje kuralları; plan ve kod incelemesi öncesi
	
Kuralların tek sahibi CLAUDE.md veya AGENTS.md olsun. İki dosyada aynı kuralları farklı yazmayın. Eklentinin ürettiği kural dosyasını ana dosyaya seçerek taşıyın; otomatik eklemeleri diff incelemesinden geçirin.


claude-mem
	
Claude oturumları arasında proje kararları ve kısa bağlam
	
Kodun/ATDD'nin otoritatif kaynağı değildir. Hafızada sır, token, kişisel veri tutmayın. Repo dosyalarıyla çelişirse güncel atdd.md ve Git kazanır.


i-have-adhd
	
İstekleri önce yanıtla, adımları kısa sun, sonraki eylemi belirginleştir
	
Caveman ile kısalık yönünden çakışabilir. Tek bir “cevabı önce ver, ardından yalnız gerekli adım” biçimi kullanın; aynı cevabı iki skill iki kez kısaltmasın. Kullanıcıya sorulan ATDD sorularını aşırı budayıp gereksinimi düşürmesine izin vermeyin.


addyosmani/agent-skills
	
Plan, test tasarımı, kod kalitesi ve PR/diff inceleme
	
Superpowers planlama/TDD'si ve ECC kalite becerileriyle görev çakışması olabilir. Yetki matrisi oluşturun: Superpowers TDD sırasını; bu paket kalite kontrol listesini; ECC güvenlik/harness kontrolünü yönetsin. Aynı görevi üç ajana yaptırmayın.


ECC (affaan-m/ECC)
	
Güvenlik, araç/harness kontrolleri, bellek/skill altyapısı
	
ECC içinde bellek veya kural mekanizması varsa claude-mem ile ikinci kalıcı hafıza açmayın. Tek hafıza sistemi seçin. Hook'lar exit code'u ezemez veya test başarısını üretemez. Eklenti kaynakları ve kurulum izinleri ayrıca doğrulanmalı.


Superpowers (kurulu)
	
Beyin fırtınası, TDD ve plan yürütme
	
Ürün gereksinimleri ve dosya kapıları üstündür. Superpowers Claude'a test/kod yazdıran talimat verirse devre dışı bırakın; Claude orkestratör, Codex üretici kalır.


caveman (zorunlu)
	
Claude yanıtlarının ve iç özetlerin kısaltılması
	
Kaynak günlükleri, test raporları, davranış sözleşmesi ve kullanıcı onayı kısa cevap uğruna atılamaz. Sade dil ister, bilgi kaybı istemez.
Kurulumdan önce her eklentinin gerçek kaynağını, sürümünü, lisansını, hook ve dosya değişikliklerini denetleyin. Kurulumları tek tek etkinleştirin; bir örnek işte talimat çakışması, kural dosyası değişikliği, shell hook exit code'u ve bellek yazımını test edin. Bu rapor eklentilerin güncel davranışını veya güvenliğini önceden garanti etmez.
Zorunlu otomatik kapılar
Kapı
	
Otomatik kontrol
	
Başarısız davranış


Jira kimliği
	
request.md içindeki issue ID biçimi; Jira API/CLI ile issue okunabiliyor ve güncellenebiliyor mu
	
BLOCKED; atlama yok


Kullanıcı ATDD onayı
	
atdd.md hash'i ve onaylayan/tarih kaydı; onaydan sonra dosya değiştiyse onay geçersiz
	
Yeniden onay iste


Davranış sözleşmesi
	
Gerekli durum satırları ve tetikleyici/dönüş/log/test alanları için şema/lint
	
Planlama başlamaz


Threat-model taraması
	
Tetikleyici kontrol listesi tamamlanmış; açık risklerin sahibi/kararı var
	
BLOCKED


Yedek üzerine yazmama
	
Benzersiz klasör yaratma (mkdir başarısızsa dur); manifestte git SHA ve hash; mevcut hedefe yazma reddi
	
Kaynak dosyaya dokunma


Lisans ve kaynak izi
	
sources.lock.json commit SHA, SPDX, dosya yolu ve izin listesiyle eşleşiyor; indirilen repo commit'i doğrulanmış
	
Kod üretimi/commit durur


Her fonksiyonda uyarlama notu
	
Değişen fonksiyon tanımlarını AST/diff üzerinden bul; yakınındaki yorumda geçerli kaynak ID ve dosya var mı; ID lock dosyasında mı
	
Merge/commit reddedilir


Test gerçek çalıştı mı
	
Koşucu wrapper: runner_status, exit code, log, JSON raporu, suite/test sayıları; timeout/crash/missing rapor başarısız
	
GREEN verilmez


RED kanıtı
	
Yeni testlerin uygulama öncesi tamamlanmış koşuda beklenen başarısızlığı verdiği; runner crash olmadığı
	
Codex uygulamaya geçmez


GREEN ve kapsam
	
Son refactor commit/diff hash'iyle eşleşen bütün zorunlu suite'ler tamamlandı, fail=0
	
Commit yok


Yedek bütünlüğü
	
Başlangıç manifestiyle dosya hash'lerini karşılaştır; hedef klasör yeni/benzersiz; kaynakla aynı konumda değil
	
BLOCKED, yedekten otomatik geri yükleme yapma


Red-team ve diff
	
8 alanın tümü doldurulmuş; açık kritik/yüksek bulgu yok; değişen dosyalar planla eşleşiyor
	
Commit yok


Jira kapanış tutarlılığı
	
Commit SHA ve test rapor kimliği Jira alanı/yorumunda mevcut
	
Issue açık bırakılır, tamamlandı denmez
Fonksiyon notu kontrolü için naif satır-başına grep yeterli değildir; Godot GDScript, C#, Python ve Blender scriptlerine göre parser/AST veya diff-aware denetçi kullanın. Dinamik oluşturulan fonksiyon, generated code ve test fixture istisnaları allowlist'te dosya/kalıp bazında gerekçeli olmalı. İstisna tüm dosyayı sessizce muaf tutmamalı.
Test wrapper'ı mümkünse üç durumlu sonuç versin: PASS, FAIL, INFRA_ERROR. Yalnız PASS başarı sayılır. Shell'de set -e kullanmak tek başına yeterli değildir; pipeline exit code'larını koruyun (pipefail), timeout kodunu ayırın ve raporu atomik yazın. CI yoksa aynı script Windows geliştirici makinesinde çalışmalı; günlük dosyasına rapor yazılması başarı sayılmamalı.
Tek sayfalık metin akış şeması
Plain Text
[İSTEK]
   |
   v
[0 Slug + kapsam/risk sınıfı + repo temiz mi?]
   | BLOCKED: kirli/kararsız çalışma ağacı
   v
[1 Jira erişimi/issue] ---> [benzersiz yedek + hash manifesti]
   | ikisi de yeşil değilse DUR
   v
[2 Sorular + mevcut davranış envanteri]
   v
[3 ATDD sözleşmesi: 8 durum + ölçüt + rollback]
   v
[HARD STOP: kullanıcı onayı]
   |
   +--------------------------+
   |                          |
   v                          v
[4A Threat model]      [4B GitHub referans + gh/SHA/lisans]
   |                          |
   +------------+-------------+
                v
       [5 Codex planı + izlenebilirlik]
                |
                v
       [6 Codex testleri yazar]
                |
                v
       [Windows test: gerçek RED?] -- hayır/crash --> [DUR]
                |
                v
       [Codex yalnız lisanslı kaynaktan uyarlar]
                |
                v
       [Not/lisans kapısı + Windows verify]
                | INFRA_ERROR/FAIL --> [log paketi -> Codex, 1 tur]
                |                                  | yine fail -> [DUR]
                v
       [PASS + refactor sonrası tekrar PASS]
                |
                v
       [Red-team 8 alan + diff/backup kapıları]
                | bulgu -> düzelt + tekrar test
                v
       [Commit + Jira SHA/test kaydı + postmortem]
                |
                v
              [BİTTİ]
Tek geliştirici için ATDD ve kodlama hattı
Karar özeti
Roller ve ortak dosya düzeni
Adım adım akış
0. Giriş, hızlı yol sınıflandırması ve dal/çalışma alanı
1. Jira kimliği ve güvenli başlangıç yedeği
2. ATDD keşfi ve gereksinim soruları
3. Davranış sözleşmesi ve ATDD onayı
4. Tehdit modeli ve referans kod araştırması
5. Plan ve izlenebilirlik matrisi
6. Test öncelikli uygulama
7. Yerel doğrulama, hata geri beslemesi ve GREEN
8. Refactor, bağımsız doğrulama ve red-team
9. Commit, Jira kapatma ve postmortem
Birleştirme, paralellik ve hızlı yol
Eklenti ve skill yerleşimi
Zorunlu otomatik kapılar
Tek sayfalık metin akış şeması