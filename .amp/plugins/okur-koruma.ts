// Amp bu projede YALNIZ OKUYUCU (kullanıcı kararı 2026-12-15): dosya yazamaz, yalnız okuma komutları çalışır.
import type { PluginAPI } from '@ampcode/plugin'

export const description = 'Cizgi Kilic: Amp salt-okuma korumasi (yazma araclari ve yazan komutlar reddedilir).'

const IZINLI_ARACLAR = new Set(['Read', 'read_file', 'shell_command_status', 'web_search', 'read_web_page'])
const OKUMA_KOMUTU =
  /^\(?\s*(git (status|log|show|diff)|rg|grep|findstr|cat|type|ls|dir|head|tail|wc|Get-Content|Select-String|Get-ChildItem|Measure-Object|Test-Path)\b[^;&|`<>\n]*$/i
const YASAK_PARCA = /\b(rm|del|rmdir|Remove-Item|Set-Content|Out-File|Add-Content|Move-Item|Copy-Item|Invoke-\w+|iex|curl|wget|python|node|godot|npm|Start-Process)\b|--output|-o\s/i

export default function (amp: PluginAPI) {
  amp.on('tool.call', async (event) => {
    if (event.tool === 'shell_command') {
      const kabuk = amp.helpers.shellCommandFromToolCall(event)
      const komut = kabuk ? kabuk.command.trim() : ''
      if (komut && OKUMA_KOMUTU.test(komut) && !YASAK_PARCA.test(komut)) return { action: 'allow' }
      return { action: 'reject-and-continue', message: 'Salt-okuma: bu komut izinli değil. Yalnız tek bir okuma komutu kullan (git status/log/show/diff, rg, grep, cat, ls, Get-Content, Select-String).' }
    }
    if (IZINLI_ARACLAR.has(event.tool)) return { action: 'allow' }
    return { action: 'reject-and-continue', message: `Salt-okuma: ${event.tool} bu projede kapalı.` }
  })
}
