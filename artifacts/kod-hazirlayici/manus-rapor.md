GitHub reposundan gerçek koda dayalı değişiklik hazırlayan ücretsiz araçlar
Araştırma tarihi: 14 Aralık 2026. Tek geliştirici için ilk denenmesi gerekenler Google Jules, GitHub Copilot cloud agent ve Mistral Vibe Code Web’dir. Üçü de GitHub reposunu kendi cloud çalışma ortamında açıp gerçek dosya değişikliği/branch/PR akışını resmî dokümante ediyor. Vibe Code Web ücretsiz kotayı günde iki oturum, Jules günde 15 görev olarak yayımlıyor; Copilot Free’de cloud agent erişimi listeleniyor, fakat bu plandaki kesin aylık agent kotası doğrulanamadı. Amp da gerçek PR üretebiliyor ama ücretsiz inference miktarı doğrulanamadı. Ürünlerin hiçbiri için birbirleriyle karşılaştırılabilir bağımsız kod-patch kalite kanıtı doğrulanamadı. Bu nedenle ücretsiz adayların ürettiği patch’i Codex’e veya yerel test aşamasına göndermeden önce ayrı kabul kapısından geçirin.
“Repo indirmeden” geliştiricinin kendi makinesine klonlamamak anlamına gelir. Jules, Copilot, Mistral Vibe Web ve Amp repo kopyasını kendi cloud sandbox’larına alır; bulut ortamında hiç klonlama yapılmıyor anlamına gelmez. Kesin kotalar, erişim ve fiyatlar bölgeye, hesaba, rollout’a ve planın değişmesine bağlı olabilir. Resmî belgede kesin değer yayımlanmamışsa “doğrulanamadı” yazılmıştır. Ürün demosu veya üreticinin kendi benchmark’ı bağımsız kalite kanıtı olarak sunulmamıştır.
1. GitHub okuma veya değişiklik hazırlama platformları
Platform
	
Ücretsiz koşul
	
GitHub entegrasyonu ve private repo
	
Kod değişikliği / kalite kanıtı
	
Bağlam ve kota
	
Otomasyon, kurulum/komut, koşullar
	
Kaynak


Google Jules
	
Ücretsiz hesapta 24 saatlik kayan pencerede 15 görev ve 3 eşzamanlı görev yayımlanıyor.
	
Kullanıcının GitHub uygulamasına verdiği repo izinleriyle çalışır. Private repo desteği seçim/izin mekanizmasından makul görünse de açık public-private beyanı doğrulanamadı.
	
Dosya diff’i, branch yayımlama ve PR açma akışı resmî belgeli. Bu, patch’in doğruluğunu gösteren bağımsız benchmark değildir.
	
Sabit token/context sınırı doğrulanamadı.
	
Resmî REST API alpha: Jules API anahtarı ve AUTO_CREATE_PR ile oturum başlatılabilir. curl örneği için kaynak 
Jules API içindeki Quickstart’a bakın; repo için önce GitHub App yetkisi verilir. Resmî CLI doğrulanamadı. Playwright, API yerine geçen belgeli entegrasyon değil.
	
Limitler, 
repo yönetimi, 
diff/PR, 
API ﻿ ﻿ ﻿ ﻿


GitHub Copilot cloud agent
	
Free plan’da sınırlı cloud agent özelliği ve AI credits allowance listeleniyor. Kesin Free agent/credit adedi doğrulanamadı. Free inline completion kotası aylık 2.000’dir; bu agent kotası değildir.
	
GitHub’da seçilen repo ve izinlerle çalışır. Repo write permission yoksa oturum read-only olabilir. Automations için private/internal repo ve uygun ücretli plan kısıtları vardır.
	
Repo’yu inceleyip dosya düzenleme, test/linter ve PR açma resmî belgeli. Bağımsız karşılaştırmalı patch kalite kanıtı doğrulanamadı.
	
Context model bazında değişiyor; sabit agent token tavanı doğrulanamadı.
	
GitHub REST API, GitHub CLI, MCP ve cloud agent yüzeyleri belgeli. Automations API plan/repo koşuluna bağlı. 
Planları görüntüle ve GitHub’daki cloud-agent oturum başlatma yöntemlerini kullanın. API dışı scrape/limit aşımı yapmayın.
	
Planlar, 
GitHub.com agent, 
oturum başlatma, 
automations ﻿ ﻿ ﻿ ﻿


Mistral Vibe Code Web
	
