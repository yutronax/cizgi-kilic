// Oturum deposunu içerik betiklerine aç (varsayılan: yalnız uzantı sayfaları) — 2026-12-16
chrome.storage.session.setAccessLevel({accessLevel: "TRUSTED_AND_UNTRUSTED_CONTEXTS"}).catch(() => {});

const KILIT_ZAMAN_ASIMI = 15000;
const NABIZ_ZAMAN_ASIMI = 30000;
const YENILEME_BEKLEME = 60000;
const ALARM_ADI = "bekleyen-is-kontrolu";
const kilitAnahtari = site => `sahip-${site}`;
const nabizAnahtari = site => `nabiz-${site}`;
const yenilemeAnahtari = site => `yenileme-${site}`;
const etkinlikAnahtari = pencereId => `etkinlik-${pencereId}`;
const islemde = new Set();
const siteDesenleri = {
  chatgpt: "https://chatgpt.com/*",
  gemini: "https://gemini.google.com/*",
  aistudio: "https://aistudio.google.com/*",
  deepseek: "https://chat.deepseek.com/*",
  perplexity: "https://www.perplexity.ai/*",
  grok: "https://grok.com/*",
  manus: "https://manus.im/*"
};
const siteAdresleri = {
  chatgpt: "https://chatgpt.com/",
  gemini: "https://gemini.google.com/app",
  aistudio: "https://aistudio.google.com/",
  deepseek: "https://chat.deepseek.com/",
  perplexity: "https://www.perplexity.ai/",
  grok: "https://grok.com/",
  manus: "https://manus.im/"
};

function dogruOrigin(site, url) {
  try {
    return Object.hasOwn(siteAdresleri, site) && new URL(url).origin === new URL(siteAdresleri[site]).origin;
  } catch (_) { return false; }
}

async function istek(yol, secenek = {}) {
  const {anahtar = ""} = await chrome.storage.local.get("anahtar");
  if (!anahtar) throw new Error("Anahtar ayarlanmamış");
  return fetch(`http://127.0.0.1:8766${yol}`, {
    ...secenek,
    headers: {...secenek.headers, "Content-Type": "application/json", "X-Kopru": anahtar}
  });
}

async function isDurumu(id) {
  const cevap = await istek(`/is-durum?id=${encodeURIComponent(id)}`);
  if (!cevap.ok) throw new Error(`Is durumu: ${cevap.status}`);
  return (await cevap.json()).durum;
}

async function aistudioEtkinlikAyir(sekme) {
  if (!sekme?.id || !sekme.windowId) return false;
  const anahtar = etkinlikAnahtari(sekme.windowId);
  const kayit = (await chrome.storage.session.get(anahtar))[anahtar];
  if (kayit && kayit.sekmeId !== sekme.id) return false;
  if (!kayit) {
    const [onceki] = await chrome.tabs.query({active: true, windowId: sekme.windowId});
    await chrome.storage.session.set({[anahtar]: {sekmeId: sekme.id, oncekiSekmeId: onceki?.id || null, etkin: false}});
  }
  return true;
}

async function aistudioEtkinlestir(sekme) {
  if (!await aistudioEtkinlikAyir(sekme)) return false;
  await chrome.tabs.update(sekme.id, {active: true});
  const anahtar = etkinlikAnahtari(sekme.windowId);
  const kayit = (await chrome.storage.session.get(anahtar))[anahtar];
  await chrome.storage.session.set({[anahtar]: {...kayit, etkin: true}});
  return true;
}

