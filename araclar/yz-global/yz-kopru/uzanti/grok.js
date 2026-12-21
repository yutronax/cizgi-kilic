YZKopru("grok", {
  yeni: "https://grok.com/",
  kutu: '[data-testid="chat-input"] [data-query-bar-editor][contenteditable="true"], [data-query-bar-editor][contenteditable="true"][role="textbox"]',
  cevap: '[data-bot-transcript-row] [data-bot-message-text="true"]',
  mesgul: 'button[aria-label*="Stop" i], button[aria-label*="Durdur" i]',
  gonder: 'button[data-testid="chat-submit"][data-composer-action="send"]',
  gonderIslemi: async (editor, metin, bekle) => {
    editor.focus();
    const aralik = document.createRange();
    aralik.selectNodeContents(editor);
    const secim = window.getSelection();
    secim.removeAllRanges();
    secim.addRange(aralik);
    document.execCommand('insertText', false, metin);
    const normalize = text => text.replace(/\r\n/g, '\n').trim();
    for (let i = 0; i < 30; i++) {
      const kutu = document.querySelector('[data-query-bar-editor][contenteditable="true"][role="textbox"]');
      const dugme = document.querySelector('button[data-testid="chat-submit"][data-composer-action="send"]');
      if (kutu && normalize(kutu.innerText) === normalize(metin) && dugme && !dugme.disabled && dugme.getAttribute('aria-disabled') !== 'true') {
        dugme.click();
        for (let j = 0; j < 30; j++) {
          await bekle(200);
          const yeniKutu = document.querySelector('[data-query-bar-editor][contenteditable="true"][role="textbox"]');
          if (yeniKutu && !yeniKutu.innerText.trim()) return;
        }
        throw Object.assign(new Error('Grok gönderimi doğrulanamadı'), {kod: 'NO_OPERATION'});
      }
      await bekle(200);
    }
    throw Object.assign(new Error('Grok editörü veya gönderim hazır değil'), {kod: 'NO_OPERATION'});
  },
  ekDestegi: false
});