Resmî limit sayfası, özelliğin etkin olduğu hesaplarda günde 2 ücretsiz oturum diyor.
	
Mistral GitHub App’le seçilen public/private depoları cloud sandbox’a klonlar; okur, değiştirir, commit/push ve PR açar. GitHub write izni ve App kurulum kapsamı gerekir.
	
Uçtan uca gerçek repo agent ve PR akışı belgeli. Bağımsız kalite benchmark’ı doğrulanamadı.
	
Ücretsiz seans: günde 2; maksimum oturum 24 saat, yanıt beklerken 3 saat hareketsizlik süresi. Sabit context-token tavanı doğrulanamadı.
	
Browser’dan Code tab → proje bağla → New session → odaklı görev. Public API/CLI ile Vibe Code Web oturumu açma: doğrulanamadı. Vibe CLI ayrı yerel ürün. Playwright için özel açık yetki doğrulanamadı.
	
Başlangıç, 
GitHub yetkileri, 
limitler ﻿ ﻿ ﻿


Amp Code
	
Hobby ücretsiz planı ve public/private repo desteği açıklanıyor; ücretsiz token/inference miktarı doğrulanamadı.
	
Amp GitHub App ile private repo klonlar, branch pushlar, PR açar ve CI durumunu okur. Yalnız App kurulumu/izinleri içindeki repolar.
	
Gerçek coding agent ve PR akışı belgeli; Amp demosu bağımsız kalite kıyası değildir.
	
Sabit context/token tavanı ve Hobby inference miktarı doğrulanamadı.
	
Web/CLI/Orb. CLI kurulum yöntemi için resmi 
Amp Quickstart işletim sistemine göre izlenmeli; araştırmada güvenilir tek install komutu doğrulanmadı. GitHub OAuth/App ile repo izni. Amp Terms ve inference sağlayıcılarının saklama koşullarını private kod için inceleyin.
	
GitHub entegrasyonu, 
fiyat, 
Terms ﻿ ﻿ ﻿


ChatGPT GitHub connector
	
Connector’ın Free plana özgü erişimi ve repo kotası doğrulanamadı. Free plan’da Codex erişimi ayrı bir özelliktir.
	
GitHub App ile yetkilendirilen public/private repoları isteğe bağlı okur.
	
Connector salt-okuma; push/PR yapmaz. Codex başka bir ürün: uygun planlarda Codex Cloud GitHub repo üzerinde değişiklik yapabilir; Codex CLI yerel checkout ister. Bu connector için patch kalitesi kanıtı yok.
	
Connector context/token limiti doğrulanamadı.
	
Resmî Codex CLI ve codex exec, GitHub Action/SDK seçenekleri mevcut. Repo klonlamama şartında CLI uygun değil; Cloud plan şartı kontrol edilmeli. UI/Playwright otomasyonu resmî API değildir.
	
GitHub bağlantısı, 
Codex plan erişimi, 
Codex CLI ﻿ ﻿ ﻿


Gemini web – GitHub Import
	
Import’a özel ücretsiz günlük kota doğrulanamadı. Resmî sayfada sohbet başına bir repo, 5.000 dosya, 100 MB sınırı var.
	
Public repo import; private için GitHub hesabı bağlama. Sohbete sabit snapshot alınır, repo ile sürekli eşitlenmez.
	
Kod repo’ya yazılamaz; GitHub’a PR/diff gönderme yok. Yalnız kod bağlamı/öneri.
	
Token/context limiti doğrulanamadı; dosya ve byte sınırı yayımlanmış.
	
Web UI import; bu özellik için resmî API/CLI/batch yolu doğrulanamadı. UI scraping yerine belgeli ürün akışıyla etkileşimli kullanın.
	
GitHub repo import, 
Gemini limitleri ﻿ ﻿


Qwen Code / Qwen Code Preview
	
Açık kaynak CLI Apache-2.0. Model erişimi API anahtarı veya Qwen hesabı planına bağlı; genel ücretsiz token kotası doğrulanamadı.
	
Resmî örnek, qwen komutunu yerel proje dizininde çalıştırmayı gösteriyor. GitHub chat channel/desktop/web arayüzleri duyurulmuş; GitHub repo’yu klonlamadan PR açan hosted coding agent kanıtı doğrulanamadı.
	
Yerel dosyaları okuyan/düzenleyen agent. Gerçek kod düzenleme ve PR/issue iş akışı iddiası repo README’de yer alır; bağımsız benchmark yok. Repo klonlamadan kullanım için kanıt yetersiz.
	
