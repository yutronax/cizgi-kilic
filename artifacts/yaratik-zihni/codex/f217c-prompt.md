Proje: Çizgi Kılıç. F2.17 ikinci düzeltme turu.
WEB_TARAMA: artifacts/yaratik-zihni/tarama-f217.md

ChatGPT web incelemesi (KARAR: RED, `artifacts/yaratik-zihni/inceleme-dd519015fed1.md`):
"[ORTA] calistir.gd ~1910 — F28_KUME_DAGILINCA_ESKI_UYE_BELIRMEZ, eski üyenin ayrılmadan ÖNCE etkin kümede tutulduğunu doğrulamıyor; eski üyeyi erken silen hatalı bir uygulama da testi geçer."
YAP (yalnız `godot/tests/calistir.gd`, bu vaka): taşımadan önceki `_dusunce_gosterimleri_guncelle()` çağrısından hemen sonra şunları kaydet ve beklentiye ekle: `m.dusunce_gosterimleri.has(1)` == true, temsilci (did 1) etiketi görünür ve metni "Yaklaş ×2". Ardından mevcut taşıma ve sonrası beklentileri aynen kalsın. Beklentiyi gevşetme, yalnız ekle.
Kurallar: başka hiçbir şey değişmez, silme yok, satır sonları aynı, `var x := <tipsiz>` yok, Godot çalıştırma, commit yok. Kısa rapor.