async function aistudioEtkinliginiBirak(sekme) {
  if (!sekme?.id || !sekme.windowId) return;
  const anahtar = etkinlikAnahtari(sekme.windowId);
  const kayit = (await chrome.storage.session.get(anahtar))[anahtar];
  if (kayit?.sekmeId !== sekme.id) return;
  try {
    if (kayit.etkin && kayit.oncekiSekmeId && kayit.oncekiSekmeId !== sekme.id) {
      await chrome.tabs.update(kayit.oncekiSekmeId, {active: true});
    }
  } finally {
    await chrome.storage.session.remove(anahtar);
  }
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
    const site = mesaj.tur === "cevap" ? mesaj.veri?.site : mesaj.site;
    if (["nabiz", "sira", "cevap"].includes(mesaj.tur) &&
        (!dogruOrigin(site, gonderen.tab.url) || !dogruOrigin(site, gonderen.url || gonderen.tab.url))) {
      return yanit({tamam: false, hata: "Gecersiz site"});
    }
    if (mesaj.tur === "nabiz") {
      if (islemde.has(site)) return yanit({tamam: true});
      islemde.add(site);
      try {
      const anahtar = kilitAnahtari(site);
      const sahip = (await chrome.storage.session.get(anahtar))[anahtar];
      if (sahip && sahip.sekmeId !== sekmeId) return yanit({tamam: true});
      if (!sahip) {
        const sekmeler = await chrome.tabs.query({url: siteDesenleri[site]});
        const ilk = sekmeler.filter(s => s.id).sort((a, b) => a.id - b.id)[0];
        if (ilk?.id !== sekmeId) return yanit({tamam: true});
      }
      await chrome.storage.session.set({[nabizAnahtari(mesaj.site)]: {site: mesaj.site, tabId: sekmeId, zaman: Date.now()}});
      if (sahip?.sekmeId === sekmeId) await chrome.storage.session.set({[anahtar]: {...sahip, sonYoklama: Date.now()}});
      yanit({tamam: true});
      } finally {
        islemde.delete(site);
      }
      return;
    }
    if (mesaj.tur === "sahip") {
      if (!dogruOrigin(site, gonderen.tab.url) || !dogruOrigin(site, gonderen.url || gonderen.tab.url)) return yanit({tamam: false, hata: "Gecersiz site"});
      if (islemde.has(site)) return yanit({tamam: true, sahip: false});
      islemde.add(site);
      try {
      const anahtar = kilitAnahtari(site);
      const sahip = (await chrome.storage.session.get(anahtar))[anahtar];
      if (await isDurumu(mesaj.id) !== "teslim") {
        if (sahip?.isId === mesaj.id) await chrome.storage.session.remove(anahtar);
        return yanit({tamam: true, sahip: false, bitti: true});
      }
      if (!sahip?.isId || sahip.isId !== mesaj.id) return yanit({tamam: true, sahip: false});
      if (sahip?.sekmeId === sekmeId) return yanit({tamam: true, sahip: true});
      if (sahip && Date.now() - sahip.sonYoklama < KILIT_ZAMAN_ASIMI) return yanit({tamam: true, sahip: false});
      const sekmeler = await chrome.tabs.query({url: siteDesenleri[site]});
      const ilk = sekmeler.filter(s => s.id).sort((a, b) => a.id - b.id)[0];
      if (!ilk || ilk.id !== sekmeId) return yanit({tamam: true, sahip: false});
      await chrome.storage.session.set({[anahtar]: {...sahip, sekmeId, sonYoklama: Date.now()}});
      return yanit({tamam: true, sahip: true});
      } finally {
        islemde.delete(site);
      }
    }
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
      if (islemde.has(site)) return yanit({tamam: true, soru: null});
      islemde.add(site);
      try {
      const sekmeler = await chrome.tabs.query({url: siteDesenleri[mesaj.site]});
      const ilk = sekmeler.filter(s => s.id).sort((a, b) => a.id - b.id)[0];
      if (!ilk || ilk.id !== sekmeId) return yanit({tamam: true, soru: null});
      const anahtar = kilitAnahtari(mesaj.site);
      const kayit = (await chrome.storage.session.get(anahtar))[anahtar];
      if (kayit) {
        if (kayit.isId && await isDurumu(kayit.isId) === "teslim") return yanit({tamam: true, soru: null});
        if (!kayit.isId && Date.now() - kayit.sonYoklama < KILIT_ZAMAN_ASIMI) return yanit({tamam: true, soru: null});
        await chrome.storage.session.remove(anahtar);
      }
      if (mesaj.site === "aistudio" && !await aistudioEtkinlikAyir(gonderen.tab)) {
        return yanit({tamam: true, soru: null});
      }
      await chrome.storage.session.set({[anahtar]: {sekmeId, sonYoklama: Date.now()}});
      try {
        const cevap = await istek(`/sira?site=${encodeURIComponent(mesaj.site)}`);
        if (!cevap.ok) throw new Error(`Sira istegi: ${cevap.status}`);
        const soru = cevap.status === 204 ? null : await cevap.json();
        if (!soru) await chrome.storage.session.remove(anahtar);
        else await chrome.storage.session.set({[anahtar]: {sekmeId, windowId: gonderen.tab.windowId, isId: soru.id, cikti: soru.cikti, baslangic: Date.now(), sonYoklama: Date.now()}});
        if (soru && mesaj.site === "aistudio") await aistudioEtkinlestir(gonderen.tab);
        if (!soru && mesaj.site === "aistudio") await aistudioEtkinliginiBirak(gonderen.tab);
        yanit({tamam: cevap.ok, soru});
      } catch (hata) {
        const sahip = (await chrome.storage.session.get(anahtar))[anahtar];
        if (!sahip?.isId) await chrome.storage.session.remove(anahtar);
        if (mesaj.site === "aistudio") await aistudioEtkinliginiBirak(gonderen.tab);
        throw hata;
      }
      } finally {
        islemde.delete(site);
      }
      return;
    }
    if (mesaj.tur === "cevap") {
      const anahtar = kilitAnahtari(site);
      const sahip = (await chrome.storage.session.get(anahtar))[anahtar];
      if (sahip?.sekmeId !== sekmeId || sahip?.isId !== mesaj.veri?.id) return yanit({tamam: false, hata: "Is sahibi degil"});
      if (islemde.has(site)) return yanit({tamam: false, hata: "Islem suruyor"});
      islemde.add(site);
      try {
        const cevap = await istek("/cevap", {method: "POST", body: JSON.stringify(mesaj.veri)});
        if (cevap.ok) {
          if (mesaj.veri?.site === "aistudio") await aistudioEtkinliginiBirak(gonderen.tab);
          await chrome.storage.session.remove(anahtar);
        }
        yanit({tamam: cevap.ok});
      } finally {
        islemde.delete(site);
      }
    }
  })().catch(hata => yanit({tamam: false, hata: String(hata.message || hata)}));
  return true;
});