Model/context planı ya da yerel sağlayıcıya göre değişir; tek genel kota doğrulanamadı.
	
Kurulum: npm install -g @qwen-code/qwen-code@latest sonra repo checkout klasöründe qwen. Bu, repo indirmeme şartını karşılamaz. Lisans ve API/model kullanım şartları ayrıdır.
	
Qwen Code GitHub, 
doküman ﻿ ﻿


Kimi Code CLI
	
CLI kaynak kod/kurulum bedelsiz olabilir; Kimi Code OAuth planı ya da API key gerekir. Açık ücretsiz agent kotası doğrulanamadı.
	
Yerel proje dizininde çalışan CLI; remote public/private GitHub repo’yu klonlamadan okuyan hosted GitHub connector kanıtı doğrulanamadı.
	
Dosya okuma/düzenleme, shell ve test yetenekleri belgeli. Klonlamadan repo PR’ı oluşturan ürün akışı doğrulanamadı.
	
Sabit bağlam/token kotası doğrulanamadı.
	
Kurulum: `curl -fsSL 
https://code.kimi.com/kimi-code/install.sh
	
bashsonra repo klasöründekimi; tek görev modu kimi -p "Görev"`. Yerel checkout gerekir.


DeepSeek (web/API + Harness)
	
API kullanım bazlı ücretli; ücretsiz web uygulamasının repo agent kotası doğrulanamadı.
	
Resmî API dokümanları OpenAI/Anthropic uyumlu API ve coding-agent araçlarına model backend’i olmayı anlatır. DeepSeek’in kendi hosted web ürününde GitHub repo erişimi/private repo connector’ı doğrulanamadı.
	
Model kodu üretebilir, fakat API/chat kendi başına GitHub repo agent değildir. DeepSeek Harness developer preview ve başka coding tools entegrasyonları var; repo grounding Harness/client/tool’e bağlı.
	
Model tablosunda 1M context ve azami 384K output belirtiliyor. API fiyatı token bazında; ücretsiz token varsaymayın.
	
API, Claude Code/Codex/OpenCode entegrasyonları resmî. Örnek: export DEEPSEEK_API_KEY=...; coding plan değil API ile kullanım faturalıdır. DeepSeek API ücretli.
	
API başlangıç, 
model/fiyat, 
agent integrations ﻿ ﻿ ﻿


GLM / Z.ai
	
GLM Coding Plan resmî sayfada ayda 18 dolardan başlıyor; ücretsiz plan olduğu doğrulanamadı.
	
GLM modeli API/CLI/harici coding agents’ta backend olabilir. Hosted GLM sohbetinin GitHub repo’yu doğrudan açıp PR ürettiği kanıtı doğrulanamadı.
	
API model kod üretir; patch/PR kapasitesi kullandığınız agent harness’ine bağlıdır. Ürüne özgü bağımsız kalite kıyası doğrulanamadı.
	
Bu incelemede sabit genel context limit doğrulanamadı.
	
Resmî API: pip install zai-sdk; çağrı https://api.z.ai/api/paas/v4/. Qwen/GLM/Kimi gibi modelleri kullandıran Alibaba Coding Plan ayrıca 50 USD/ay Pro; plan “non-interactive batch API calls” için kullanılamaz.
	
Z.ai docs, 
Alibaba Coding Plan ﻿ ﻿


Alibaba Qwen Coding Plan
	
Resmî güncel Pro plan 50 USD/ay; listelenen kullanım sınırları 6.000 istek/5 saat, 45.000/hafta, 90.000/ay. Lite yeni satın alıma kapalı. Ücretsiz değil.
	
Model erişim planıdır, kendi başına GitHub repo agent değildir; OpenCode, Qwen Code, Codex vb. desteklenen coding tool ile kullanılır.
	
Agent aracının bağlamına/modeline bağlı; plan token-context tavanı olarak tanımlanmıyor.
	
İstek kotası; her prompt çoklu model çağrısı tüketebilir.
	
Plan yalnız interaktif coding tools için; custom backend, otomatik script ve batch çağrı açıkça yasak. Private repo desteği seçilen coding tool’a bağlı.
	
Coding Plan resmi dokümanı ﻿


Mistral Vibe CLI / Code Web
	
Web’de günde 2 session; CLI/API kullanım maliyeti koşulları ayrı.
	
Web sürümü GitHub cloud agent; CLI ise yerel repo.
	
Web gerçek PR üretir; CLI yerel çalışma. Bağımsız kalite kanıtı doğrulanamadı.
	
