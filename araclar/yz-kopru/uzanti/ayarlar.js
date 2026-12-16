const alan = document.querySelector("#anahtar");
const durum = document.querySelector("#durum");
chrome.storage.local.get("anahtar").then(veri => { alan.value = veri.anahtar || ""; });
document.querySelector("#kaydet").addEventListener("click", async () => {
  await chrome.storage.local.set({anahtar: alan.value.trim()});
  const sonuc = await chrome.runtime.sendMessage({tur: "durum"});
  durum.textContent = sonuc?.tamam ? "Bağlantı hazır" : `Bağlantı yok: ${sonuc?.hata || sonuc?.kod || "bilinmiyor"}`;
});
