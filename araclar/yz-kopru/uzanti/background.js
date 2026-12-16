// Oturum deposunu içerik betiklerine aç (varsayılan: yalnız uzantı sayfaları) — 2026-12-16
chrome.storage.session.setAccessLevel({accessLevel: "TRUSTED_AND_UNTRUSTED_CONTEXTS"}).catch(() => {});

const KILIT_ZAMAN_ASIMI = 15000;
const kilitAnahtari = site => `sahip-${site}`;
const siteDesenleri = {
  chatgpt: "https://chatgpt.com/*",
  gemini: "https://gemini.google.com/*",
  aistudio: "https://aistudio.google.com/*",
  deepseek: "https://chat.deepseek.com/*"
};

async function istek(yol, secenek = {}) {
  const {anahtar = ""} = await chrome.storage.local.get("anahtar");
  if (!anahtar) throw new Error("Anahtar ayarlanmamış");
  return fetch(`http://127.0.0.1:8766${yol}`, {
    ...secenek,
    headers: {...secenek.headers, "Content-Type": "application/json", "X-Kopru": anahtar}
  });
}

chrome.runtime.onMessage.addListener((mesaj, gonderen, yanit) => {
  (async () => {
    if (mesaj.tur === "durum") {
      const cevap = await istek("/durum");
      yanit({tamam: cevap.ok, kod: cevap.status});
      return;
    }
    const sekmeId = gonderen.tab?.id;
    if (!sekmeId) return yanit({tamam: false});
    if (mesaj.tur === "aistudio-debugger-gonder") {
      if (!gonderen.tab.url?.startsWith("https://aistudio.google.com/")) return yanit({tamam: false, hata: "Gecersiz sekme"});
      const hedef = {tabId: sekmeId};
      try {
        await chrome.debugger.attach(hedef, "1.3");
        await chrome.debugger.sendCommand(hedef, "Input.dispatchKeyEvent", {type: "keyDown", key: "Control", code: "ControlLeft", windowsVirtualKeyCode: 17});
        await chrome.debugger.sendCommand(hedef, "Input.dispatchKeyEvent", {type: "rawKeyDown", key: "Enter", code: "Enter", windowsVirtualKeyCode: 13, modifiers: 2});
        await chrome.debugger.sendCommand(hedef, "Input.dispatchKeyEvent", {type: "keyUp", key: "Enter", code: "Enter", windowsVirtualKeyCode: 13, modifiers: 2});
        await chrome.debugger.sendCommand(hedef, "Input.dispatchKeyEvent", {type: "keyUp", key: "Control", code: "ControlLeft", windowsVirtualKeyCode: 17});
        yanit({tamam: true});
      } finally {
        await chrome.debugger.detach(hedef).catch(() => {});
      }
      return;
    }
    if (mesaj.tur === "sira") {
      const sekmeler = await chrome.tabs.query({url: siteDesenleri[mesaj.site]});
      const ilk = sekmeler.filter(s => s.id).sort((a, b) => a.id - b.id)[0];
      if (!ilk || ilk.id !== sekmeId) return yanit({tamam: true, soru: null});
      const anahtar = kilitAnahtari(mesaj.site);
      const kayit = (await chrome.storage.session.get(anahtar))[anahtar];
      if (kayit && kayit.sekmeId !== sekmeId && Date.now() - kayit.sonYoklama < KILIT_ZAMAN_ASIMI) {
        return yanit({tamam: true, soru: null});
      }
      await chrome.storage.session.set({[anahtar]: {sekmeId, sonYoklama: Date.now()}});
      const cevap = await istek(`/sira?site=${encodeURIComponent(mesaj.site)}`);
      const soru = cevap.status === 204 ? null : await cevap.json();
      if (!soru) await chrome.storage.session.remove(anahtar);
      yanit({tamam: cevap.ok, soru});
      return;
    }
    if (mesaj.tur === "cevap") {
      try {
        const cevap = await istek("/cevap", {method: "POST", body: JSON.stringify(mesaj.veri)});
        yanit({tamam: cevap.ok});
      } finally {
        if (siteDesenleri[mesaj.veri?.site]) await chrome.storage.session.remove(kilitAnahtari(mesaj.veri.site));
      }
    }
  })().catch(hata => yanit({tamam: false, hata: String(hata.message || hata)}));
  return true;
});

chrome.tabs.onRemoved.addListener(sekmeId => {
  (async () => {
    for (const site of Object.keys(siteDesenleri)) {
      const anahtar = kilitAnahtari(site);
      const kayit = (await chrome.storage.session.get(anahtar))[anahtar];
      if (kayit?.sekmeId === sekmeId) await chrome.storage.session.remove(anahtar);
    }
  })();
});

chrome.tabs.onUpdated.addListener((sekmeId, degisim) => {
  if (degisim.status !== "loading") return;
  (async () => {
    for (const site of Object.keys(siteDesenleri)) {
      const anahtar = kilitAnahtari(site);
      const kayit = (await chrome.storage.session.get(anahtar))[anahtar];
      if (kayit?.sekmeId === sekmeId) await chrome.storage.session.remove(anahtar);
    }
  })();
});