Yukarıdaki Vibe Web satırı; model Mistral Medium 3.5. Sabit context limiti doğrulanamadı.
	
CLI komutları resmi dokümanda; GitHub Web oturumu açan API doğrulanamadı.
	
Web limits, 
GitHub permissions ﻿ ﻿


Grok / Grok Build
	
Grok API ücretli; web/Cursor-branded Grok Build Free özelinde özel modeli seçememe sınırı Alibaba dokümanında belirtiliyor.
	
xAI API Grok Build ve IDE/tool integration için backend sağlar; Grok chatbot’ta GitHub private repo’yu doğrudan okuyan connector doğrulanamadı. Cursor/Grok Build aracı API backend kullanabilir, ama ayrı abonelik ve repo workflow gerekir.
	
xAI API sayfası Grok modelini kod/agentic tool calling için tarif ediyor; GitHub PR’daki kalite için bağımsız kanıt doğrulanamadı.
	
xAI docs’ta Grok model context’i 500K token olarak listeleniyor.
	
xAI Responses API ve SDK; repo dosyasını agent tool’un sağlaması gerekir. Alibaba Cloud Coding Plan üzerinden modelleri kullanma ayrı ücretli ve sadece desteklenen interaktif coding tools için.
	
xAI docs, 
Alibaba Grok Build setup ﻿ ﻿


Poe
	
ChatGPT benzeri bot/Model seçimi ve mesaj kotası hesabın planına bağlı; bu araştırmada repo coding agent için ücretsiz kota doğrulanamadı.
	
Creator docs bot/API oluşturmayı anlatıyor, Poe’nun GitHub repo’larını private/public bağlayıp PR ürettiğini göstermiyor.
	
Model cevabı alabilir; gerçek dosya değişikliği için harici tool gerekir.
	
Bot/model başına değişir; GitHub agent için context/kota doğrulanamadı.
	
API Bots/Server Bots belgeli; bu, Poe web UI’ını Playwright ile otomatik kullanma izni değildir. Repo yetenekli bot kurmak ayrıca tool/backend gerektirir.
	
Poe Creator Docs ﻿


DeepWiki (hosted / Open)
	
Hosted public wiki için düşük efor kullanım ücretsiz; yüksek efor ACU tüketebilir. Hosted kota ve maksimum repo boyutu doğrulanamadı. DeepWiki-Open MIT kod ücretsiz; inference/hosting bedeli ayrıca olabilir.
	
Hosted ürün public repo wiki/Q&A; private repo için Devin bağlantısı gereklidir. DeepWiki-Open private Git provider token kabul edecek şekilde kurulabilir; ancak self-host edilir.
	
Kaynak bağlantılı repo soru-cevap/wiki, read-only; patch ve PR üretmez.
	
Hosted max tokens doğrulanamadı. Devin Wiki page-count/not limitleri token limiti değildir.
	
Hosted public MCP https://mcp.deepwiki.com/mcp; Open self-host örneği: git clone https://github.com/AsyncFuncAI/deepwiki-open.git && cd deepwiki-open && docker compose up -d (önce README’de model/env anahtarlarını ayarlayın).
	
Devin DeepWiki, 
MCP, 
Open source ﻿ ﻿ ﻿


Gitingest
	
MIT CLI ücretsiz; hosted kota doğrulanamadı.
	
Public GitHub URL’yi digest eder; private için web’de PAT veya local checkout/CLI kullanılabilir. Repo metnini LLM’ye taşır.
	
Digest/token sayımı yapar; dosya değişikliği ve PR yapmaz. Hosted “50kB altı dosya” filtresi toplam context kotası değildir.
	
Sabit total token limiti doğrulanamadı.
	
Kurulum: pip install gitingest; klasör içinde gitingest .. Private için local checkout tercih edin.
	
GitIngest, 
repo ﻿ ﻿


Repomix
	
MIT CLI ücretsiz.
	
Repo yerel checkout’tan işler; public remote için npx repomix --remote owner/repo. Private remote için resmi öneri local checkout’tır.
	
Dosya paketleme, token sayımı, --include-diffs; patch üretmez/uygulamaz. Repomix mevcut Repomix kullanımınızı daha seçici hale getirir ama eksik “kod hazırlayıcı”yı çözmez.
	
Repomix kendi model context tavanını koymaz; hedef modele göre değişir.
	
Kurulum: npx repomix@latest; komut repo kökünde. Private repo’da klonlama zaten varsa yerel çalıştırın ve paketi göndermeden önce secret scan edin.
	
