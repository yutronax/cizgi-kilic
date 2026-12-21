import json
import shutil
import subprocess
import unittest
from pathlib import Path


KOK = Path(__file__).parents[1] / "uzanti"


class UzantiTesti(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.aistudio = (KOK / "aistudio.js").read_text(encoding="utf-8")
        cls.background = (KOK / "background.js").read_text(encoding="utf-8")
        cls.ortak = (KOK / "ortak.js").read_text(encoding="utf-8")
        cls.gemini = (KOK / "gemini.js").read_text(encoding="utf-8")
        cls.manifest = json.loads((KOK / "manifest.json").read_text(encoding="utf-8"))

    def test_aistudio_exec_command_ile_yazar(self):
        self.assertIn('document.execCommand("insertText", false, metin)', self.aistudio)
        self.assertIn('new Event("change", {bubbles: true})', self.aistudio)

    def test_aistudio_gercek_fare_olay_zincirini_kullanir(self):
        self.assertIn('["pointerdown", "mousedown", "pointerup", "mouseup", "click"]', self.aistudio)

    def test_aistudio_ctrl_enter_yedegi_var(self):
        self.assertIn('ctrlKey: true', self.aistudio)
        self.assertIn('tur: "aistudio-debugger-gonder"', self.aistudio)

    def test_debugger_yalniz_aistudio_sekmesinde_kullanilir_ve_ayrilir(self):
        self.assertIn('startsWith("https://aistudio.google.com/")', self.background)
        self.assertIn('chrome.debugger.detach(hedef)', self.background)

    def test_aistudio_isi_sekmeyi_kendi_penceresinde_etkinlestirir(self):
        self.assertIn("await chrome.tabs.update(sekme.id, {active: true})", self.background)
        self.assertIn("chrome.tabs.query({active: true, windowId: sekme.windowId})", self.background)
        self.assertNotIn("chrome.windows.update", self.background)

    def test_aistudio_cevabindan_sonra_onceki_sekmeye_doner(self):
        cevap = self.background.index('istek("/cevap"')
        birak = self.background.index("aistudioEtkinliginiBirak(gonderen.tab)", cevap)
        self.assertLess(cevap, birak)
        self.assertIn("chrome.tabs.update(kayit.oncekiSekmeId, {active: true})", self.background)

    def test_aistudio_etkinlik_sahibi_isi_bitene_kadar_birakilmaz(self):
        self.assertIn("if (kayit && kayit.sekmeId !== sekme.id) return false", self.background)
        self.assertIn("etkinlikAnahtari(sekme.windowId)", self.background)
        self.assertLess(self.background.index("aistudioEtkinlikAyir(gonderen.tab)"), self.background.index('istek(`/sira?site='))

    def test_manifest_debugger_izni_ve_8766_adresi_icerir(self):
        self.assertIn("debugger", self.manifest["permissions"])
        self.assertIn("http://127.0.0.1:8766/*", self.manifest["host_permissions"])

    def test_bekleyen_is_nabiz_yokken_sekmeyi_yeniler(self):
        self.assertIn('istek("/bekleyen")', self.background)
        self.assertIn("simdi - Number(nabiz.zaman || 0) > NABIZ_ZAMAN_ASIMI", self.background)
        self.assertIn("await chrome.tabs.reload(sekme.id)", self.background)

    def test_bekleyen_is_sekme_yokken_arka_planda_acar(self):
        self.assertIn("if (!sekme)", self.background)
        self.assertIn("chrome.tabs.create({url: siteAdresleri[site], active: false})", self.background)

    def test_ayni_sekme_altmis_saniye_icinde_yeniden_yenilenmez(self):
        self.assertIn("const YENILEME_BEKLEME = 60000", self.background)
        self.assertIn("simdi - sonYenileme >= YENILEME_BEKLEME", self.background)

    def test_icerik_betigi_her_sira_yoklamasindan_once_nabiz_yollar(self):
        nabiz = self.ortak.index('tur: "nabiz"')
        sira = self.ortak.index('tur: "sira"')
        self.assertLess(nabiz, sira)

    def test_manifest_tabs_ve_alarms_izinlerini_icerir(self):
        self.assertIn("tabs", self.manifest["permissions"])
        self.assertIn("alarms", self.manifest["permissions"])

    def test_yoklama_hata_olsa_da_finally_ile_iki_saniyede_surer(self):
        self.assertIn("for (;;) {", self.ortak)
        self.assertIn("} finally {\n      await bekle(2000);", self.ortak)
        self.assertNotIn("setInterval(async", self.ortak)

    def test_service_worker_mesaji_yeniden_dener(self):
        self.assertIn("async function mesajGonder", self.ortak)
        self.assertIn("chrome.runtime.sendMessage(mesaj)", self.ortak)

    def test_her_is_yeni_sohbete_yonlenir_ve_bekleyeni_saklar(self):
        self.assertIn('asama: "gonderilecek"', self.ortak)
        self.assertIn("chrome.storage.local.set({[anahtar]: durum})", self.ortak)
        self.assertIn("location.assign(ayar.yeni)", self.ortak)

    def test_sayfa_yenilenince_gonderilmis_is_yalniz_cevabi_izler(self):
        self.assertIn('if (durum.asama === "gonderilecek")', self.ortak)
        self.assertIn("await cevabiIzle(durum)", self.ortak)
        self.assertIn('asama: "gonderildi"', self.ortak)

    def test_cevap_yollandiktan_sonra_is_biter(self):
        self.assertIn('asama: "bitti"', self.ortak)
        self.assertLess(self.ortak.index('tur: "cevap"'), self.ortak.index('asama: "bitti"'))

    def test_kilit_on_bes_saniyede_duser(self):
        self.assertIn("const KILIT_ZAMAN_ASIMI = 15000", self.background)
        self.assertIn("Date.now() - kayit.sonYoklama < KILIT_ZAMAN_ASIMI", self.background)

    def test_kilit_cevap_sekme_kapanma_ve_yenilenmede_birakilir(self):
        self.assertIn("chrome.tabs.onRemoved.addListener", self.background)
        self.assertIn("chrome.tabs.onUpdated.addListener", self.background)

    def test_durdurma_yokken_uc_saniye_sabit_cevap_bekler(self):
        self.assertIn("eldeki === onceki && !mesgul", self.ortak)
        self.assertIn("Date.now() - sabitBaslangic >= (ayar.sabitBekleme || 3000)", self.ortak)
        self.assertIn('button[data-test-id="stop-button"]', self.gemini)
        self.assertIn("sabitBekleme: 3000", self.gemini)
        self.assertIn("sabitBekleme: 3000", self.aistudio)

    def test_bos_model_metni_bitis_sayilmaz(self):
        self.assertIn("if (eldeki && eldeki === onceki && !mesgul)", self.ortak)

    def test_cevap_en_cok_yuz_yirmi_saniye_beklenir(self):
        self.assertIn("120000", self.ortak)
        self.assertIn("30000", self.ortak)
        self.assertIn("RESPONSE_NOT_STARTED", self.ortak)
        self.assertIn("RESPONSE_INCOMPLETE", self.ortak)

    def test_ek_data_transfer_file_change_drop_paste_ile_yuklenir(self):
        self.assertIn("new DataTransfer()", self.ortak)
        self.assertIn("new File([ekBaytlari(ek)]", self.ortak)
        self.assertIn('new Event("change", {bubbles: true})', self.ortak)
        self.assertIn('new DragEvent("drop"', self.ortak)
        self.assertIn('new ClipboardEvent("paste"', self.ortak)

    def test_dort_site_dosya_girdisi_tanimlar(self):
        for ad in ("chatgpt.js", "gemini.js", "aistudio.js", "deepseek.js"):
            metin = (KOK / ad).read_text(encoding="utf-8")
            self.assertIn("ekGirdisi", metin)

    def test_ek_yuklemesi_en_cok_otuz_saniye_beklenir(self):
        self.assertIn("Date.now() + 30000", self.ortak)
        self.assertIn('dugme.getAttribute("aria-disabled") !== "true"', self.ortak)
        self.assertIn('progress, [role="progressbar"]', self.ortak)

    def test_ek_desteklenmiyorsa_ikili_icerik_metne_donusmez(self):
        self.assertIn("ATTACHMENT_UNSUPPORTED", self.ortak)
        self.assertNotIn("new TextDecoder().decode(ekBaytlari(ek))", self.ortak)

    def test_yeni_saglayicilar_manifest_ile_yuklenir(self):
        for site, origin in (("perplexity", "https://www.perplexity.ai/*"), ("grok", "https://grok.com/*"), ("manus", "https://manus.im/*")):
            with self.subTest(site=site):
                self.assertIn(origin, self.manifest["host_permissions"])
                self.assertTrue(any(origin in k["matches"] and f"{site}.js" in k["js"] and "ortak.js" in k["js"] for k in self.manifest["content_scripts"]))
                self.assertTrue((KOK / f"{site}.js").is_file())

    def test_grok_turkce_gonder_ve_durdur_dugmelerini_tanir(self):
        grok = (KOK / "grok.js").read_text(encoding="utf-8")
        self.assertIn('button[data-testid="chat-submit"][data-composer-action="send"]', grok)
        self.assertIn('[data-query-bar-editor]', grok)
        self.assertIn('[data-bot-transcript-row] [data-bot-message-text="true"]', grok)
        self.assertIn('button[aria-label*="Durdur" i]', grok)
        self.assertIn('gonderIslemi:', grok)
        self.assertIn('aralik.selectNodeContents(editor)', grok)
        self.assertIn('!yeniKutu.innerText.trim()', grok)

    def test_deepseek_asistan_cevabini_dogrudan_secer(self):
        deepseek = (KOK / "deepseek.js").read_text(encoding="utf-8")
        self.assertIn("cevap: '.ds-assistant-message-main-content'", deepseek)

    def test_manus_son_asistan_cevabi_ve_baslangic_zaman_asimi(self):
        manus = (KOK / "manus.js").read_text(encoding="utf-8")
        self.assertIn("cevap: '.latest-chat-reply .chat-message-body'", manus)
        self.assertIn('cevapBaslangicZamanAsimi: 60000', manus)
        self.assertNotIn(':not(:has(button path', manus)
        self.assertIn('ayar.cevapBaslangicZamanAsimi || 30000', self.ortak)

    @unittest.skipUnless(shutil.which("node"), "Node.js yok")
    def test_service_worker_sahte_origin_mesajlarini_reddeder(self):
        sonuc = subprocess.run(["node", str(Path(__file__).with_name("test_origin.js")), str(KOK / "background.js")], capture_output=True, text=True, timeout=10)
        self.assertEqual(sonuc.returncode, 0, sonuc.stdout + sonuc.stderr)

    def test_ek_sonrasi_metin_yazilip_ortak_gonderim_akisi_calisir(self):
        ortak_akis = self.ortak[self.ortak.index('adim("metin-yaziliyor")'):]
        self.assertLess(ortak_akis.index('adim("metin-yazildi")'), ortak_akis.index("await ekYuklemesiniBekle(ekler)"))
        self.assertIn("const dugme = gonderDugmesi()", self.ortak)

    def test_aistudio_run_dugmesini_ek_beklemesinde_ve_gonderimde_kullanir(self):
        self.assertIn(".run-button-label", self.ortak)
        self.assertIn("gonderBul:", self.aistudio)
        self.assertIn("await ekYuklemesiniBekle()", self.aistudio)

    def test_her_adim_debug_kaydi_birakir(self):
        self.assertIn("console.info('[yz-kopru]', deger, aktifKimlik)", self.ortak)
        for adim in ("ek-yukleme-basladi", "metin-yazildi", "gonderim-tetiklendi"):
            self.assertIn(adim, self.ortak)


if __name__ == "__main__":
    unittest.main()
