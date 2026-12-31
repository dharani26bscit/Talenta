# setup/setup.ps1
# Run from the repository root: .\setup\setup.ps1

# 1. Configure Git user info
$gitName = Read-Host "Enter your Git user.name"
$gitEmail = Read-Host "Enter your Git user.email"

if ($gitName) { git config --global user.name "$gitName" }
if ($gitEmail) { git config --global user.email "$gitEmail" }

# 2. Switch GitHub CLI account (optional)
$ghUser = Read-Host "Enter your GitHub username for gh auth switch (leave blank to skip)"
if ($ghUser) {
    gh auth switch -u "$ghUser"
}

# 3. Set the remote origin URL
$repoUrl = Read-Host "Paste your repo .git URL"
if ($repoUrl) {
    git remote set-url origin "$repoUrl"
}

# 4. Verify remote and status
Write-Host "`n--- Remote ---" -ForegroundColor Cyan
git remote -v

Write-Host "`n--- Git Status ---" -ForegroundColor Cyan
git status --short

# 5. Locate MinGW runtime DLLs (fixes libgcc_s_seh-1.dll not found)
$klogDir = Join-Path $PSScriptRoot "keylogger\Windows"
$klogExe = Join-Path $klogDir "klog_logger.exe"

if (-not (Test-Path (Join-Path $klogDir "libgcc_s_seh-1.dll"))) {
    $dllSearchDirs = @(
        "C:\msys64\mingw64\bin",
        "C:\msys64\ucrt64\bin",
        "C:\mingw64\bin",
        "C:\MinGW\bin",
        "C:\ProgramData\mingw64\mingw64\bin"
    )
    $gpp = Get-Command g++ -ErrorAction SilentlyContinue
    if ($gpp) {
        $dllSearchDirs = @((Split-Path $gpp.Source -Parent)) + $dllSearchDirs
    }

    $foundDir = $dllSearchDirs | Where-Object { Test-Path (Join-Path $_ "libgcc_s_seh-1.dll") } | Select-Object -First 1
    if ($foundDir) {
        $env:PATH = "$foundDir;$env:PATH"
        Write-Host "`nFound libgcc_s_seh-1.dll in $foundDir" -ForegroundColor Green
    } else {
        Write-Host "`nWarning: libgcc_s_seh-1.dll was not found on this PC." -ForegroundColor Yellow
        Write-Host "Either recompile klog_logger.exe with -static or place the DLL next to it in $klogDir." -ForegroundColor Yellow
    }
}

# 6. Start the Windows keylogger in this same terminal window
if (Test-Path $klogExe) {
    Write-Host "`nStarting klog_logger.exe (keep this terminal open)..." -ForegroundColor Green
    Set-Location $klogDir
    & $klogExe
} else {
    Write-Host "Warning: klog_logger.exe not found at $klogExe" -ForegroundColor Yellow
}