Usage, 
FAQ, 
GitHub ﻿ ﻿ ﻿


Greptile
	
Starter: 1 aktif geliştirici, ayda 50 kredi, sınırsız repo iddiası. İnceleme seviyesi 1/3/10 kredi olarak listeleniyor.
	
GitHub App public/private repo seçimi.
	
PR review yapar ve “Fix with your Agent” ile Codex/Claude Code vb. coding agent’a finding gönderir; Greptile kendisi genel task→unified diff API’si değildir. Üretici benchmark’ı bağımsız kıyas değildir.
	
Public API review diff sınırı 3 MB; bu token context limiti değildir. Genel context tavanı doğrulanamadı.
	
CLI npm install -g greptile@latest; sonra greptile login ve greptile review. Review API POST /v1/code-reviews. Private repo için data/privacy şartlarını ayrıca onaylayın.
	
Pricing, 
API, 
CLI ﻿ ﻿ ﻿


CodeRabbit
	
Free plan public/private repo, PR summary ve sınırlı CLI/IDE review özelliklerini listeliyor. Ücretsiz PR review adedi/rate quota’sı kesin doğrulanamadı.
	
GitHub App veya CLI; private source servis tarafından işlenir.
	
Review odaklı; genel task’tan patch hazırlayan API/CLI olarak doğrulanmadı. CodeRabbit’in kendi benchmark sayfaları bağımsız kalite kanıtı değildir.
	
500’den fazla seçili dosya atlanabilir; genel context/token kotası doğrulanamadı.
	
CLI kurulum/usage için resmi docs; PR review için GitHub App. Private kodu üçüncü tarafa gönderme/privacy koşulunu onaylayın.
	
Plans, 
CLI, 
FAQ ﻿ ﻿ ﻿


Qodo Code Review
	
Tam özellikli 14 günlük deneme ve günde 100 review; sürekli ücretsiz plan doğrulanamadı.
	
Private repo Git provider izinleriyle.
	
Review’e bağlı remediation agent daha büyük fix PR açabilir; keyfî task’tan genel unified diff üreten ücretsiz hizmet değildir.
	
Genel bağlam limiti doğrulanamadı.
	
PR komutları, otomatik review ve remediation. Trial sonrası kalıcı ücretsiz kullanım varsaymayın.
	
Pricing, 
Code Review, 
PR commands ﻿ ﻿ ﻿


Sourcegraph Cody
	
Free/Pro planları 2025’te sonlandı. Cody hizmeti için EOL 2027-01-31 ilan edildi.
	
IDE/retrieval ile local/enterprise repo. Repo’dan uzak cloud branch/PR üretimi doğrulanamadı.
	
Yerel edit/retrieval; yeni ücretsiz hosted patch preparer olarak uygun değil.
	
Eski planlarda model bazlı context ayrıntıları vardı; ürün kapanış takviminde.
	
Yeni kullanım için önermiyorum.
	
Plan değişikliği, 
EOL ﻿ ﻿


Phind
	
Güncel GitHub agent ücretsiz kotası doğrulanamadı.
	
Phind web arama/kod sohbeti için doğrudan private GitHub repo connector’ı veya PR write özelliği doğrulanamadı.
	
Prompt ile kod cevabı üretimi, gerçek repo PR agent kanıtı değildir.
	
Context/limit doğrulanamadı.
	
Repo API/CLI entegrasyonu doğrulanamadı. Playwright’i destekli API gibi kullanmayın.
	
Bu incelemede resmî GitHub agent dokümanı doğrulanamadı.


EVREN LLM (kullanıcı bağlamındaki Türkçe servis)
	
Belirtilen hizmetin resmi ürün/kota dokümanı bu araştırmada doğrulanamadı. evren.ai alan adı araştırma anında Atom’da satışta görünüyordu; bunun kullanıcının kastettiği EVREN servisi olduğu doğrulanamadığından hizmeti teşhis etmek mümkün değil.
	
GitHub repo entegrasyonu/private repo erişimi doğrulanamadı.
	
Metin işleme aracı olarak kullanıcı beyanıyla kullanılabilir; GitHub grounded patch kabiliyeti doğrulanamadı.
	
Ücretsiz kota/context boyutu doğrulanamadı.
	
Resmî API/CLI ve Playwright koşulu doğrulanamadı.
	
