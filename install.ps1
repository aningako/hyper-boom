# hyper-boom installer - made by aning
#   irm https://github.com/aningako/hyper-boom/releases/latest/download/install.ps1 | iex

$ErrorActionPreference = 'Stop'
$repo = 'https://github.com/aningako/hyper-boom/releases/latest/download'

function say($msg, $color = 'Green') { Write-Host "[hyper-boom] $msg" -ForegroundColor $color }

# need hyper first
$exe = "$env:LOCALAPPDATA\Programs\Hyper\Hyper.exe"
if (-not (Test-Path $exe)) {
  if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    say 'no winget here, grab Hyper from https://hyper.is then run this again' 'Yellow'
    return
  }
  say 'installing Hyper...'
  winget install --id Vercel.Hyper -e --accept-package-agreements --accept-source-agreements
}

# plugin files (use the local copy if you ran it from the zip)
$dir = "$env:APPDATA\Hyper\.hyper_plugins\local\hyper-boom"
New-Item -ItemType Directory -Force -Path $dir | Out-Null
foreach ($f in 'index.js', 'package.json') {
  if ($PSScriptRoot -and (Test-Path "$PSScriptRoot\$f")) {
    Copy-Item "$PSScriptRoot\$f" "$dir\$f" -Force
  } else {
    Invoke-WebRequest -UseBasicParsing "$repo/$f" -OutFile "$dir\$f"
  }
}
say "plugin -> $dir"

# turn it on in .hyper.js
$cfg = "$env:APPDATA\Hyper\.hyper.js"
if (-not (Test-Path $cfg)) {
  @"
module.exports = {
  config: {
    fontSize: 14,
    fontFamily: '"Cascadia Mono", Consolas, monospace',
    cursorColor: '#00FF5F',
    cursorShape: 'BLOCK',
    cursorBlink: true,
    backgroundColor: '#000000',
    foregroundColor: '#D3D7CF',
    padding: '10px 14px',
  },
  plugins: [],
  localPlugins: ['hyper-boom'],
  keymaps: {},
};
"@ | Set-Content -Encoding UTF8 $cfg
  say 'made a new .hyper.js with hyper-boom on'
} else {
  $txt = [IO.File]::ReadAllText($cfg)
  if ($txt -match "['""]hyper-boom['""]") {
    say 'already on in .hyper.js'
  } elseif ($txt -match 'localPlugins\s*:\s*\[') {
    Copy-Item $cfg "$cfg.bak" -Force
    $txt = [regex]::Replace($txt, 'localPlugins\s*:\s*\[\s*', { param($m) $m.Value + "'hyper-boom', " }, 1)
    $txt = $txt -replace "'hyper-boom', \]", "'hyper-boom']"
    [IO.File]::WriteAllText($cfg, $txt)
    say 'added to .hyper.js (old one saved as .hyper.js.bak)'
  } else {
    say "couldn't find localPlugins in .hyper.js, add this yourself:  localPlugins: ['hyper-boom']," 'Yellow'
  }
  if ($txt -match "['""]hyperpower['""]") {
    say 'heads up: hyperpower is on too, remove it or you get double sparks' 'Yellow'
  }
}

say 'done. close Hyper completely, open it again and start typing'
say 'type  wow    -> rainbow / green'
say 'type  shake  -> screen shake on / off'
say 'type  boom   -> sparks off / on'
