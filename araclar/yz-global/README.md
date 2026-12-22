# YZ araçları

Linux/macOS: `sh araclar/yz-global/kur.sh`; Windows: `powershell -File araclar/yz-global/kur.ps1`.
Kurulum dosyaları `~/.yz-araclar` altına kopyalar ve boşsa global `core.hooksPath` ayarını yapar.

Repo kökündeki isteğe bağlı `.yz-araclar.json` alanları:

- `artifacts_dizini`: inceleme kayıtlarının kökü (varsayılan `artifacts`).
- `durum_dosyasi`: proje durum dosyası (varsayılan `DURUM.md`).
- `inceleme_yollari`: web inceleme kapısına giren yollar.
- `ek_pre_commit`: repoya özel ek kontrol betiği.
- `kod_kilidi`: Claude ana oturumuna kapalı `yollar` ve `uzantilar` listesi; `false` kilidi kapatır. Alan yoksa repo kökü ve yaygın kod uzantıları kilitlenir.

Global Claude Code kancası `~/.claude/settings.json` içinde elle kurulabilir:

```json
{
  "hooks": {
    "PreToolUse": [{
      "matcher": "Read|Edit|Write|NotebookEdit|Grep|Glob|Bash|PowerShell",
      "hooks": [{"type": "command", "command": "python ~/.yz-araclar/hooks/claude_kod_kilidi.py"}]
    }]
  }
}
```

`kur.sh` ve `kur.ps1` bu ayar dosyasını değiştirmez.

Kaldırma: `sh ~/.yz-araclar/kaldir.sh`. Yalnız ilgili global Git ayarı kaldırılır; dosyaları kullanıcı siler.

## Proje AGENTS.md şablonu (yazıcı döngüsünü önler)
Projeye `AGENTS.md` eklerken şu bölümü de koy (2026-12-21: Codex "Kodu Codex yazar" satırını okuyup kendini çağırdı):

```
## Yazıcı ajan (Codex / agy) için — KESİN
- "Kodu Codex yazar" satırı yönetici (Claude) içindir. Bu dosyayı okuyan Codex veya agy isen yazıcı SENSİN: kodu doğrudan kendin yaz.
- codex_calistir.sh, agy_calistir.sh veya başka bir YZ ajanını çağırma, işi devretme.
- Başka codex/blender/kullanıcı süreçlerini sonlandırma.
```
Aynı kural `yazici_kisa.txt` ile her Codex/agy istemine otomatik eklenir.
