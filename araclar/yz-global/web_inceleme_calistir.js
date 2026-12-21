// Web incelemesi: kullanıcının kendi Edge'ine, Playwright MCP (extension modu) üzerinden bağlanır.
// Asıl tarayıcı kodu ortak modülde: ~/.claude/skills/ai-araclari/web_sor_calistir.js (web_sor.py de onu kullanır).
// Kullanım: node web_inceleme_calistir.js <site> <istem_yolu> [sureSn] [sohbetUrl]
// istem_yolu: .playwright-mcp/inceleme_istem.md; yanındaki istek_govde.js (hazirla üretir) çalıştırılır.
const fs = require('fs');
const os = require('os');
const path = require('path');

const { calistir, VARSAYILAN_ZAMAN_ASIMI_MS } = require(path.join(os.homedir(), '.claude', 'skills', 'ai-araclari', 'web_sor_calistir.js'));

async function main() {
  const [site, istemYolu, , sohbetUrl] = process.argv.slice(2);
  if (!site || !istemYolu) throw new Error('site ve istem dosyası gerekli');
  const kok = path.resolve(__dirname, '..');
  const govdeYolu = path.join(path.dirname(path.resolve(kok, istemYolu)), 'istek_govde.js');
  if (!fs.existsSync(govdeYolu)) throw new Error(`istek_govde.js yok (önce hazirla çalışmalı): ${govdeYolu}`);
  const sonuc = await calistir({
    kok,
    govdeMetni: fs.readFileSync(govdeYolu, 'utf8'),
    sohbetUrl: sohbetUrl || '',
    zamanAsimiMs: VARSAYILAN_ZAMAN_ASIMI_MS,
  });
  process.stdout.write(JSON.stringify(sonuc));
}

main().catch((e) => {
  process.stderr.write(`HATA: ${e && e.message ? e.message : e}\n`);
  process.exitCode = 1;
});