async function bekleyenleriKontrolEt() {
  const cevap = await istek("/bekleyen");
  if (!cevap.ok) return;
  const bekleyenler = await cevap.json();
  const ilkler = JSON.parse(cevap.headers.get("X-Kopru-Ilkler") || "{}");
  const simdi = Date.now();
  for (const [site, adet] of Object.entries(bekleyenler)) {
    if (!siteDesenleri[site] || Number(adet) <= 0) continue;
    if (islemde.has(site)) continue;
    const sahip = (await chrome.storage.session.get(kilitAnahtari(site)))[kilitAnahtari(site)];
    if (sahip?.isId && await isDurumu(sahip.isId) === "teslim") continue;
    const sekmeler = await chrome.tabs.query({url: siteDesenleri[site]});
    const sekme = sekmeler.filter(deger => deger.id).sort((a, b) => a.id - b.id)[0];
    const kayitlar = await chrome.storage.session.get([nabizAnahtari(site), yenilemeAnahtari(site)]);
    const nabiz = kayitlar[nabizAnahtari(site)];
    const yenileme = kayitlar[yenilemeAnahtari(site)];
    const isId = ilkler[site];
    const ayni = yenileme?.id === isId;
    const sonYenileme = ayni ? Number(yenileme.zaman || 0) : 0;
    if ((!sekme || !nabiz || nabiz.tabId !== sekme.id || simdi - Number(nabiz.zaman || 0) > NABIZ_ZAMAN_ASIMI) && simdi - sonYenileme >= YENILEME_BEKLEME) {
      if (isId && ayni && yenileme.adet >= 2) {
        islemde.add(site);
        try {
          const alinan = await istek(`/sira?site=${encodeURIComponent(site)}&id=${encodeURIComponent(isId)}`);
          if (alinan.status !== 200) continue;
          const soru = await alinan.json();
          await istek("/cevap", {method: "POST", body: JSON.stringify({id: soru.id, site, cikti: soru.cikti, metin: "", url: new URL(siteAdresleri[site]).origin, durum: "hata", kod: "NO_OPERATION", neden: "iki yenilemeden sonra nabiz yok", sure_ms: 0})});
        } finally {
          islemde.delete(site);
        }
      } else {
        if (!sekme) await chrome.tabs.create({url: siteAdresleri[site], active: false});
        else await chrome.tabs.reload(sekme.id);
        await chrome.storage.session.set({[yenilemeAnahtari(site)]: {id: isId, zaman: simdi, adet: ayni ? Number(yenileme.adet || 0) + 1 : 1}});
      }
    }
  }
}

