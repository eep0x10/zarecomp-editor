$ErrorActionPreference = 'Stop'
# Fixture-only mock: no actual process is changed by this test.
function Get-Process { param($Name,$ErrorAction) return $null }
$fixture = Join-Path ([IO.Path]::GetTempPath()) ('MegaManual-fixture-' + [guid]::NewGuid())
New-Item -ItemType Directory -Path "$fixture/extracted/exefs","$fixture/save/save_0" -Force | Out-Null
[IO.File]::WriteAllBytes("$fixture/lasrecomp.exe", [byte[]]@(0))
$header = [byte[]]::new(256)
[Text.Encoding]::ASCII.GetBytes('NSO0').CopyTo($header,0)
$bid = '8A1C86C437394B698397A85F45CC776190DBA0F7000000000000000000000000'
for ($i=0;$i -lt 32;$i++) { $header[0x40+$i]=[Convert]::ToByte($bid.Substring($i*2,2),16) }
[IO.File]::WriteAllBytes("$fixture/extracted/exefs/main",$header)
[IO.File]::WriteAllBytes("$fixture/save/save_0/main", [byte[]]@(42,43,44))
[IO.File]::WriteAllText("$fixture/larecomp.ini", "volume = 0.75`nmods_order = Translation|Other`nmods_off = Other`nmods_code_on = `nnext_key = unchanged`n")
& "$PSScriptRoot/Install-MegaManual.ps1" -GameRoot $fixture | Out-Null
$installed = [IO.File]::ReadAllText("$fixture/larecomp.ini")
if ($installed -notmatch 'mods_order = MegaManual\|Translation\|Other' -or
    $installed -notmatch 'mods_code_on = MegaManual\r?\nnext_key = unchanged' -or
    $installed -notmatch 'mods_off = Other') { throw 'Install did not preserve settings' }
if ((Get-FileHash "$fixture/mods/MegaManual/exefs/subsdk9").Hash -ne
    (Get-FileHash "$PSScriptRoot/mods/MegaManual/exefs/subsdk9").Hash) { throw 'Wrong module copied' }
& "$PSScriptRoot/Install-MegaManual.ps1" -GameRoot $fixture | Out-Null
if (([regex]::Matches([IO.File]::ReadAllText("$fixture/larecomp.ini"),'mods_code_on = MegaManual')).Count -ne 1) {
    throw 'Reinstall duplicated settings'
}
& "$PSScriptRoot/Install-MegaManual.ps1" -GameRoot $fixture -Mode Disable | Out-Null
$disabled=[IO.File]::ReadAllText("$fixture/larecomp.ini")
if ($disabled -notmatch 'mods_off = Other\|MegaManual' -or $disabled -notmatch 'mods_code_on = \r?\n') {
    throw 'Disable failed'
}
if ([Convert]::ToBase64String([IO.File]::ReadAllBytes("$fixture/save/save_0/main")) -ne 'Kiss') {
    throw 'Save was changed'
}
$header[0x40]=0
[IO.File]::WriteAllBytes("$fixture/extracted/exefs/main",$header)
$rejected=$false
try { & "$PSScriptRoot/Install-MegaManual.ps1" -GameRoot $fixture | Out-Null } catch { $rejected=$true }
if (!$rejected -or [IO.File]::ReadAllText("$fixture/larecomp.ini") -ne $disabled) { throw 'Wrong-build guard failed' }
Write-Output 'PASS: install, preservation of empty lists and adjacent key, reinstall, disable, save immutability, wrong-build rejection.'
Write-Output "Disposable fixture retained: $fixture"