evren.ai sayfası alan adının satışta olduğunu gösterdi; aynı adlı başka ürünle eşleşme doğrulanamadı.
2. Kod kalitesi: capability ile kanıtı ayırın
Resmî belgelerde Jules, Copilot cloud agent, Mistral Vibe Code Web ve Amp için gerçek repo dosyası değişikliği, branch/PR akışı gösteriliyor. Bu, ürünün değişiklik üretebildiğini kanıtlar; patch’in derlendiğini, testleri geçtiğini veya güvenli olduğunu kanıtlamaz. DeepWiki, Gitingest ve Repomix repo context/arama sağlar, kendileri patch hazırlamaz. Gemini Import ve ChatGPT GitHub connector read-only’dir. CodeRabbit, Qodo ve Greptile temel olarak reviewer’dır; Qodo remediation veya Greptile “Fix with your Agent” gibi akışlar review finding’ini dış coding agent’a aktarabilir.
Kalite kanıtları arasında bağımsız ortak benchmark doğrulanamadı. Greptile kendi benchmark sayfasında CodeRabbit’ten daha iyi sonuç bildirse de değerlendirme kapsamı sınırlıydı; üçüncü taraf analizler sonuçların metodolojiye göre değiştiğini bildiriyor. Bu yüzden vendor benchmark’ını doğrulanmış sıralama saymayın. SWE-bench Verified kodlama görevlerini çözmeyi ölçer; PR reviewer’ın bug tespit precision/recall’ını doğrudan ölçmez. Kendi geçmiş hata/fix örnekleriniz üzerinde kör küçük pilot daha anlamlıdır. ﻿ ﻿ ﻿
3. Ücretsiz kod hazırlayıcı seçimi
Önce Vibe Code Web’i deneyin: ücretsiz günde iki cloud coding session açıkça belgeli ve GitHub branch/PR oluşturabiliyor. Sonra Jules: ücretsiz 15 görev/gün ve API alpha; görev/PR akışı da var. Sonra Copilot cloud agent: GitHub-native ve Free plan’da erişim var, ancak kesin Free agent kotası doğrulanamadı. Amp teknik olarak uygun aday, fakat Hobby inference miktarı doğrulanamadığı için “ücretsiz ve bol kota” diye bütçelenemez. Ücretsiz ve en yüksek kotalı seçeneğin kesin kazananı doğrulanamadı.
Qwen Code ve Kimi Code açık kaynak/CLI yönüyle düşük maliyetli deney alternatifidir; fakat esas iş akışları yerel repo checkout ister. Bunlar repo klonlamadan çalışan preparer değildir. Qwen, Kimi, DeepSeek, GLM veya Mistral modellerini API üzerinden OpenCode/Cline/Codex benzeri agent’a bağlamak modeli değiştirir; hosted GitHub repo connector’ını kendiliğinden sağlamaz. Alibaba Coding Plan’ı otomatik script/batch API’ye çevirmeyin; plan belgeleri böyle kullanımı yasaklıyor.
4. Önerilen görev paketi ve dosya düzeni
Her iş için tasks/<id>/task.md ve pinlenmiş base commit SHA oluşturun. Paket şu alanları içersin: amaç ve beklenen davranış, kabul kriterleri, scope ve dokunulmaması gereken dosyalar, değişecek path’ler, sembol/fonksiyonlar, ilgili test/caller/type/API sözleşmesi, kaynak dosya ve satır aralıkları, test komutları, çevre engelleri, riskler, private kodun dış servise aktarım izni. Secret, .env, credential ve kişisel verileri pakete eklemeyin. Tam Repomix çıktısı yerine küçük, hedefli context kullanın.
Codex’e yalnızca bu paketi ve gerekli kod parçalarını verin. Çıktıyı change.patch olarak kaydedin. Yalnız unified diff; a/ ve b/ yolları; binary/submodule/lockfile değişikliği açık kapsam izni olmadan yok; değişen dosyalar ve gerekçe ayrıca belirtilsin. Claude Code yalnız report.md, diff özeti ve test loglarını okuyup koordine etsin. Codex’in sandbox’ında test aracı yoksa test sonucu PASS sayılmaz.
Önerilen saklama yapısı:
Plain Text
research-code-prep/tasks/<id>/
  task.md
  context/
  change.patch
  applied.patch
  checks/round-00.log
  checks/round-01.log
  reviews/<reviewer>.md
  report.md
