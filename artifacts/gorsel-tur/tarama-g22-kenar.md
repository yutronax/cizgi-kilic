WEB_TARAMA: chatgpt
TARIH: 2026-12-15 15:26

ChatGPT web (2026-12-15) G2.2 önerisi — post_process_outline.gdshader yalnız:
- fragment(): `continue` koşulsuz atlama kaldırılır. minus_valid/plus_valid hesaplanır. İkisi geçerli → mevcut pair_edge (değişmez). İkisi de geçersiz → continue. Yalnız biri geçerli → tek taraflı yol.
- Tek taraflı yol (ChatGPT'nin "daha güvenilir alternatif"i, eğim telafisini korur — SEÇİLEN): geçerli yönde ikinci komşu de örneklenir (uv1 = merkez ± offset, uv2 = merkez ± 2*offset). Perspektifte ters derinlik doğrusal: merkez tahmini inv_pred = 2*(1/d1) - (1/d2), predicted = 1/max(inv_pred,1e-6), edge = abs(center - predicted); ortografikte edge = abs(2*d1 - d2 - center). distance_scale = max(1, min(center, d1, d2)*0.1); step(threshold*distance_scale, edge). uv2 de ekran dışındaysa basit tek komşu: edge = abs(center - d1), eşik threshold*distance_scale*2.0 (koruyucu katsayı).
- pair_edge, linear_depth, Compatibility #if, uniform'lar değişmez. Riskler: kenarda kavisli yüzeyde yanlış pozitif; 2.0 katsayısı deneysel; ek texture okuması yalnız kenar piksellerinde.
