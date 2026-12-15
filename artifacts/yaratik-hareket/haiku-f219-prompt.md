Görev F2.19 (Haiku): yaratık plan eylemleri harekete bağlansın.
WEB_TARAMA: artifacts/yaratik-hareket/tarama-plan-hareket.md
yaratik_ajan.gd hareket_hesapla: mesafe_koru → hedeften GUVENLI_MESAFE (6 m) geri çekil; takimi_ayir → hedef ile en yakın diğer (yalnız algılanan/visible) oyuncunun orta noktası, yoksa yaklaş; yaklas/tuket_hamle/ritmi_boz → DURMA_MESAFESI'ne yaklaş; gozle/boş → hareketsiz; arena yarıçapına kırp, Y korunur; ek parametreler opsiyonel (eski çağrılar aynı). main.gd çağrısı algılanan oyuncular + ARENA_APOTEM-0.8. Yeni f219 suite 10 test; mevcut testler değişmez.
