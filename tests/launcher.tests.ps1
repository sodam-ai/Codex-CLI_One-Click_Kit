# 원클릭 런처 자동 시험 (Windows PowerShell 5.1)
#
# 실행:  powershell -NoProfile -ExecutionPolicy Bypass -File tests\launcher.tests.ps1
#
# 안전: 실제 npm / codex / node 는 호출하지 않습니다. 매 시험마다 임시 폴더에
#       가짜 프로그램과 가짜 사용자 폴더를 만들고, PATH / APPDATA / USERPROFILE /
#       LOCALAPPDATA 를 그쪽으로 돌린 뒤 런처 "사본"을 실행합니다.
#       사본에서는 pause / timeout 만 건너뛰도록 바꿉니다(입력 순서 고정용).

param([string]$BatPath = (Join-Path $PSScriptRoot '..\Codex-CLI_One-Click_Kit.bat'))

$ErrorActionPreference = 'Stop'
$cp949 = [Text.Encoding]::GetEncoding(949)
$root = Join-Path ([IO.Path]::GetTempPath()) ('codexkit-test-' + [Guid]::NewGuid().ToString('N').Substring(0, 8))
$script:fails = 0
$script:total = 0
$script:n = 0

function Write949([string]$path, [string]$text) {
    [IO.File]::WriteAllText($path, $text.Replace("`r`n", "`n").Replace("`n", "`r`n"), $cp949)
}
function Read949([string]$path) {
    if (-not (Test-Path -LiteralPath $path)) { return '' }
    $fs = [IO.File]::Open($path, 'Open', 'Read', 'ReadWrite')
    try {
        $buf = New-Object byte[] ([Math]::Min(200000, $fs.Length))
        [void]$fs.Read($buf, 0, $buf.Length)
    } finally { $fs.Close() }
    return $cp949.GetString($buf)
}
function MkDir2([string]$p) { [void][IO.Directory]::CreateDirectory($p); return $p }

function New-Box {
    param([string]$KitName = 'kit', [switch]$NoCodex, [switch]$FirstRun)
    $script:n++
    $b = MkDir2 (Join-Path $root ('c{0:D2}' -f $script:n))
    $box = @{
        root = $b
        kit  = MkDir2 (Join-Path $b $KitName)
        home = MkDir2 (Join-Path $b 'home')
        app  = MkDir2 (Join-Path $b 'appdata')
        loc  = MkDir2 (Join-Path $b 'local')
        fake = MkDir2 (Join-Path $b 'fake')
        work = MkDir2 (Join-Path $b 'work')
    }
    foreach ($d in 'Desktop', 'Documents', 'Downloads') { [void](MkDir2 (Join-Path $box.home $d)) }
    [void](MkDir2 (Join-Path $box.app 'npm'))
    $box.data = MkDir2 (Join-Path $box.loc 'codex-cli-one-click-kit')
    if (-not $FirstRun) { Write949 (Join-Path $box.data 'welcomed.txt') "shown`n" }

    Write949 (Join-Path $box.fake 'node.cmd') "@echo v22.0.0`n"
    Write949 (Join-Path $box.fake 'npm.cmd') @'
@echo off
>>"%T_LOG%" echo npm %*
if "%~1"=="--version" (echo 10.0.0& exit /b 0)
exit /b %T_NPM_RC%
'@
    if (-not $NoCodex) {
        # 진짜 npm 설치본(codex.cmd)처럼 node 를 "이름만으로" 부른다.
        Write949 (Join-Path $box.fake 'codex.cmd') @'
@echo off
setlocal
call node shim.js >nul
if "%~1"=="--version" (echo codex-cli 9.9.9& exit /b 0)
>>"%T_LOG%" echo codex %*
if exist sibling-marker.txt >>"%T_LOG%" echo in-sibling
if "%~1"=="logout" exit /b %T_LOGOUT_RC%
if "%~1"=="login" goto login
>"%T_CWD%" cd
>"%T_HOMESEEN%" set CODEX_HOME 2>nul
exit /b 0
:login
echo Logged in using an API key - sk-proj-SECRETPART
exit /b %T_LOGIN_RC%
'@
    }

    $t = $cp949.GetString([IO.File]::ReadAllBytes($BatPath))
    $t = $t -replace '(?m)^([ \t]*)pause(?=\r?$)', '$1rem pause'
    $t = $t -replace '(?m)^([ \t]*)timeout /t \d+ >nul(?=\r?$)', '$1rem timeout'
    $t = $t -replace 'chcp 949 >nul 2>&1', 'chcp 949 >nul 2>&1 <nul'
    $t = $t -replace '(?m)^([ \t]*)cls(?=\r?$)', '$1echo [CLS]'
    [IO.File]::WriteAllBytes((Join-Path $box.kit 'k.bat'), $cp949.GetBytes($t))
    return $box
}

