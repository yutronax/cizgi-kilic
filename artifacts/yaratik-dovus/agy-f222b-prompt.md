Proje: Çizgi Kılıç (Godot 4.8, GDScript).
WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

F2.22 2. tur. Test koşusu çöküyor:
SCRIPT ERROR: Parse Error: Cannot infer the type of "kontrol_yok" variable because the value doesn't have a set type.
Düzelt: "kontrol_yok" ve senin eklediğin tüm `:=` satırlarında tipi çıkarılamayan ifadeleri açık tiple yaz (`var x: bool = ...`). Mantığa dokunma. CRLF koru (main.gd, calistir.gd). Rapor 1 satır.
