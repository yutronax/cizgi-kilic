Proje: Çizgi Kılıç (Godot 4.8, GDScript).
WEB_TARAMA: artifacts/yaratik-hareket/tarama-f2191.md

godot/tests/calistir.gd f219 vaka 21 parse hatası:
SCRIPT ERROR: Parse Error: Cannot infer the type of "gorunmez_xz_menzilde" variable because the value doesn't have a set type.
SCRIPT ERROR: Parse Error: Cannot infer the type of "gorunmez_visible_false" variable because the value doesn't have a set type.
Düzelt: bu değişkenlerde `:=` yerine açık tip (`var x: bool = ...`) kullan; aynı vakada başka tipi çıkarılamayan `:=` varsa onları da. Mantığa dokunma. CRLF koru. Rapor 1 satır.
