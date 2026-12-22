$ErrorActionPreference = "Stop"
$Kaynak = Split-Path -Parent $MyInvocation.MyCommand.Path
$Hedef = if ($env:YZ_ARACLAR) { $env:YZ_ARACLAR } else { Join-Path $HOME ".yz-araclar" }
$Mevcut = git config --global --get core.hooksPath 2>$null
if ($Mevcut -and $Mevcut -ne "$Hedef/hooks" -and $Mevcut -ne "~/.yz-araclar/hooks") {
    Write-Warning "core.hooksPath zaten ayarlı: $Mevcut; değiştirilmedi."
    exit 2
}
New-Item -ItemType Directory -Force $Hedef | Out-Null
Copy-Item (Join-Path $Kaynak "*") $Hedef -Recurse -Force
git config --global core.hooksPath "$Hedef/hooks"
Write-Output "Kuruldu: $Hedef"
