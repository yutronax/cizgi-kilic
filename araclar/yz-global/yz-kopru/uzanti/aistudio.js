YZKopru("aistudio", {
  yeni: "https://aistudio.google.com/prompts/new_chat",
  sohbet: /\/prompts\/[A-Za-z0-9_-]{10,}/,
  kutu: 'textarea[aria-label="Enter a prompt"]',
  ekGirdisi: 'input[type="file"]',
  cevap: '[data-turn-role="Model"]',
  parca: "ms-text-chunk",
  mesgul: 'button[aria-label*="Stop"], button[aria-label*="stop"]',
  sabitBekleme: 3000,
  gonder: 'button.ms-button-primary', // 2026-12-16: Run düğmesinde aria-label yok, .run-button-label span var; aria-label'da 'run' geçen 'Run settings' paneli yanlışlıkla açılıyordu
  gonderBul: () => [...document.querySelectorAll('button')].find(b => b.querySelector('.run-button-label')?.textContent.trim() === 'Run'),
  gonderIslemi: async (editor, metin, bekle, ekYuklemesiniBekle) => {
    const ilkUrl = location.href;
    const kullaniciTuru = () => document.querySelectorAll('[data-turn-role="User"]').length;
    const ilkTurSayisi = kullaniciTuru();
    const gonderildi = async () => {
      // 2026-12-16: AI Studio adresi/turu geç güncelliyor -> 12 sn bekle; kutu boşaldıysa ya da Run yerine Stop çıktıysa da gönderildi say
      for (let i = 0; i < 60; i++) {
        const kutuBos = !(editor.value ?? editor.textContent ?? "").trim();
        const durdur = [...document.querySelectorAll('button')].some(b => b.offsetParent !== null && /^\s*stop/i.test(b.textContent || ""));
        if (kutuBos || durdur || kullaniciTuru() > ilkTurSayisi || (/\/prompts\/[^/]+/.test(location.pathname) && location.href !== ilkUrl)) return true;
        await bekle(200);
      }
      return false;
    };

    editor.focus();
    document.execCommand("selectAll");
    document.execCommand("insertText", false, metin);
    if (editor instanceof HTMLTextAreaElement) {
      editor.dispatchEvent(new InputEvent("input", {bubbles: true, inputType: "insertText", data: metin}));
      editor.dispatchEvent(new Event("change", {bubbles: true}));
    }
    console.debug('[yz-kopru]', 'metin-yazildi');
    await ekYuklemesiniBekle();

    let dugme = null;
    for (let i = 0; i < 30; i++) {
      dugme = ([...document.querySelectorAll('button')].find(b => b.offsetParent !== null && b.querySelector('.run-button-label')?.textContent.trim() === 'Run'));
      if (dugme && !dugme.disabled && dugme.getAttribute('aria-disabled') !== 'true') break;
      await bekle(100);
    }
    if (dugme && !dugme.disabled && dugme.getAttribute('aria-disabled') !== 'true') {
      for (const tur of ["pointerdown", "mousedown", "pointerup", "mouseup", "click"]) {
        const Olay = tur.startsWith("pointer") ? PointerEvent : MouseEvent;
        dugme.dispatchEvent(new Olay(tur, {bubbles: true, cancelable: true, view: window, button: 0, buttons: tur.endsWith("down") ? 1 : 0}));
      }
      if (await gonderildi()) return;
    }

    editor.dispatchEvent(new KeyboardEvent("keydown", {key: "Enter", code: "Enter", ctrlKey: true, bubbles: true, cancelable: true}));
    if (await gonderildi()) return;

    const sonuc = await chrome.runtime.sendMessage({tur: "aistudio-debugger-gonder"});
    if (!sonuc?.tamam) throw new Error(sonuc?.hata || "AI Studio debugger gonderimi basarisiz");
    if (!await gonderildi()) throw new Error("AI Studio gonderimi dogrulanamadi");
  }
});
