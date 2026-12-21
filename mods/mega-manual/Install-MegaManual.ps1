param(
    [Parameter(Mandatory=$true)][string]$GameRoot,
    [ValidateSet('Install','Disable')][string]$Mode = 'Install'
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -LiteralPath $GameRoot).Path
if (Get-Process -Name lasrecomp -ErrorAction SilentlyContinue) {
    throw 'Salve e feche o ZA Recomp antes de instalar ou desativar.'
}
$iniPath = Join-Path $root 'larecomp.ini'
$mainPath = Join-Path $root 'extracted/exefs/main'
if (!(Test-Path -LiteralPath (Join-Path $root 'lasrecomp.exe')) -or !(Test-Path -LiteralPath $iniPath)) {
    throw 'Escolha a pasta PORT que contem lasrecomp.exe e larecomp.ini.'
}
$mainHeader = [IO.File]::ReadAllBytes($mainPath)
$actualBid = ([BitConverter]::ToString($mainHeader[0x40..0x5f])).Replace('-','')
$expectedBid = '8A1C86C437394B698397A85F45CC776190DBA0F7000000000000000000000000'
if ([Text.Encoding]::ASCII.GetString($mainHeader,0,4) -ne 'NSO0' -or $actualBid -ne $expectedBid) {
    throw 'Build incompativel: este mod exige Pokemon Legends Z-A 2.0.0 (8A1C86C437394B69).'
}
$ini = [IO.File]::ReadAllText($iniPath)
function Read-List([string]$key) {
    $m = [regex]::Match($script:ini, '(?m)^' + [regex]::Escape($key) + '[ \t]*=[ \t]*([^\r\n]*)')
    if (!$m.Success -or !$m.Groups[1].Value.Trim()) { return @() }
    return @($m.Groups[1].Value.Trim().Split('|') | Where-Object { $_ })
}
function Write-List([string]$key, [string[]]$values) {
    $line = $key + ' = ' + ($values -join '|')
    $pattern = '(?m)^' + [regex]::Escape($key) + '[ \t]*=[^\r\n]*'
    if ([regex]::IsMatch($script:ini,$pattern)) {
        $script:ini = [regex]::Replace($script:ini,$pattern,[Text.RegularExpressions.MatchEvaluator]{param($m) $line})
    } else { $script:ini += "`n$line`n" }
}
$backup = Join-Path $root ('mod-backups/MegaManual-' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
New-Item -ItemType Directory -Path $backup | Out-Null
Copy-Item -LiteralPath $iniPath -Destination (Join-Path $backup 'larecomp.ini')
$saveRoot = Join-Path $root 'save/save_0'
if (Test-Path -LiteralPath $saveRoot) {
    New-Item -ItemType Directory -Path (Join-Path $backup 'save_0') | Out-Null
    foreach ($name in @('main','backup')) {
        $saveFile = Join-Path $saveRoot $name
        if (Test-Path -LiteralPath $saveFile) {
            Copy-Item -LiteralPath $saveFile -Destination (Join-Path $backup "save_0/$name")
        }
    }
}
$order = @(Read-List 'mods_order' | Where-Object { $_ -ne 'MegaManual' })
$off = @(Read-List 'mods_off' | Where-Object { $_ -ne 'MegaManual' })
$code = @(Read-List 'mods_code_on' | Where-Object { $_ -ne 'MegaManual' })
if ($Mode -eq 'Install') {
    $source = Join-Path $PSScriptRoot 'mods/MegaManual'
    $dest = Join-Path $root 'mods/MegaManual'
    if (Test-Path -LiteralPath $dest) {
        Copy-Item -LiteralPath $dest -Destination (Join-Path $backup 'MegaManual') -Recurse
    }
    New-Item -ItemType Directory -Path (Join-Path $dest 'exefs') -Force | Out-Null
    Copy-Item -LiteralPath (Join-Path $source 'exefs/subsdk9') -Destination (Join-Path $dest 'exefs/subsdk9') -Force
    $order = @('MegaManual') + $order
    $code = @('MegaManual') + $code
} else {
    $order += 'MegaManual'
    $off += 'MegaManual'
}
Write-List 'mods_order' $order
Write-List 'mods_off' $off
Write-List 'mods_code_on' $code
[IO.File]::WriteAllText($iniPath, $ini, [Text.UTF8Encoding]::new($false))
Write-Output "MegaManual: $Mode. Backup: $backup"
Write-Output 'O executavel, o DLL do jogo e os saves originais nao foram substituidos.'
