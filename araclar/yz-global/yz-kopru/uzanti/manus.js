// REFERANS: Kullanıcının doğruladığı Manus composer ve cevap DOM'u.
YZKopru("manus", {
  yeni: "https://manus.im/app",
  kutu: '[data-testid="chat-input-composer"] .tiptap.ProseMirror[contenteditable="true"]',
  cevap: '.latest-chat-reply .chat-message-body',
  cevapBaslangicZamanAsimi: 60000,
  gonder: '[data-testid="chat-input-composer"] button:has(path[fill="var(--accent-send-icon)"])',
  mesgul: '[data-testid="chat-input-composer"] button[aria-label*="Stop" i], [data-testid="chat-input-composer"] button[aria-label*="Durdur" i], [data-testid="chat-input-composer"] button[title*="Stop" i], [data-testid="chat-input-composer"] button[title*="Durdur" i]',
  sabitBekleme: 6000,
  ekDestegi: false
});
