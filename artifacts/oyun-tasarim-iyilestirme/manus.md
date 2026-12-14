# Manus

Çizgi Kılıç — Tasarım iyileştirme raporu
1. Görsel tasarım
Sanat yönü: “Gün batımında gezginlerin düellosu”
- Arena şekli: Sekizgen zemini koruyun; kenarı tek düz bir çizgi gibi bırakmayın. Dışa doğru alçak bir bordür ve içte ince, açık renkli bir halka ekleyin. Bu halka hem sahneyi çerçeveler hem de oyunculara kenar mesafesini gösterir.
- Zemin: Tek parça düz kum rengi yerine üç büyük, düşük kontrastlı bölge kullanın. Merkezde açık kum tonu, çevrede biraz koyu bir bant, direklerin dibinde taş plakalar olsun. İnce çatlaklar ve seyrek geometrik motifler zemine ölçek hissi verir.
- Zemin okunaklılığı: Oyuncuların ayaklarının altında yumuşak bir gölge ve hafif bir yön halkası bulunsun. Saldırı çizgileri zemindeki desenlerden daha parlak ve daha kalın olmalı. Görsel efektler hareket alanını kapatmamalı.
- Direkler: Sekiz gri direği aynı tonda ve aynı kalınlıkta bırakmayın. Kumtaşı kaideler, koyu ahşap gövde ve renkli kumaş şeritlerle her direği uzaktan seçilir hale getirin. Direklerin çevresinde çarpışma alanını belli eden açık renkli bir taban halkası kullanın.
- Işık: Ana ışığı sıcak gün batımı tonuna alın. Öneri: ana ışık rengi #FFD39A, orta-yüksek açıdan ve yumuşak gölgeli. Ortam ışığını soğuk mavi-mor tutun; böylece karakterlerin sıcak siluetleri fondan ayrılır.
- Renk paleti: Kum #D8B579, gölge #473E56, koyu arka plan #20253B, oyuncu vurgusu turkuaz #59E0CF, düşman kırmızısı #F05A62, düşman sarısı #FFC64A, kombo vurgusu beyaz-altın #FFF0B0. Oyuncular ve düşmanlar aynı vurgu rengini paylaşmamalı.
- Gökyüzü ve arka plan: Düz koyu arka plan yerine sade bir alacakaranlık gökyüzü gradyanı ekleyin. Ufukta düşük kontrastlı dağ veya çöl siluetleri ve seyrek yıldızlar kullanılabilir. Arka plan hareketi yavaş ve düşük kontrastlı olsun; oyun alanıyla yarışmasın.
- Gezgin karakter: Chibi oranını koruyun. Baş, gövdenin yaklaşık 1.3–1.5 katı genişlikte; eller ve ayaklar gövdeden iri olsun. Hasır şapkanın geniş kenarı oyuncunun yönünü uzaktan okumayı kolaylaştırır. Şapkanın üstüne takım renginde bir ip veya küçük kumaş parçası ekleyin.
- Karakter malzemeleri: Küre gövde, silindir kol ve bacakları koruyun. Hasır şapkada iki halka ve kısa konik tepe; kıyafette kemer, küçük çanta ve omuz şalı kullanın. Düşük poligonlu kenarlar görünür kalsın; aşırı küçük aksesuarlarla silueti kalabalıklaştırmayın.
- Oyuncu ayrımı: Her oyuncuya farklı bir kumaş rengi verin. Renk tek başına yeterli değilse şapka bandı ve omuz şalı biçimini de değiştirin. Her oyuncunun ayak altındaki halka, takım rengini ve kısa bir yön göstergesini taşısın.
- Yavaş kırmızı düşman: Küp biçimini gövde olarak tutun; köşeleri hafif kırpılmış bir taş maskesi, parlak kırmızı çatlaklar ve ağır yürüyüş animasyonu ekleyin. Kısa bir saldırı ön uyarısı, oyuncuya tepki süresi verir.
- Hızlı sarı düşman: Piramit biçimini koruyun; ucu belirgin olsun ve hareket ederken öne eğilsin. Sarı gövde üzerine koyu turuncu yüzey ayrımları kullanın. Hızlı düşman geldiğinde küçük toz izleri, hızını görünür kılar.
- Düşman tehlike okuması: Her düşmanın saldırı öncesi renk ve animasyonu ayrı olsun. Kırmızı düşman ağır bir parlamayla, sarı düşman kısa bir titreşim ve ileri eğilme ile niyetini belli etsin.
2. Kamera: kenara ve köşeye yaklaşınca tepe görünümü
Durum
Kamera yüksekliği
Aşağı bakış açısı
Görüş alanı
Geçiş
Arena içi
10 m
45°
58°
Varsayılan
Kenara yaklaşma
12 m
60°
62°
0.35 sn
Köşe / çok yakın kenar
16 m
85°
68°
0.45 sn
Sınırdan uzaklaşma
Duruma göre düşür
Duruma göre azalt
Duruma göre daralt
0.6 sn
- Eşikler: Arena kenarına mesafe 5 m altına düşünce kenar moduna yumuşak geçiş başlasın. Mesafe 2.5 m altına inince tepe görünümüne geçilsin. Sekizgenin köşelerinde bu tepe görünümü öncelikli olsun.
- Geçiş davranışı: Yükseklik, açı ve görüş alanını aynı easing eğrisiyle, ease-out geçişle hareket ettirin. Ani kesme yapmayın. Geri dönerken daha yavaş geçiş kullanmak görüntüyü daha az sarsıcı yapar.
- Odak noktası: Kamerayı yalnızca oyuncuya kilitlemeyin. Oyuncu ile arena merkezi arasında, oyuncuya doğru kaydırılmış bir odak noktası kullanın. Başlangıç değeri oyuncu ile merkezin arasındaki mesafenin yaklaşık %25’i olsun.
- Çok oyunculu kadraj: Kadraj oyuncuların ortalama konumuna yaklaşsın. Oyuncular fazla açılırsa kamerayı en yakın oyuncuya kilitlemeyin; kadrajı genişletin ve görüş alanını en fazla 72°’ye çıkarın. Oyuncu ekran kenarına gelmeye başladığında kamera yerine oyuncu göstergesi kullanın.
- Duvar ve direk gizleme: Kamera görüş çizgisini kapatan direkleri kısa süreli saydamlaştırın. Oyuncu siluetini ve saldırı izini kapatan nesneler tamamen görünmezleşebilir.
- Görüş konisi: Oyuncunun 120° görüş konisi oyun kuralı olarak korunacaksa, kamera yukarı çıktığında düşman görünürlüğüyle karıştırmayın. Görsel olarak koni dışında kalan düşmanları silmek yerine gölge, siluet veya düşük opaklıkla gösterip oyun kuralına göre etkileşimlerini ayrı yönetin.
3. Oyun hissi: etki sırasına göre
- 1. İsabeti netleştirin: Kılıcın düşmana değdiği karede düşman animasyonu ve görsel efekt aynı noktada başlamalı. Her isabet için ayrı ve kısa bir ses kullanın. İsabetin anlaşılmadığı durumda daha fazla parçacık eklemek sorunu çözmez.
- 2. Hit-stop ekleyin: Normal düşman isabetinde saldırgan ve hedefte 0.04–0.06 sn duraklama deneyin. Kombo patlamasında 0.08–0.12 sn kullanın. Hareket duraklaması kısa olmalı; arka plan, kamera ve arayüzü bütünüyle dondurmayın.
- 3. Ekran sarsıntısını sınırlayın: Normal isabette hafif, yaklaşık 0.08 sn süren sarsıntı; kombo patlamasında daha güçlü, 0.16 sn süren sarsıntı kullanın. Sarsıntıyı oyuncu ayarlarından kapatma seçeneği ekleyin.
- 4. Saldırı izini katmanlandırın: Çizilen rota ince ve yön gösteren bir iz olsun. Kılıç savrulurken iz daha kalın ve parlak hale gelsin. İsabet anında kısa bir beyaz parıltı, ardından takım rengine dönen bir kuyruk kullanın.
- 5. Parçacıkları amaca göre kullanın: Kırmızı düşman kesilince az sayıda kırmızı kıvılcım ve taş parçası; sarı düşman kesilince kısa altın çizgiler ve toz kullanın. Kombo patlamasında X biçimli bir halka genişleyip sönsün. Parçacıklar düşmanın gittiği yönü ve isabet yerini kapatmamalı.
- 6. Sesleri katmanlayın: Çizgi çizilirken hafif bir gerilim sesi, bırakırken kısa bir kılıç ıslığı, isabette tok bir kesme sesi kullanın. Kombo için ayrı ve daha geniş stereo hissi veren bir ses kullanın. Aynı sesin art arda çalınmasını önlemek için küçük perde ve ses seviyesi varyasyonları ekleyin.
- 7. Hasar geri bildirimini güçlendirin: Takımın ortak canı azaldıkça ekran kenarında kısa, kontrollü bir uyarı ve arena ışığında hafif değişim olsun. Kalıcı kırmızı ekran filtresi kullanmayın; oyuncunun hedefleri görmesini zorlaştırır.
- 8. Koşu ve atılma hissi: Koşuda ayak tozu, atılmada kısa bir gölge izi ve net bir başlangıç sesi verin. Atılmanın başlangıç ve bitiş anı okunur olmalı; görsel efekt oyuncuyu veya düşman saldırılarını örtmemeli.
4. Çizgi-kılıç ve co-op için beş mekanik iyileştirmesi
- Çizgi uzunluğu ve enerji dengesi: Çizgi uzunluğu saldırı alanını belirlesin. Çok uzun çizgiler daha fazla enerji harcasın veya saldırı sonrası kısa toparlanma gerektirsin. Böylece her oyuncu sürekli en geniş saldırıyı kullanmaz.
- Çizgi başlangıcında tolerans: Fare çizgisi başlamadan önce 0.1–0.15 sn’lik küçük bir yön seçme toleransı tanıyın. Bu, çevik hareket sırasında yanlışlıkla saldırı başlamasını azaltır.
- X kombo için net pencere: İki oyuncunun çizgileri 0.4 sn içinde kesiştiğinde kombo oluşsun. Kesişim noktası yerine çizgilerin yakın geçtiği küçük bir tolerans yarıçapı ekleyin; başlangıç için 0.6 m deneyin. Başarı anını ekranda belirgin bir X işareti ve kısa sesle doğrulayın.
- Kombo rol çeşitliliği: X patlaması yalnızca hasar vermesin. Bir oyuncunun çizgisi düşmanları merkeze çeksin, diğerininki patlatsın; ya da iki çizgi aynı düşmana değdiğinde kısa sersemletme oluşsun. Bu tür bir rol ayrımı oyuncuların birlikte karar vermesini sağlar.
- Takım canına karşı kurtarma seçeneği: Ortak can azaldığında takım arkadaşını kısa bir etkileşimle ayağa kaldırma veya bir atılmayı feda ederek hasarı engelleme imkânı ekleyin. Kurtarma işlemi riskli ve kesilebilir olsun; takım arkadaşını kaldırmak otomatik ve bedelsiz hale gelmesin.
5. En yüksek etki sağlayacak ilk sekiz değişiklik
- Köşede tepe kamera geçişi: Kenar yaklaşımını algılayıp yükseklik, açı ve görüş alanını yumuşak geçişle artırın. Bu doğrudan kullanıcı geri bildirimini karşılar.
- Oyuncu ve düşman siluetlerini ayırın: Takım rengi, şapka bandı, düşman şekli ve saldırı ön uyarılarını uzaktan okunur hale getirin.
- Zemin ve arena katmanlarını kurun: Merkez alanı, kenar halkası ve direk kaidelerini farklı tonlarla ayırın. Kenar konumu ve hareket alanı daha anlaşılır olur.
- Çizgi-kılıç saldırısının aşamalarını görselleştirin: Çizim, bırakma, savrulma ve isabet için farklı iz ve ses kullanın. Oyuncu saldırısının ne zaman etkin olduğunu anlasın.
- İsabet geri bildirimini iyileştirin: Kısa hit-stop, net kesme sesi ve küçük isabet parıltısını birlikte kullanın. Önce bu temel hissi oturtup sonra efekt miktarını ayarlayın.
- X komboyu görünür ve güvenilir yapın: Kesişim toleransı, ortak ses ve X biçimli patlama ekleyin. Oyuncuların birlikte zamanlama yapmasını kolaylaştırın.
- Düşman niyetini önceden gösterin: Kırmızı ve sarı düşmanların saldırı hazırlıklarını farklı hareket ve efektlerle belirtin. Takımın tepki süresi artar.
- Takım canı ve oyuncu durumunu sade biçimde gösterin: Ortak canı belirgin bir HUD öğesiyle sunun; düşük can, düşen takım arkadaşı ve kombo fırsatı için ayrı, kısa göstergeler kullanın.