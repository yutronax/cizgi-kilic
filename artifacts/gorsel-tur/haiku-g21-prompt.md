Görev G2.1 (Haiku): iki shader iyileştirmesi.
WEB_TARAMA: artifacts/gorsel-tur/tarama-g21-shader.md
1. cel_diffuse: bant sonrası ATTENUATION yalnız yönsel olmayan ışıkta ayrıca uygulanır (LIGHT_IS_DIRECTIONAL); DirectionalLight görünümü değişmez.
2. post_process_outline fragment(): eğim telafili kenar algılama — 4 karşılıklı çift, perspektifte ters derinlik düzlem tahmini, ortografikte ikinci türev; linear_depth, Compatibility #if bloğu ve uniform'lar aynen kalır.
Kurallar: yalnız 3 shader dosyası + DURUM.md; testler 247/0 kalmalı.
