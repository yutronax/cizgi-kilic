WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

# O7: oyuncu saldırı ve ölüm animasyonu (kullanıcı oynadı)
1. **Saldırı yanlış animasyon:** normal saldırı `saldir2` (Two Hand Sword Combo, 3,3 sn) oynasın (kullanıcı kararı). Vuruş anı (hasar zamanı) ve saldırı bekleme süresi bu animasyona göre ayarlansın: vuruş karesini animasyondan ölç (kılıcın en hızlı/en ileri olduğu an; gerekirse sabit, ör. ilk vuruş ~0,6 sn) ve testte sabitle. Stamina 25 kalır.
2. **Ölüm animasyonu oynamıyor:** oyuncu ölünce `olum` (Death From The Front) döngüsüz oynasın ve son karede kalsın; ölü oyuncuda başka animasyon (idle/yürü) onu ezmesin; diriliş/yeniden doğmada idle'a dön. Hem host hem istemcide (ağ durumu ölü bayrağıyla) oynasın.
Testler: saldırıda assigned_animation == "saldir2"; ölümde "olum" ve 5 sn sonra hâlâ "olum" (son kare); diriliş sonrası "idle". Eski testleri gevşetme, saldir1 bekleyen testleri gerekçeli güncelle. Kısa rapor.
