<#
  Claude Code 와 이 저장소의 설정을 새 기계에 깐다.

    powershell -ExecutionPolicy Bypass -File .\install.ps1
    powershell -ExecutionPolicy Bypass -File .\install.ps1 -Force

  이미 있는 것은 건드리지 않고 넘어간다. -Force 를 줘야 덮어쓴다.
  덮어쓸 때는 날짜를 붙여 백업한다.
#>
param([switch]$Force)

$ErrorActionPreference = "Stop"
$here  = Split-Path -Parent $MyInvocation.MyCommand.Path
$dest  = if ($env:CLAUDE_HOME) { $env:CLAUDE_HOME } else { Join-Path $env:USERPROFILE ".claude" }
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"

function Say($msg, $color = "Gray") { Write-Host $msg -ForegroundColor $color }

# --- 1. Claude Code -------------------------------------------------------
Say "`n[1/4] Claude Code" "Cyan"
if (Get-Command claude -ErrorAction SilentlyContinue) {
    Say "  이미 있음 ($(claude --version 2>&1 | Select-Object -First 1)) - 넘어감"
} elseif (Get-Command npm -ErrorAction SilentlyContinue) {
    Say "  npm 으로 설치 중..."
    npm install -g @anthropic-ai/claude-code
    if ($LASTEXITCODE -ne 0) { throw "npm 설치 실패" }
    Say "  설치 완료" "Green"
} else {
    Say "  npm 이 없다. https://nodejs.org 에서 Node.js 를 먼저 깔고 다시 실행한다." "Yellow"
    Say "  (또는 https://claude.com/claude-code 의 설치 안내를 따른다)" "Yellow"
    exit 1
}

# --- 2. 설정 파일 ---------------------------------------------------------
Say "`n[2/4] 설정 파일" "Cyan"
foreach ($f in @("CLAUDE.md", "settings.json")) {
    if (-not (Test-Path (Join-Path $here "claude\$f"))) {
        Say "  저장소가 깨졌다: claude\$f 이 없다" "Red"; exit 1
    }
}
if (-not (Test-Path $dest)) { New-Item -ItemType Directory -Force $dest | Out-Null }

foreach ($f in @("CLAUDE.md", "settings.json")) {
    $target = Join-Path $dest $f
    if ((Test-Path $target) -and -not $Force) {
        Say "  이미 있음: $f - 넘어감 (-Force 로 덮어쓴다)"
        continue
    }
    if (Test-Path $target) {
        Copy-Item $target "$target.bak-$stamp"
        Say "  백업: $f.bak-$stamp"
    }
    Copy-Item (Join-Path $here "claude\$f") $target -Force
    Say "  설치: $f" "Green"
}

# --- 3. 직접 만든 스킬 ----------------------------------------------------
Say "`n[3/4] 스킬" "Cyan"
$skillSrc = Join-Path $here "claude\skills"
$skillDst = Join-Path $dest "skills"
if (-not (Test-Path $skillSrc)) {
    Say "  claude\skills 가 없다 - 저장소가 깨졌다" "Red"; exit 1
}
if ($true) {
    if (-not (Test-Path $skillDst)) { New-Item -ItemType Directory -Force $skillDst | Out-Null }
    foreach ($s in Get-ChildItem $skillSrc -Directory) {
        $target = Join-Path $skillDst $s.Name
        if ((Test-Path $target) -and -not $Force) {
            Say "  이미 있음: $($s.Name) - 넘어감"
            continue
        }
        if (Test-Path $target) { Rename-Item $target "$($s.Name).bak-$stamp" }
        Copy-Item $s.FullName $skillDst -Recurse -Force
        Say "  설치: $($s.Name)" "Green"
    }
}

# --- 4. 플러그인 ----------------------------------------------------------
# settings.json 의 extraKnownMarketplaces 만으로 설치까지 되는지는 확실치 않다.
# CLI 로 명시해서 부른다. 이미 깔려 있으면 claude 쪽에서 알아서 넘어간다.
Say "`n[4/4] 플러그인" "Cyan"
$markets = @{
    "caveman"                = "JuliusBrussee/caveman"
    "everything-claude-code" = "https://github.com/affaan-m/everything-claude-code.git"
    "karpathy-skills"        = "forrestchang/andrej-karpathy-skills"
}
foreach ($name in $markets.Keys) {
    Say "  marketplace add $name"
    claude plugin marketplace add $markets[$name] 2>&1 | ForEach-Object { Say "    $_" }
}
foreach ($p in @("caveman@caveman",
                 "everything-claude-code@everything-claude-code",
                 "andrej-karpathy-skills@karpathy-skills")) {
    Say "  install $p"
    claude plugin install $p 2>&1 | ForEach-Object { Say "    $_" }
}

# statusLine 은 플러그인 캐시 경로를 담아서 기계마다 다르다. 깔린 뒤에 찾아 넣는다.
$sl = Get-ChildItem (Join-Path $dest "plugins\cache\caveman") -Recurse `
        -Filter "caveman-statusline.ps1" -ErrorAction SilentlyContinue |
      Select-Object -First 1
$settings = Join-Path $dest "settings.json"
if ($sl -and (Test-Path $settings)) {
    $j = Get-Content $settings -Raw | ConvertFrom-Json
    if (-not $j.statusLine) {
        $j | Add-Member statusLine ([pscustomobject]@{
            type    = "command"
            command = "powershell -ExecutionPolicy Bypass -File `"$($sl.FullName)`""
        }) -Force
        $j | ConvertTo-Json -Depth 20 | Set-Content $settings -Encoding utf8
        Say "  statusLine 연결: $($sl.FullName)" "Green"
    }
}

Say "`n끝. 'claude' 를 실행해 로그인하면 된다." "Cyan"
Say "skipDangerousModePermissionPrompt 는 일부러 안 옮겼다 - 새 기계에서 한 번 직접 수락한다." "Yellow"