report.md base/head SHA, değişen dosya, diffstat, kabul/red edilen path’ler, komutlar ve exit code’lar, CI URL/durum, review finding ve disposition, retry sayısı, kalan risk ve PASS / FAIL / BLOCKED / NOT RUN sonucu taşısın.
5. Uygulanabilir patch kabul komutları
Aşağıdaki komutlar, gerçek bir temiz repo checkout’unda POSIX shell ile çalıştırılabilir. Önce REPO, BASE_REF, TASK_ID ve patch yolunu değiştirin. Çalışma ağacında kullanıcı değişikliği varsa durun; karıştırmayın.
Plain Text
set -eu
REPO=/path/to/repo
BASE_REF=origin/main
TASK_ID=prep-2026-12-14-001
PATCH=/path/to/tasks/$TASK_ID/change.patch
BASE=$(git -C "$REPO" rev-parse "$BASE_REF")

cd "$REPO"
if test -n "$(git status --porcelain)"; then
  echo "STOP: working tree is not clean" >&2
  exit 1
fi

git worktree add -b "$TASK_ID" "$REPO/../work-$TASK_ID" "$BASE"
cd "$REPO/../work-$TASK_ID"

git apply --stat "$PATCH"
git apply --summary "$PATCH"
git apply --check "$PATCH"
git apply --whitespace=error "$PATCH"

git status --short
git diff --check
git diff --stat
git diff --name-only
git apply --check yalnız patch’in o çalışma ağacına uygulanabilirliğini denetler. Semantik doğruluğu veya testlerin geçmesini garanti etmez. Path scope dışına çıkarsa durun. Patch başarısızsa --3way ya da whitespace ignore ile zorlamayın; base SHA/context’i yenileyip yeni patch isteyin. Sonrasında yalnız onaylı dosyaları stage edin; git add -A kullanmayın.
Projenin gerçek komutlarını package.json, pyproject.toml, Makefile, README/CONTRIBUTING ve CI workflow dosyalarından alın. Evrensel formatter/test komutu yoktur. Projeye uygunsa örnekler:
Plain Text
# Python proje — yalnız pyproject.toml/dev dependency doğruladıktan sonra
python -m compileall -q src tests
python -m pytest -q

# Node proje — package.json script'lerinden gerçekten mevcut olanları seçin
npm ci
npm run lint --if-present
npm test --if-present

# Son diff kontrolü
git diff --check
git diff --stat
Komut yoksa “NOT RUN”; sandbox aracı/bağımlılık/ağ eksikse “BLOCKED” yazın. “Çalıştı” veya “test geçti” iddiasını gerçek exit code ve log olmadan vermeyin. CI varsa PR head SHA ve check URL’sini kaydedin; CI yoksa açıkça belirtin.
6. Tek model mi, çok model mi; retry ve otomasyon
Varsayılan tek yazıcı + deterministik kontroller + tek reviewer olmalı: Codex patch’i uygular; Git/test/lint/static analysis doğrular; Claude raporu okur. İkinci reviewer’ı yalnız security/auth/data migration, büyük diff, kırmızı test, çelişkili bulgu veya yüksek etkili API değişiminde çalıştırın. Aynı private patch’i üç farklı SaaS’a rutin göndermek maliyet ve veri maruziyetini artırır. Reviewer’ların farklı model ailesi kullandığı doğrulanmadıkça “bağımsız model görüşü” demeyin.
Her görev için en fazla iki düzeltme turu belirleyin. İlk tur net test/lint hatası veya yüksek güvenli bulgu içindir. İkinci tur yalnız ilk fix yeni, somut hata doğurduysa yapılır. Aynı sorun tekrarlarsa, ikinci turdan sonra test fail kalırsa veya patch base ile uyuşmazsa durun. Test ortamı yoksa retry ile PASS üretmeyin; BLOCKED/NOT RUN olarak kaydedin.
Playwright’ı web arayüzünde kullanıcı adına mesaj göndermek için otomatik kullanmak, resmi API/CLI entegrasyonu demek değildir. Ürün başına Playwright ile unattended mesajlaşmaya açık izin doğrulanamadı. UI otomasyonunu servis koşullarına, erişim kontrollerine ve hız sınırlarına aykırı hale getirmeyin. Ürünün resmî API/CLI’sini kullanın: Jules REST API, Copilot API/CLI, Codex CLI/Action, DeepSeek API gibi. Vibe Code Web’in remote session API’si bu incelemede doğrulanamadı; web oturumunu desteklenmiş API gibi göstermeyin.
7. Ek maliyetsiz araçlar
•
Git’in worktree, apply --check, diff --check, diff --stat komutları; Git ücretsizdir. ﻿ ﻿
•
GitHub Actions ve mevcut repository CI job’ları; private repo dakika/plan koşullarını GitHub hesabınızda ayrıca kontrol edin.
•
Projenin kendi test, formatter, linter, typecheck ve statik analiz araçları. Bunlar repo bağımlılıkları içindeyse yeni SaaS maliyeti eklemez.
•
Gitleaks veya Trivy gibi açık kaynak secret/dependency tarayıcıları; kurulum ve kullanımı projeye göre seçin. Test/scan komutunu CI veya yerel policy ile sabitleyin.
•
Repomix/Gitingest yalnızca seçilmiş context paketleme ve token sayımı için; bunları patch writer yerine koymayın.
8. Kısa karar tablosu
İhtiyaç
	
