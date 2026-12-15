Proje: Çizgi Kılıç (Godot 4.8). Önce DURUM.md oku.
WEB_TARAMA: artifacts/gorsel-tur/tarama-g2-celshader.md

ChatGPT web incelemesi RED (artifacts/gorsel-tur/inceleme-*.md son kayıt). Düzelt:
1. [ORTA] godot/shaders/post_process_outline.gdshader `linear_depth`: Compatibility renderer için NDC derinliği farklı. `#if CURRENT_RENDERER == RENDERER_COMPATIBILITY` ile `depth = depth * 2.0 - 1.0` uygula (Forward+/Mobile değişmez).
2. [ORTA] godot/tests/calistir.gd G2_AC1_OYUNCU_PARCLARI_VE_GLB_MESHLERI_CEL: her mesh3d için `mesh3d.mesh != null` ve `get_surface_count() > 0` değilse glb_cel = false (yanlış başarı/çökme olmasın). Beklenti gevşemez.
3. [KÜÇÜK] normal_threshold uniform'u kullanılmıyor: silme; yanına `// Rezerv: derinlik tabanlı çizgide kullanılmıyor (normal tabanlı çizgi low-poly'de yüzleri karartıyordu)` yorumu ekle.
Kurallar: silme yok; CRLF koru (main.gd, calistir.gd); tipsiz `:=` yok; Godot çalıştırma yok; commit yok; mevcut `# Uyarlandı` notlarını SİLME. Kısa rapor.
