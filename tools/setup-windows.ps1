# Windows counterpart of `make pre_commit_install`: installs the lint tools
# for the current user (no admin rights needed) and the git pre-commit hook.
#
#   - Python 3.13 (winget) and pre-commit (pip --user)
#   - luacheck: the standalone luacheck.exe from the GitHub release
#   - LuaJIT (winget) for tools/lua-compile-check.sh
#   - Git's bin directory on PATH, so tools/luacheck-xlua.sh finds bash
#
# Usage, from the repository root:
#   powershell -ExecutionPolicy Bypass -File tools\setup-windows.ps1
# Open a new terminal afterwards so the PATH changes take effect.
$ErrorActionPreference = 'Stop'

$LuacheckVersion = 'v1.2.0'

function Add-UserPath([string]$dir) {
    $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
    if (($userPath -split ';') -notcontains $dir) {
        $newPath = if ($userPath) { "$($userPath.TrimEnd(';'));$dir" } else { $dir }
        [Environment]::SetEnvironmentVariable('Path', $newPath, 'User')
        Write-Host "Added to user PATH: $dir"
    }
    if (($env:Path -split ';') -notcontains $dir) { $env:Path += ";$dir" }
}

# Python
$pythonDir = Join-Path $env:LOCALAPPDATA 'Programs\Python\Python313'
$python = Join-Path $pythonDir 'python.exe'
if (-not (Test-Path $python)) {
    winget install --id Python.Python.3.13 --scope user --silent --accept-package-agreements --accept-source-agreements
    if ($LASTEXITCODE -ne 0) { throw 'Python install failed' }
}

# pre-commit
& $python -m pip install --user --quiet --no-warn-script-location pre-commit
if ($LASTEXITCODE -ne 0) { throw 'pre-commit install failed' }
$userScripts = & $python -c "import sysconfig; print(sysconfig.get_path('scripts', 'nt_user'))"
Add-UserPath $userScripts

# luacheck
$luacheckDir = Join-Path $env:LOCALAPPDATA 'Programs\luacheck'
$luacheck = Join-Path $luacheckDir 'luacheck.exe'
if (-not (Test-Path $luacheck)) {
    New-Item -ItemType Directory -Force $luacheckDir | Out-Null
    $url = "https://github.com/lunarmodules/luacheck/releases/download/$LuacheckVersion/luacheck.exe"
    Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $luacheck
}
Add-UserPath $luacheckDir

# LuaJIT (installs into %LOCALAPPDATA%\Programs\LuaJIT\bin)
$luajitDir = Join-Path $env:LOCALAPPDATA 'Programs\LuaJIT\bin'
if (-not (Test-Path (Join-Path $luajitDir 'luajit.exe'))) {
    winget install --id DEVCOM.LuaJIT --silent --accept-package-agreements --accept-source-agreements
    if ($LASTEXITCODE -ne 0) { throw 'LuaJIT install failed' }
}
Add-UserPath $luajitDir

# bash for the shell script hooks
$git = (Get-Command git -ErrorAction Stop).Source
Add-UserPath (Join-Path (Split-Path (Split-Path $git)) 'bin')

# git hook + hook environments
pre-commit install
if ($LASTEXITCODE -ne 0) { throw 'pre-commit install failed' }
pre-commit install-hooks
if ($LASTEXITCODE -ne 0) { throw 'pre-commit install-hooks failed' }

Write-Host 'Done. Run the hooks with: pre-commit run --all-files'
