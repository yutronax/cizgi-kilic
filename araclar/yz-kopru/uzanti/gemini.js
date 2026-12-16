YZKopru("gemini", {
  yeni: "https://gemini.google.com/app",
  sohbet: /\/app\/[0-9a-f]+/,
  kutu: 'div[role="textbox"][contenteditable="true"]',
  ekGirdisi: 'input[type="file"]',
  cevap: "message-content",
  mesgul: 'button[aria-label*="Stop"], button[aria-label*="Durdur"], button[data-test-id="stop-button"]',
  sabitBekleme: 3000
});
