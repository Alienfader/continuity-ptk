# Continuity PTK bootstrap (Windows) — the only file you ever copy by hand.
# Usage: irm <release-url>/bootstrap.ps1 | iex     (or run the file directly)
# Env: PTK_REPO, PTK_VERSION, PTK_TARBALL, PTK_NODE_VERSION
$ErrorActionPreference = 'Stop'

$Repo = if ($env:PTK_REPO) { $env:PTK_REPO } else { 'alienfader/continuity-ptk' }
$Version = if ($env:PTK_VERSION) { $env:PTK_VERSION } else { 'latest' }
$NodeVersion = if ($env:PTK_NODE_VERSION) { $env:PTK_NODE_VERSION } else { 'v24.16.0' }
$NodeMin = 18

function Test-Node {
  $node = Get-Command node -ErrorAction SilentlyContinue
  if (-not $node) { return $false }
  $major = [int](node -p 'process.versions.node.split(".")[0]')
  return $major -ge $NodeMin
}

if (-not (Test-Node)) {
  Write-Host "ptk-bootstrap: Node >= $NodeMin not found - installing portable Node $NodeVersion (user-level)"
  $nodeDir = Join-Path $env:LOCALAPPDATA "continuity-ptk\node-$NodeVersion"
  if (-not (Test-Path (Join-Path $nodeDir 'node.exe'))) {
    $zip = Join-Path $env:TEMP "node-$NodeVersion-win-x64.zip"
    Invoke-WebRequest "https://nodejs.org/dist/$NodeVersion/node-$NodeVersion-win-x64.zip" -OutFile $zip
    $extractRoot = Join-Path $env:LOCALAPPDATA 'continuity-ptk'
    Expand-Archive $zip -DestinationPath $extractRoot -Force
    if (-not (Test-Path $nodeDir)) {
      Rename-Item (Join-Path $extractRoot "node-$NodeVersion-win-x64") $nodeDir
    }
    Remove-Item $zip -Force
  }
  $env:PATH = "$nodeDir;$env:PATH"
  if (-not (Test-Node)) { throw 'ptk-bootstrap: Node install failed' }
}

$Work = Join-Path $env:TEMP ("continuity-ptk-" + [System.Guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $Work | Out-Null
try {
  if ($env:PTK_TARBALL) {
    $Src = $env:PTK_TARBALL
  } elseif ($Version -eq 'latest') {
    $Src = "https://github.com/$Repo/releases/latest/download/continuity-ptk.tar.gz"
  } else {
    $Src = "https://github.com/$Repo/releases/download/$Version/continuity-ptk.tar.gz"
  }
  Write-Host "ptk-bootstrap: fetching kit from $Src"
  $tarball = Join-Path $Work 'continuity-ptk.tar.gz'
  if ($Src -match '^http') { Invoke-WebRequest $Src -OutFile $tarball } else { Copy-Item $Src $tarball }
  tar -xzf $tarball -C $Work   # bsdtar ships with Windows 10+
  Set-Location (Join-Path $Work 'continuity-ptk')
  node run-tests.js --heal @args
  exit $LASTEXITCODE
} finally {
  Set-Location $env:TEMP
  Remove-Item $Work -Recurse -Force -ErrorAction SilentlyContinue
}