Öneri


Ücretsiz, gerçek remote GitHub patch/PR akışını denemek
	
Önce Mistral Vibe Code Web (2 oturum/gün), sonra Jules (15 görev/gün), sonra Copilot Free cloud agent.


Ücretsizliği ve kotayı net bilmek
	
Vibe Web ve Jules sayısal ücretsiz kota yayımlıyor. Copilot Free kesin agent kotası doğrulanamadı.


GitHub’a yazmadan kodu okuma
	
Gemini GitHub Import, ChatGPT GitHub connector veya DeepWiki; ancak bunlar patch writer değil.


Private repo
	
GitHub App izinlerini en dar kapsamda verin; SaaS’a gönderilen kodun privacy/retention şartlarını onaylayın. En azından ayrı test repo ile pilot yapın.


Sıfır ücretli, yerel ve kontrol edilebilir
	
Task packet + Codex + Git worktree + git apply --check + yerel repo testleri/CI. Repomix/Gitingest yalnız context.


Kotasız veya yüksek kotalı kesin kazanan
	
Doğrulanamadı. “Free” planlar, ücretsiz model API kotası ve coding agent session kotası farklı ölçülerdir.
Kaynaklar
[1] Jules Limits and Plans
[2] Jules Tasks and Repositories
[3] Jules Reviewing Code Changes
[4] Jules API Reference
[5] GitHub Copilot Plans
[6] Copilot on GitHub.com
[7] Starting Copilot Sessions
[8] Copilot Automations
[9] Get Started with Vibe Code Web
[10] Vibe Code Web GitHub Permissions
[11] Vibe Code Web Limits and Lifecycle
[12] Amp GitHub and Git Integration
[13] Amp Pricing
[14] Amp Terms
[15] Connecting GitHub to ChatGPT
[16] Using Codex with ChatGPT Plans
[17] Codex CLI
[18] Import a GitHub Repository in Gemini
[19] Gemini Apps Limits
[20] Qwen Code GitHub
[21] Qwen Code Documentation
[22] Kimi Code CLI Getting Started
[23] DeepSeek API Quick Start
[24] DeepSeek Models and Pricing
[25] DeepSeek Agent Integrations
[26] Z.ai API Documentation
[27] Alibaba Cloud Model Studio Coding Plan
[28] xAI API Documentation
[29] Grok Build Model Setup
[30] Poe Creator Guide
[31] Devin DeepWiki
[32] DeepWiki MCP
[33] DeepWiki Open Source
[34] GitIngest
[35] GitIngest GitHub Repository
[36] Repomix Usage
[37] Repomix FAQ
[38] Repomix GitHub
[39] Greptile Pricing
[40] Greptile Run a Review API
[41] Greptile CLI
[42] CodeRabbit Plans
[43] CodeRabbit CLI
[44] CodeRabbit FAQ
[45] Qodo Pricing and Usage
[46] Qodo Code Review
[47] Qodo PR Commands
[48] Sourcegraph Cody Plan Changes
[49] Sourcegraph Cody EOL
[50] Greptile Benchmark
[51] DeepSource Analysis of AI Code Review Benchmarks
[52] SWE-bench Verified
[53] Git apply Documentation
[54] Git diff Documentation
GitHub reposundan gerçek koda dayalı değişiklik hazırlayan ücretsiz araçlar
1. GitHub okuma veya değişiklik hazırlama platformları
2. Kod kalitesi: capability ile kanıtı ayırın
3. Ücretsiz kod hazırlayıcı seçimi
4. Önerilen görev paketi ve dosya düzeni
5. Uygulanabilir patch kabul komutları
6. Tek model mi, çok model mi; retry ve otomasyon
7. Ek maliyetsiz araçlar
8. Kısa karar tablosu
Kaynaklar