function Invoke-Kit {
    param($Box, [string[]]$Keys, [string]$Work, [string]$CodexHome, [int]$NpmRc = 0, [int]$LoginRc = 0, [int]$LogoutRc = 0, [string]$OneDrive)
    if (-not $Work) { $Work = $Box.work }
    $r = $Box.root
    Write949 (Join-Path $r 'in.txt') (($Keys -join "`n") + "`n")
    Write949 (Join-Path $r 'run.cmd') @"
@echo off
set "NoDefaultCurrentDirectoryInExePath="
set "CODEX_HOME=$CodexHome"
set "OneDrive=$OneDrive"
set "PATH=$($Box.fake);%SystemRoot%\System32;%SystemRoot%"
set "APPDATA=$($Box.app.Replace('%','%%'))"
set "LOCALAPPDATA=$($Box.loc.Replace('%','%%'))"
set "USERPROFILE=$($Box.home.Replace('%','%%'))"
set "T_LOG=$r\calls.log"
set "T_CWD=$r\cwd.txt"
set "T_HOMESEEN=$r\homeseen.txt"
set "T_NPM_RC=$NpmRc"
set "T_LOGIN_RC=$LoginRc"
set "T_LOGOUT_RC=$LogoutRc"
cd /d "%T_WORK%"
call "%T_KIT%\k.bat"
"@
    $env:T_WORK = $Work
    $env:T_KIT = $Box.kit
    $p = Start-Process -FilePath "$env:SystemRoot\System32\cmd.exe" -ArgumentList '/d', '/c', "$r\run.cmd" `
        -RedirectStandardInput "$r\in.txt" -RedirectStandardOutput "$r\out.txt" -RedirectStandardError "$r\err.txt" `
        -PassThru -WindowStyle Hidden
    $done = $p.WaitForExit(15000)
    if (-not $done) {
        # 이 시험이 띄운 프로세스만 끝낸다.
        & "$env:SystemRoot\System32\taskkill.exe" /PID $p.Id /T /F | Out-Null
        Start-Sleep -Milliseconds 300
    }
    return @{
        done  = $done
        out   = Read949 "$r\out.txt"
        err   = Read949 "$r\err.txt"
        calls = Read949 "$r\calls.log"
        cwd   = (Read949 "$r\cwd.txt").Trim()
        home  = (Read949 "$r\homeseen.txt").Trim()
        saved = (Read949 (Join-Path $Box.data 'lastdir.txt')).Trim()
        planted = Test-Path (Join-Path $r 'planted.txt')
    }
}

function Check([string]$Name, [bool]$Cond, [string]$Detail = '') {
    $script:total++
    if ($Cond) { Write-Host "  PASS  $Name" }
    else { $script:fails++; Write-Host "  FAIL  $Name  $Detail" }
}

