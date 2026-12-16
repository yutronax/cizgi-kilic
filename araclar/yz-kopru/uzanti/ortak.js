// 2026-12-16: içerik betikleri storage.session yerine storage.local kullanır (service worker uyurken erişim düzeyi henüz açılmamış oluyordu)
globalThis.YZKopru = async function YZKopru(site, ayar) {
  const bekle = ms => new Promise(resolve => setTimeout(resolve, ms));
  let aktifKimlik = "";
  const adim = deger => console.info('[yz-kopru]', deger, aktifKimlik);
  const anahtar = `is-${site}`;

  async function mesajGonder(mesaj, deneme = 3) {
    let sonHata = null;
    for (let i = 0; i < deneme; i++) {
      try {
        const cevap = await chrome.runtime.sendMessage(mesaj);
        if (cevap?.tamam === false && cevap.hata) throw new Error(cevap.hata);
        return cevap;
      } catch (hata) {
        sonHata = hata;
        await bekle(300 + i * 500);
      }
    }
    throw sonHata || new Error("Uzantı hizmeti yanıt vermedi");
  }

  function ekBaytlari(ek) {
    const ikili = atob(ek.icerik);
    const baytlar = new Uint8Array(ikili.length);
    for (let i = 0; i < ikili.length; i++) baytlar[i] = ikili.charCodeAt(i);
    return baytlar;
  }

  function dosyaOlustur(ek) {
    return new File([ekBaytlari(ek)], ek.ad, {type: ek.mime});
  }

  async function ekleriYukle(editor, ekler) {
    if (!ekler?.length) return true;
    adim("ek-yukleme-basladi");
    const dosyalar = ekler.map(dosyaOlustur);
    const aktarim = new DataTransfer();
    for (const dosya of dosyalar) aktarim.items.add(dosya);
    const girdi = [...document.querySelectorAll(ayar.ekGirdisi || 'input[type="file"]')].find(e => !e.disabled);
    try {
      if (girdi) {
        girdi.files = aktarim.files;
        girdi.dispatchEvent(new Event("change", {bubbles: true}));
      } else {
        const secenek = {bubbles: true, cancelable: true, dataTransfer: aktarim};
        const dropKabul = !editor.dispatchEvent(new DragEvent("drop", secenek));
        if (!dropKabul) editor.dispatchEvent(new ClipboardEvent("paste", {bubbles: true, cancelable: true, clipboardData: aktarim}));
      }
    } catch (_) {
      adim("ek-yukleme-basarisiz");
      return false;
    }
    adim("ek-sayfaya-verildi");
    return true;
  }

  function gonderDugmesi() {
    if (ayar.gonderBul) return ayar.gonderBul();
    if (ayar.gonder) return document.querySelector(ayar.gonder);
    return [...document.querySelectorAll("button")].find(b =>
      b.querySelector('.run-button-label')?.textContent.trim() === 'Run' ||
      /(send|submit|gönder|mesaj gönder)/i.test(b.getAttribute("aria-label") || b.title || ""));
  }

  async function ekYuklemesiniBekle(ekler) {
    if (!ekler?.length) return false;
    adim("ek-bekleme-basladi");
    const mesgulSecici = ayar.ekMesgul || 'progress, [role="progressbar"], [class*="spinner" i], [aria-label*="uploading" i], [data-testid*="uploading" i]';
    const bitis = Date.now() + 30000;
    while (Date.now() < bitis) {
      const dugme = gonderDugmesi();
      const etkin = dugme && !dugme.disabled && dugme.getAttribute("aria-disabled") !== "true";
      const yukleniyor = [...document.querySelectorAll(mesgulSecici)].some(e =>
        e.offsetParent !== null && !/complete|tamam|done/i.test(e.getAttribute("aria-label") || e.textContent || ""));
      if (etkin && !yukleniyor) {
        adim("ek-bekleme-bitti");
        return false;
      }
      await bekle(250);
    }
    adim("ek-bekleme-zaman-asimi");
    return true;
  }

  async function gonder(metin, ekler) {
    adim("gonderim-basladi");
    const editor = document.querySelector(ayar.kutu);
    if (!editor) throw new Error("istem kutusu bulunamadı");
    let ekDestekli = await ekleriYukle(editor, ekler);
    if (!ekDestekli && ekler?.length) {
      const cozum = ekler.map(ek => `\n\n=== ${ek.ad} ===\n${new TextDecoder().decode(ekBaytlari(ek))}`).join("");
      metin += cozum;
    }
    if (ayar.gonderIslemi) {
      let ekZamanAsimi = false;
      await ayar.gonderIslemi(editor, metin, bekle, async () => {
        ekZamanAsimi = ekDestekli && await ekYuklemesiniBekle(ekler);
        return ekZamanAsimi;
      });
      adim("gonderim-tetiklendi");
      if (!ekDestekli) return "ek-desteklenmedi";
      return ekZamanAsimi ? "ek-bekleme-zaman-asimi" : "tamam";
    }
    adim("metin-yaziliyor");
    editor.focus();
    if (editor instanceof HTMLTextAreaElement) {
      const setter = Object.getOwnPropertyDescriptor(HTMLTextAreaElement.prototype, "value").set;
      setter.call(editor, metin);
      editor.dispatchEvent(new InputEvent("input", {bubbles: true, inputType: "insertText", data: metin}));
    } else {
      document.execCommand("selectAll");
      document.execCommand("insertText", false, metin);
      editor.dispatchEvent(new InputEvent("input", {bubbles: true, inputType: "insertText", data: metin}));
    }
    adim("metin-yazildi");
    const ekZamanAsimi = ekDestekli && await ekYuklemesiniBekle(ekler);
    await bekle(400);
    const dugme = gonderDugmesi();
    if (dugme && !dugme.disabled && dugme.getAttribute("aria-disabled") !== "true") dugme.click();
    else editor.dispatchEvent(new KeyboardEvent("keydown", {key: "Enter", code: "Enter", bubbles: true}));
    adim("gonderim-tetiklendi");
    if (!ekDestekli) return "ek-desteklenmedi";
    return ekZamanAsimi ? "ek-bekleme-zaman-asimi" : "tamam";
  }

  function sonCevapMetni() {
    const tumu = [...document.querySelectorAll(ayar.cevap)];
    const son = tumu[tumu.length - 1];
    return (ayar.parca && son ? [...son.querySelectorAll(ayar.parca)].map(e => e.innerText.trim()).join("\n") : son?.innerText)?.trim() || "";
  }

  async function cevabiYolla(durum, metin, cevapDurumu) {
    adim("cevap-yollaniyor");
    await mesajGonder({tur: "cevap", veri: {...durum.soru, metin, url: location.href, durum: cevapDurumu}});
    await chrome.storage.local.set({[anahtar]: {...durum, asama: "bitti"}});
    adim("bitti");
  }

  async function cevabiIzle(durum) {
    adim("cevap-izleniyor");
    let onceki = "", sabitBaslangic = 0, eldeki = "";
    const bitis = Number(durum.izlemeBaslangic || Date.now()) + 180000;
    for (;;) {
      await bekle(500);
      eldeki = sonCevapMetni();
      const mesgul = ayar.mesgul && [...document.querySelectorAll(ayar.mesgul)].some(e => e.offsetParent !== null);
      if (eldeki && eldeki === onceki && !mesgul) {
        if (!sabitBaslangic) sabitBaslangic = Date.now();
        if (Date.now() - sabitBaslangic >= (ayar.sabitBekleme || 3000)) {
          await cevabiYolla(durum, eldeki, durum.gonderimDurumu || "tamam");
          return;
        }
      } else sabitBaslangic = 0;
      if (Date.now() >= bitis) {
        adim("zaman-asimi");
        await cevabiYolla(durum, eldeki, "zaman-asimi");
        return;
      }
      onceki = eldeki;
    }
  }

  async function calistir(durum) {
    aktifKimlik = String(durum.id || durum.soru?.id || durum.soru?.kimlik || "");
    adim(durum.asama);
    if (durum.asama === "bitti") return;
    try {
      if (durum.asama === "gonderilecek") {
        for (let i = 0; i < 150 && !document.querySelector(ayar.kutu); i++) await bekle(200);
        durum = {...durum, asama: "gonderildi", izlemeBaslangic: Date.now()};
        await chrome.storage.local.set({[anahtar]: durum});
        adim("gonderildi");
        const gonderimDurumu = await gonder(durum.soru.metin, durum.soru.ekler || []);
        durum = {...durum, gonderimDurumu};
        await chrome.storage.local.set({[anahtar]: durum});
      }
      await cevabiIzle(durum);
    } catch (hata) {
      await cevabiYolla(durum, `HATA: ${hata.message || hata}`, "hata").catch(() => {});
    }
  }

  async function yeniSohbeteGit(soru) {
    aktifKimlik = String(soru.id ?? soru.kimlik ?? "");
    const durum = {id: aktifKimlik, asama: "gonderilecek", soru};
    await chrome.storage.local.set({[anahtar]: durum});
    adim("gonderilecek");
    location.assign(ayar.yeni);
  }

  const kayit = await chrome.storage.local.get(anahtar);
  if (kayit[anahtar]) await calistir(kayit[anahtar]);

  for (;;) {
    try {
      const etkin = await chrome.storage.local.get(anahtar);
      if (!etkin[anahtar] || etkin[anahtar].asama === "bitti") {
        const cevap = await mesajGonder({tur: "sira", site});
        if (cevap?.soru) {
          await yeniSohbeteGit(cevap.soru);
          return;
        }
      }
    } catch (hata) {
      console.warn("YZ Köprü yoklama hatası", hata);
    } finally {
      await bekle(2000);
    }
  }
};
