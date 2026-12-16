WEB_TARAMA: artifacts/yaratik-dovus/tarama-harita.md

# W3b: yz-kopru uzantısı — AI Studio gönderimi

Durum: `araclar/yz-kopru/uzanti/aistudio.js` metni editöre yazıyor ama GÖNDERMİYOR; kullanıcı elle Enter'a basınca gidiyor. ChatGPT/Gemini/DeepSeek çalışıyor.

Bilinen (eski Playwright notları, `~/.claude/skills/ai-araclari/web_sor.js`): AI Studio Angular; değer JS ile atanınca model güncellenmiyor, Run düğmesi pasif kalıyor; DOM `click()` Angular düğmesini tetiklemedi; gerçek tuş (End, boşluk, Backspace) sonrası Ctrl+Enter / gerçek tıklama çalıştı.

Yap — gerçek sitede deneyemezsin; şu sırayla ZİNCİR kur, her adımdan sonra "gönderildi mi" kontrol et, gönderildiyse dur:
1. Editöre `document.execCommand('insertText')` ile yaz (gerçek `beforeinput/input` olayları üretir), ardından `textarea` için `input` + `change` olaylarını `bubbles:true` ile tetikle; Run düğmesinin `disabled` kalkmasını bekle (≤3 sn); sonra düğmeye `pointerdown/mousedown/pointerup/mouseup/click` dizisini gönder.
2. Olmazsa: `keydown` Ctrl+Enter (key:'Enter', code:'Enter', ctrlKey:true, bubbles:true) editöre.
3. Olmazsa son çare: arka planda `chrome.debugger` ile `Input.dispatchKeyEvent` (Ctrl+Enter) — yalnız AI Studio sekmesine, iş bitince detach; manifest'e `debugger` izni ekle ve KURULUM.md'ye "Edge 'hata ayıklanıyor' çubuğu gösterebilir" notu yaz.
Gönderildi sayımı: yeni kullanıcı turu eklendi ya da URL /prompts/<id> oldu.

Ayrıca: KURULUM.md'deki port 8765 → 8766 (sunucu 8766'ya taşındı).
Kısa rapor: hangi yöntem seçildi + değişen dosyalar. Gerçek denemeyi Claude yapacak.
