Proje: Çizgi Kılıç (Godot 4.8, GDScript).
WEB_TARAMA: artifacts/yaratik-karar/tarama-f221.md

FAIL f221_vaka_8: F221_SOGUMADA_YUKSEK_RAKIP_SKORA_RAGMEN_YAKLAS: beklenen=["hayatta_kal", true, "yaklas", -inf] gercek=["hayatta_kal", false, "yaklas", -inf]
İkinci değer (rakip skor > yaklas skoru) false. Vakanın amacı: soğumada yaklastan YÜKSEK skorlu bir rakip hedef olsa bile yaklas zorunlu seçilsin. Vaka kurulumunu, rakip hedef skoru yaklastan gerçekten yüksek olacak şekilde düzelt (ör. strateji ağırlığıyla); iddiayı gevşetme, oyun koduna dokunma. CRLF koru. Rapor 1 satır.