chrome.runtime.onInstalled.addListener(() => chrome.alarms.create(ALARM_ADI, {periodInMinutes: 1 / 3}));
chrome.runtime.onStartup.addListener(() => chrome.alarms.create(ALARM_ADI, {periodInMinutes: 1 / 3}));
chrome.alarms.create(ALARM_ADI, {periodInMinutes: 1 / 3});
chrome.alarms.onAlarm.addListener(alarm => {
  if (alarm.name === ALARM_ADI) bekleyenleriKontrolEt().catch(() => {});
});

chrome.tabs.onRemoved.addListener(sekmeId => {
  (async () => {
    for (const site of Object.keys(siteDesenleri)) {
      if (islemde.has(site)) continue;
      const anahtar = kilitAnahtari(site);
      const kayit = (await chrome.storage.session.get(anahtar))[anahtar];
      if (kayit?.sekmeId === sekmeId) {
        await chrome.storage.session.set({[anahtar]: {...kayit, sonYoklama: 0}});
        if (site === "aistudio") await aistudioEtkinliginiBirak({id: sekmeId, windowId: kayit.windowId}).catch(() => {});
      }
    }
  })();
});

chrome.tabs.onUpdated.addListener((sekmeId, degisim) => {
  if (!degisim.url) return;
  (async () => {
    for (const site of Object.keys(siteDesenleri)) {
      const anahtar = kilitAnahtari(site);
      const sahip = (await chrome.storage.session.get(anahtar))[anahtar];
      if (sahip?.sekmeId !== sekmeId || !sahip.isId || dogruOrigin(site, degisim.url) || islemde.has(site)) continue;
      islemde.add(site);
      try {
        const url = new URL(degisim.url);
        const giris = /^(accounts\.google\.com|auth\.openai\.com|accounts\.x\.com)$/i.test(url.hostname) || /\/(login|signin|sign-in|auth|signup)(\/|$)/i.test(url.pathname);
        const veri = {id: sahip.isId, site, cikti: sahip.cikti, metin: "", url: new URL(siteAdresleri[site]).origin, durum: "hata", kod: giris ? "AUTH_REQUIRED" : "NO_OPERATION", neden: giris ? "manuel oturum acma gerekli" : "saglayici origin degisti", sure_ms: Date.now() - sahip.baslangic};
        const cevap = await istek("/cevap", {method: "POST", body: JSON.stringify(veri)});
        if (cevap.ok) {
          if (site === "aistudio") await aistudioEtkinliginiBirak({id: sekmeId, windowId: sahip.windowId}).catch(() => {});
          await chrome.storage.session.remove(anahtar);
        }
      } finally {
        islemde.delete(site);
      }
    }
  })().catch(() => {});
});