try {
    Write-Host "대상: $BatPath"

    # ---------------------------------------------------------------- 파일 형식
    $bytes = [IO.File]::ReadAllBytes($BatPath)
    $text = $cp949.GetString($bytes)
    $bare = 0
    for ($i = 0; $i -lt $bytes.Length; $i++) { if ($bytes[$i] -eq 10 -and ($i -eq 0 -or $bytes[$i - 1] -ne 13)) { $bare++ } }
    Check '형식: 줄바꿈이 모두 CRLF' ($bare -eq 0) "bareLF=$bare"
    Check '형식: BOM 없음' (-not ($bytes[0] -eq 239 -and $bytes[1] -eq 187))
    Check '형식: CP949 로 왕복 변환해도 같음' ([Convert]::ToBase64String($cp949.GetBytes($text)) -eq [Convert]::ToBase64String($bytes))
    Check '안전: 폴더를 통째로 지우는 명령이 없음' (-not ($text -match '(?im)^\s*(rmdir|rd)\s+/s'))

    # ---------------------------------------------------------------- 폴더 이름
    foreach ($name in 'plain', 'with space', '한글 폴더', 'New folder (2)', 'tool (x86)', 'A&whoami', 'a^b', '100% done', 'hi! there') {
        $b = New-Box
        $d = MkDir2 (Join-Path $b.work $name)
        $r = Invoke-Kit $b @('', 'Q') -Work $d
        Check "시작: 폴더 '$name' 에서 Codex 실행" ($r.done -and $r.cwd -eq $d) "cwd=[$($r.cwd)]"
        Check "시작: 폴더 '$name' 경로를 그대로 기억" ($r.saved -eq $d) "saved=[$($r.saved)]"
    }

    $b = New-Box
    $d = MkDir2 (Join-Path $b.work 'New folder (2)')
    Write949 (Join-Path $b.data 'lastdir.txt') "$d`n"
    $r = Invoke-Kit $b @('', 'Q')
    Check '시작: 기억해 둔 괄호 폴더에서 다시 실행' ($r.done -and $r.cwd -eq $d) "cwd=[$($r.cwd)]"

    $b = New-Box -KitName 'kit (1) & co!'
    $r = Invoke-Kit $b @('', '6', 'Q')
    Check '키트 폴더 특수문자: 시작' ($r.done -and $r.cwd -eq $b.work) "cwd=[$($r.cwd)]"
    Check '키트 폴더 특수문자: 진단 파일이 키트 폴더에 생김' (Test-Path -LiteralPath (Join-Path $b.kit '진단결과.txt'))

    # ---------------------------------------------------------------- 가짜 프로그램
    $b = New-Box
    foreach ($f in 'codex.cmd', 'node.cmd', 'npm.cmd', 'chcp.bat', 'where.bat') {
        Write949 (Join-Path $b.work $f) "@echo off`n>`"$($b.root)\planted.txt`" echo $f`n"
    }
    $r = Invoke-Kit $b @('', '6', 'Q')
    Check '보안: 작업 폴더의 가짜 프로그램이 실행되지 않음' ($r.done -and -not $r.planted -and $r.cwd -eq $b.work) "planted=$($r.planted)"

    $b = New-Box -NoCodex
    Write949 (Join-Path $b.work 'codex.cmd') "@echo off`n>`"$($b.root)\planted.txt`" echo codex`n"
    $r = Invoke-Kit $b @('', 'n', 'Q')
    Check '보안: 설치 전에도 가짜 codex 를 설치본으로 보지 않음' ($r.done -and -not $r.planted -and $r.out.Contains('설치를 진행할까요'))

    # ---------------------------------------------------------------- CODEX_HOME
    $b = New-Box
    $r = Invoke-Kit $b @('', 'Q')
    Check 'CODEX_HOME: 원래 없으면 키트도 만들지 않음' ($r.done -and $r.home -eq '') "seen=[$($r.home)]"
    $b = New-Box
    $custom = MkDir2 (Join-Path $b.root 'my-home')
    $r = Invoke-Kit $b @('', 'Q') -CodexHome $custom
    Check 'CODEX_HOME: 사용자가 정한 값 유지' ($r.done -and $r.home -eq "CODEX_HOME=$custom") "seen=[$($r.home)]"

    # ---------------------------------------------------------------- 제거
    foreach ($case in @(@('y', 'y'), @('y', 'n'))) {
        $b = New-Box
        $cfg = MkDir2 (Join-Path $b.home '.codex')
        Write949 (Join-Path $cfg 'keep.txt') "data`n"
        $r = Invoke-Kit $b @('7', $case[0], $case[1], 'Q')
        $tag = "제거($($case[0])/$($case[1]))"
        Check "${tag}: 설정 폴더와 파일이 남음" (Test-Path -LiteralPath (Join-Path $cfg 'keep.txt'))
        Check "${tag}: npm 제거 명령 실행" ($r.done -and $r.calls.Contains('npm uninstall -g @openai/codex'))
        if ($case[1] -eq 'y') {
            $lo = $r.calls.IndexOf('codex logout'); $un = $r.calls.IndexOf('npm uninstall')
            Check "${tag}: 지우기 전에 로그아웃" ($lo -ge 0 -and $lo -lt $un) "calls=$($r.calls)"
        } else {
            Check "${tag}: 로그아웃하지 않음" (-not $r.calls.Contains('codex logout'))
        }
    }
    $b = New-Box
    $custom = MkDir2 (Join-Path $b.root 'active-home')
    Write949 (Join-Path $custom 'keep.txt') "data`n"
    $r = Invoke-Kit $b @('7', 'y', 'y', 'Q') -CodexHome $custom
    Check '제거: 사용자 지정 CODEX_HOME 폴더도 남음' ($r.done -and $r.calls.Contains('npm uninstall') -and (Test-Path -LiteralPath (Join-Path $custom 'keep.txt')))

    $b = New-Box
    $r = Invoke-Kit $b @('7', 'n', 'Q')
    Check '제거(n): 아무것도 지우지 않음' ($r.done -and -not $r.calls.Contains('uninstall') -and -not $r.calls.Contains('logout'))

    $b = New-Box
    $r = Invoke-Kit $b @('7', 'y', 'n', 'Q') -NpmRc 1
    Check '제거 실패: 실패라고 알림' ($r.done -and $r.out.Contains('[X] 제거') -and -not $r.out.Contains('[OK] 프로그램 제거'))

    # ---------------------------------------------------------------- 진단
    $b = New-Box
    $d = MkDir2 (Join-Path $b.home 'projects')
    Write949 (Join-Path $b.data 'lastdir.txt') "$d`n"
    $r = Invoke-Kit $b @('6', 'Q')
    $diag = Read949 (Join-Path $b.kit '진단결과.txt')
    $missing = @('[Node.js]', '[npm]', '[Codex CLI]', '[npm 전역 경로]', '[로그인 상태]', '[실행 모드 설정]', '[마지막 폴더 기억]', '[인터넷 연결]') | Where-Object { -not $diag.Contains($_) }
    Check '진단: 8개 항목이 모두 기록됨' ($r.done -and -not $missing) "missing=$($missing -join ',')"
    Check '진단: Codex 버전이 기록됨' $diag.Contains('codex-cli 9.9.9')
    Check '진단: 내 폴더 경로(사용자 이름)를 가림' (-not $diag.Contains($b.home))
    Check '진단: API 키 조각이 기록되지 않음' (-not $diag.Contains('SECRETPART'))
    Check '진단: 로그인 됨을 codex 에게 물어 표시' $diag.Contains('로그인 되어 있음')
    $b = New-Box
    $r = Invoke-Kit $b @('6', 'Q') -LoginRc 1
    Check '진단: 로그인 안 됨 표시' (Read949 (Join-Path $b.kit '진단결과.txt')).Contains('아직 로그인 안 됨')

    # ---------------------------------------------------------------- 개인 폴더 주의
    foreach ($sub in 'Desktop', 'Documents', 'Downloads', '') {
        $b = New-Box
        $d = if ($sub) { Join-Path $b.home $sub } else { $b.home }
        $label = if ($sub) { $sub } else { '내 계정 폴더' }
        $r = Invoke-Kit $b @('', 'N', 'Q') -Work $d
        Check "주의: $label 에서 Enter 시작 후 N 이면 실행 안 함" ($r.done -and $r.cwd -eq '' -and $r.out.Contains('[주의]')) "cwd=[$($r.cwd)]"
    }
    $b = New-Box
    $od = MkDir2 (Join-Path $b.root 'OneDrive')
    $d = MkDir2 (Join-Path $od 'Desktop')
    $r = Invoke-Kit $b @('', 'N', 'Q') -Work $d -OneDrive $od
    Check '주의: OneDrive 바탕화면에서도 물어봄' ($r.done -and $r.cwd -eq '' -and $r.out.Contains('[주의]')) "cwd=[$($r.cwd)]"
    $b = New-Box
    $r = Invoke-Kit $b @('', 'N', 'Q') -Work "$env:SystemDrive\"
    Check '주의: 드라이브 맨 위에서도 물어봄' ($r.done -and $r.cwd -eq '' -and $r.out.Contains('[주의]')) "cwd=[$($r.cwd)]"
    $b = New-Box
    $d = Join-Path $b.home 'Desktop'
    $r = Invoke-Kit $b @('', '', 'Q') -Work $d
    Check '주의: Enter 로 계속하면 실행' ($r.done -and $r.cwd -eq $d)
    $b = New-Box
    Write949 (Join-Path $b.data 'mode.txt') "read`n"
    $d = Join-Path $b.home 'Desktop'
    $r = Invoke-Kit $b @('', 'Q') -Work $d
    Check '주의: 읽기 전용이면 묻지 않음' ($r.done -and $r.cwd -eq $d -and -not $r.out.Contains('[주의]') -and $r.calls.Contains('--sandbox read-only'))
    $b = New-Box
    $r = Invoke-Kit $b @('', 'Q')
    Check '주의: 일반 폴더는 묻지 않음' ($r.done -and -not $r.out.Contains('[주의]') -and $r.calls.Contains('--sandbox workspace-write'))

    # ---------------------------------------------------------------- 다른 폴더 메뉴
    $b = New-Box
    $d = MkDir2 (Join-Path $b.work 'B&whoami')
    $r = Invoke-Kit $b @('2', 'B', 'Q') -Work $d
    Check '다른 폴더 화면: 폴더 이름을 명령으로 실행하지 않음' ($r.done -and $r.out.Contains('B&whoami)'))
    $b = New-Box
    $d = MkDir2 (Join-Path $b.work 'New folder (2)')
    $r = Invoke-Kit $b @('2', '6', "`"$d`"", 'Q')
    Check '다른 폴더: 따옴표 붙은 경로 붙여넣기' ($r.done -and $r.cwd -eq $d) "cwd=[$($r.cwd)]"
    $b = New-Box
    $r = Invoke-Kit $b @('2', '5', '3', 'bad<name', 'Q')
    Check '다른 폴더: 새 폴더를 못 만들면 시작하지 않음' ($r.done -and $r.cwd -eq '') "cwd=[$($r.cwd)]"
    $b = New-Box
    $r = Invoke-Kit $b @('2', '5', '3', 'new one (1)', 'Q')
    Check '다른 폴더: 새 폴더 만들고 시작' ($r.done -and $r.cwd -eq (Join-Path $b.work 'new one (1)')) "cwd=[$($r.cwd)]"

    # ---------------------------------------------------------------- 검토에서 나온 항목
    $b = New-Box
    foreach ($f in 'node.cmd', 'npm.cmd') {
        Write949 (Join-Path $b.fake $f) "@echo off`n>&2 echo Cannot find module '%USERPROFILE%\appdata\x'`nexit /b 1`n"
    }
    $r = Invoke-Kit $b @('6', 'Q')
    $diag = Read949 (Join-Path $b.kit '진단결과.txt')
    Check '진단: 오류 메시지에 섞인 내 폴더 경로도 남지 않음' ($r.done -and $diag.Contains('[인터넷 연결]') -and -not $diag.Contains($b.home))

    foreach ($bad in 'sec*', 'secret-projec?', '..', '.') {
        $b = New-Box
        [void](MkDir2 (Join-Path $b.work 'secret-project'))
        $r = Invoke-Kit $b @('2', '5', '3', $bad, 'Q')
        Check "새 폴더 이름 '$bad' 로 다른 폴더에 들어가지 않음" ($r.done -and $r.cwd -eq '') "cwd=[$($r.cwd)]"
    }

    foreach ($answer in 'no', 'n ', ([string][char]0x315C), 'q') {
        $b = New-Box
        $r = Invoke-Kit $b @('', $answer, 'Q') -Work (Join-Path $b.home 'Desktop')
        Check "주의: '$answer' 로 답하면 시작하지 않음" ($r.done -and $r.cwd -eq '') "cwd=[$($r.cwd)]"
    }
    $b = New-Box
    $d = Join-Path $b.home 'Desktop'
    $r = Invoke-Kit $b @('', 'y', 'Q') -Work $d
    Check '주의: y 로 답하면 시작' ($r.done -and $r.cwd -eq $d)

    $b = New-Box -FirstRun
    $r = Invoke-Kit $b @(([string][char]0x3131), 'Q')
    Check '첫 실행: R 자리에 한글 ㄱ 을 눌러도 읽기 전용' ($r.done -and $r.calls.Contains('--sandbox read-only')) "calls=$($r.calls)"
    $b = New-Box
    $r = Invoke-Kit $b @('5', 'r', '', 'Q')
    Check '모드 선택: 1/Enter 가 아니면 읽기 전용' ($r.done -and $r.calls.Contains('--sandbox read-only')) "calls=$($r.calls)"
    $b = New-Box
    $r = Invoke-Kit $b @('5', '1', '', 'Q')
    Check '모드 선택: 1 은 파일수정' ($r.done -and $r.calls.Contains('--sandbox workspace-write'))

    $b = New-Box
    $r = Invoke-Kit $b @('', 'Q') -CodexHome '"C:\Program Files (x86)\cx"'
    Check 'CODEX_HOME: 값에 따옴표와 괄호가 있어도 키트가 켜짐' ($r.done -and $r.cwd -eq $b.work) "cwd=[$($r.cwd)]"

    $b = New-Box
    $plain = MkDir2 (Join-Path $b.work 'cafe')
    Write949 (Join-Path $plain 'sibling-marker.txt') "x`n"
    $accent = MkDir2 (Join-Path $b.work ('caf' + [char]0xE9))
    $r = Invoke-Kit $b @('', 'Q') -Work $accent
    $r2 = Invoke-Kit $b @('', 'Q')
    Check '기억: 저장 못 하는 글자의 폴더 대신 비슷한 폴더에서 켜지 않음' ($r.done -and $r2.done -and -not $r2.calls.Contains('in-sibling')) "saved=[$($r2.saved)]"

    $b = New-Box
    $r = Invoke-Kit $b @('', 'N', 'Q') -Work "$env:SystemRoot\System32"
    Check '주의: 윈도우 시스템 폴더(관리자 실행)에서 물어봄' ($r.done -and $r.cwd -eq '' -and $r.out.Contains('[주의]')) "cwd=[$($r.cwd)]"

    # ---------------------------------------------------------------- 기존 기능 유지
    $b = New-Box -FirstRun
    $r = Invoke-Kit $b @('', 'Q')
    Check '첫 실행: 환영 화면 뒤 바로 시작' ($r.done -and $r.cwd -eq $b.work -and $r.out.Contains('환영'))
    $b = New-Box
    $r = Invoke-Kit $b @('5', '2', '', 'Q')
    Check '모드: 읽기 전용으로 바꾸면 기억' ($r.done -and $r.calls.Contains('--sandbox read-only'))
    Check '읽기 전용 시작: 허락 요청을 조심하라고 알림' ($r.done -and $r.out.Contains('허락을 구하면'))
    $b = New-Box
    $r = Invoke-Kit $b @('3', 'y', 'Q')
    Check '설치: y 면 npm install' ($r.done -and $r.calls.Contains('npm install -g @openai/codex'))
    $b = New-Box
    $r = Invoke-Kit $b @('3', 'n', 'Q')
    Check '설치: n 이면 설치 안 함' ($r.done -and -not $r.calls.Contains('npm install'))
    $b = New-Box
    $r = Invoke-Kit $b @('4', 'Q')
    Check '업데이트: @latest 설치' ($r.done -and $r.calls.Contains('npm install -g @openai/codex@latest'))
    $b = New-Box
    $r = Invoke-Kit $b @('H', 'Q')
    Check '사용법 화면' ($r.done -and $r.out.Contains('자주 쓰는 명령어'))
    Check '사용법: Codex 에 없는 /help 를 안내하지 않음' ($r.done -and -not $r.out.Contains('/help') -and $r.out.Contains('명령 목록'))

    # ---------------------------------------------------------------- 저장 실패 / 고장 난 설정
    function LastSandbox($r) { @($r.calls -split "`r?`n" | Where-Object { $_ -match 'sandbox' })[-1] }

    foreach ($m in 'READ', 'read ', 'readonly', '') {
        $b = New-Box
        Write949 (Join-Path $b.data 'mode.txt') "$m`n"
        $r = Invoke-Kit $b @('', 'Q')
        Check "모드 파일이 알 수 없는 값 '$m' 이면 읽기 전용" ($r.done -and $r.calls.Contains('--sandbox read-only')) "calls=$($r.calls)"
    }

    # 기록 폴더 자리에 파일이 있어 아무것도 저장할 수 없는 상황
    $b = New-Box
    Remove-Item -LiteralPath $b.data -Recurse -Force
    Write949 $b.data "x`n"
    $r = Invoke-Kit $b @('', '5', '2', '', 'Q')
    Check '저장 실패: 고른 읽기 전용이 이번 실행에는 적용됨' ($r.done -and (LastSandbox $r) -match 'read-only') "calls=$($r.calls)"
    Check '저장 실패: 저장 못 했다고 알림' ($r.out.Contains('저장하지 못했습니다') -and -not $r.out.Contains('다음 시작부터 적용됩니다'))
    Check '저장 실패: 폴더 글자 탓으로 잘못 안내하지 않음' (-not $r.out.Contains('저장할 수 없는 글자') -and $r.out.Contains('기록 폴더에 쓸 수 없어'))

    $b = New-Box -FirstRun
    Remove-Item -LiteralPath $b.data -Recurse -Force
    Write949 $b.data "x`n"
    $r = Invoke-Kit $b @('R', 'Q')
    Check '첫 실행: 저장 실패해도 R 선택은 읽기 전용' ($r.done -and (LastSandbox $r) -match 'read-only') "calls=$($r.calls)"

    $b = New-Box
    $mf = Join-Path $b.data 'mode.txt'
    Write949 $mf "write`n"
    (Get-Item -LiteralPath $mf).IsReadOnly = $true
    $r = Invoke-Kit $b @('5', '2', '', 'Q')
    Check '모드 파일이 잠겨 있어도 고른 읽기 전용이 적용됨' ($r.done -and (LastSandbox $r) -match 'read-only') "calls=$($r.calls)"

    foreach ($kind in '읽기 전용 파일', '같은 이름의 폴더') {
        $b = New-Box
        $df = Join-Path $b.kit '진단결과.txt'
        if ($kind -eq '읽기 전용 파일') { Write949 $df "OLD-REPORT`n"; (Get-Item -LiteralPath $df).IsReadOnly = $true }
        else { [void](MkDir2 $df) }
        $r = Invoke-Kit $b @('6', 'Q')
        Check "진단 저장 실패($kind): 새 결과는 화면에 보여 줌" ($r.done -and $r.out.Contains('[인터넷 연결]') -and -not $r.out.Contains('OLD-REPORT'))
        Check "진단 저장 실패($kind): 저장했다고 말하지 않음" ($r.out.Contains('저장하지 못했습니다') -and -not $r.out.Contains('파일로 저장했습니다'))
    }

    foreach ($rc in 0, 1, -1978335189) {
        $b = New-Box
        Remove-Item -LiteralPath (Join-Path $b.fake 'node.cmd')
        Write949 (Join-Path $b.fake 'winget.cmd') "@echo off`n>>`"%T_LOG%`" echo winget %*`nexit /b $rc`n"
        $r = Invoke-Kit $b @('y')
        if ($rc -eq 0) {
            Check 'Node 자동 설치 성공: 다시 열라고 안내' ($r.done -and $r.calls.Contains('winget install') -and $r.out.Contains('설치가 끝나면') -and -not $r.out.Contains('[X]'))
        } else {
            Check "Node 자동 설치 실패($rc): 실패라고 알리고 직접 설치 안내" ($r.done -and $r.out.Contains('[X]') -and $r.out.Contains('직접 설치') -and -not $r.out.Contains('설치가 끝나면'))
        }
    }

    foreach ($keys in @(@('3', 'y', 'Q'), @('', 'y', 'Q'))) {
        $b = New-Box -NoCodex
        $r = Invoke-Kit $b $keys
        Check "설치 뒤 codex 를 못 찾으면 알려 줌 (시작 키=[$($keys[0])])" ($r.done -and $r.out.Contains('찾지 못했습니다') -and -not $r.out.Contains('[OK] 설치 완료'))
    }

    # ---------------------------------------------------------------- 음수 종료 코드 (npm / codex)
    $b = New-Box
    $r = Invoke-Kit $b @('4', 'Q') -NpmRc -4048
    Check '업데이트 실패(음수 코드): 성공이라고 말하지 않음' ($r.done -and $r.out.Contains('[X] 업데이트 실패') -and -not $r.out.Contains('[OK] 업데이트 완료'))
    $b = New-Box
    $r = Invoke-Kit $b @('7', 'y', 'n', 'Q') -NpmRc -4048
    Check '제거 실패(음수 코드): 성공이라고 말하지 않음' ($r.done -and $r.out.Contains('[X] 제거') -and -not $r.out.Contains('[OK] 프로그램 제거'))
    $b = New-Box -NoCodex
    $r = Invoke-Kit $b @('3', 'y', 'Q') -NpmRc -4048
    Check '설치 실패(음수 코드): 설치 실패라고 알림' ($r.done -and $r.out.Contains('[X] 설치에 실패') -and -not $r.out.Contains('설치는 끝났지만'))
    $b = New-Box
    $r = Invoke-Kit $b @('7', 'y', 'y', 'Q') -LogoutRc -1073741819
    Check '로그아웃 실패(음수 코드): 성공이라고 말하지 않음' ($r.done -and $r.out.Contains('[X] 로그아웃') -and -not $r.out.Contains('[OK] 로그아웃'))
    $b = New-Box
    $r = Invoke-Kit $b @('6', 'Q') -LoginRc -1
    Check '진단: 로그인 확인이 음수 코드여도 안 됨으로 표시' (Read949 (Join-Path $b.kit '진단결과.txt')).Contains('아직 로그인 안 됨')

    # ---------------------------------------------------------------- 안내가 화면에 남는지
    foreach ($case in 'Enter', '다른 폴더', '첫 실행') {
        $b = if ($case -eq '첫 실행') { New-Box -FirstRun } else { New-Box }
        Remove-Item -LiteralPath $b.data -Recurse -Force
        Write949 $b.data "x`n"
        $keys = switch ($case) { 'Enter' { @('', '', 'Q') } '다른 폴더' { @('', '2', '1', 'Q') } '첫 실행' { @('', 'Q') } }
        $r = Invoke-Kit $b $keys
        # 기록 폴더가 없으니 첫 화면은 항상 환영 화면이다. 안내와 시작 문구가 같은 화면에 있어야 한다.
        $screens = @($r.out -split '\[CLS\]' | Where-Object { $_.Contains('/quit') })
        $visible = $screens.Count -gt 0 -and -not ($screens | Where-Object { -not $_.Contains('기록 폴더에 쓸 수 없어') })
        Check "저장 실패 안내가 시작 화면에 남음 ($case)" ($r.done -and $visible) "screens=$($screens.Count)"
    }

    # ---------------------------------------------------------------- 진단의 실행 모드
    function ModeSection($box) { ((Read949 (Join-Path $box.kit '진단결과.txt')) -split '\[실행 모드 설정\]')[1] -split '\[마지막 폴더 기억\]' | Select-Object -First 1 }

    $b = New-Box
    Remove-Item -LiteralPath $b.data -Recurse -Force
    Write949 $b.data "x`n"
    $r = Invoke-Kit $b @('', '5', '2', '6', 'Q')
    $sec = ModeSection $b
    Check '진단: 저장 못 한 읽기 전용 선택을 그대로 표시' ($r.done -and $sec.Contains('read') -and -not $sec.Contains('기본 파일수정')) "sec=[$sec]"
    $b = New-Box
    Write949 (Join-Path $b.data 'mode.txt') "readonly`n"
    $r = Invoke-Kit $b @('6', 'Q')
    $sec = ModeSection $b
    Check '진단: 알 수 없는 값은 실제 적용되는 read 로 표시' ($r.done -and $sec.Trim() -eq 'read') "sec=[$sec]"
} finally {
    Remove-Item Env:T_WORK, Env:T_KIT -ErrorAction SilentlyContinue
    if (Test-Path -LiteralPath $root) { Remove-Item -LiteralPath $root -Recurse -Force -ErrorAction SilentlyContinue }
}

Write-Host ''
Write-Host "결과: $($script:total - $script:fails) / $($script:total) 통과, 실패 $($script:fails)"
exit $script:fails
