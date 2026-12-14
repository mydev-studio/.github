# ==============================================================================
#  MyDev Studio — Combined Universal Installer (Windows PowerShell)
#  Organization: MyDev Studio (https://github.com/mydev-studio)
#  Installs / updates all 6 modular solo-developer plugins in one command.
# ==============================================================================

[CmdletBinding()]
param (
    [ValidateSet("global", "project", "")]
    [string]$Scope = "",
    [string]$Only = "",
    [switch]$NonInteractive,
    [switch]$Help
)

$ErrorActionPreference = "Stop"
$OrgUrl = "https://github.com/mydev-studio"
$AllStages = @(
    @{ Key = "plan";   Name = "mydev-plan";   Label = "Stage 1: Discovery, Grill-Me, MVP Scope, Spec/Delta & Vertical Slices" },
    @{ Key = "design"; Name = "mydev-design"; Label = "Stage 2: Pragmatic Arch, Schema, Contracts, Anti-Slop UI & TASKS.md" },
    @{ Key = "build";  Name = "mydev-build";  Label = "Stage 3: Subagent Build, TDD, Anti-Bloat, Clean Comments & Dual-Axis Review" },
    @{ Key = "test";   Name = "mydev-test";   Label = "Stage 4: Spec-First QA, Explore & Crystallize E2E, Security & WCAG AA" },
    @{ Key = "deploy"; Name = "mydev-deploy"; Label = "Stage 5: Zero-Ops CI/CD, Safe Migrations, Human Prod Gate & Smoke/Rollback" },
    @{ Key = "ops";    Name = "mydev-ops";    Label = "Stage 6: Calm Ops, Incident Triage, Postmortem, Retention & Next-Cycle Loop" }
)

if ($Help) {
    Write-Host "MyDev Studio — Combined Universal Installer (Windows PowerShell)" -ForegroundColor Cyan
    Write-Host "Usage:"
    Write-Host "  irm https://raw.githubusercontent.com/mydev-studio/.github/main/install.ps1 | iex"
    Write-Host "  .\install.ps1 [-Scope global|project] [-Only plan,design,build] [-NonInteractive]"
    exit 0
}

try { Clear-Host } catch {}
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "         MyDev Studio — Combined Plugin Installer           " -ForegroundColor Cyan
Write-Host "          6-Stage Solo Developer AI Agent Suite             " -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "Antigravity & Claude Code compatible | Zero-MCP Core.`n" -ForegroundColor Gray

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Host "Error: Git tidak ditemukan di komputer ini." -ForegroundColor Red
    Write-Host "Silakan install Git terlebih dahulu: winget install Git.Git`n" -ForegroundColor Yellow
    exit 1
}

# 1. Resolve Scope
$choice = $Scope
if (-not $choice) {
    if ($NonInteractive) {
        $choice = "global"
    } else {
        Write-Host "Pilih mode instalasi yang Anda inginkan:`n" -ForegroundColor Yellow
        Write-Host "  [1] Global Installation (Rekomendasi - install 1x untuk SEMUA project)" -ForegroundColor White
        Write-Host "      -> Lokasi: $HOME\.gemini\config\plugins\mydev-*" -ForegroundColor Gray
        Write-Host "      -> Otomatis aktif di semua workspace/project di komputer ini.`n" -ForegroundColor Gray

        $currentDir = (Get-Location).Path
        Write-Host "  [2] Project-Scoped Installation (Khusus 1 project / repo tim)" -ForegroundColor White
        Write-Host "      -> Lokasi: $currentDir\.agents\plugins\mydev-*" -ForegroundColor Gray
        Write-Host "      -> Hanya aktif di folder project saat ini: $currentDir`n" -ForegroundColor Gray

        $inputChoice = Read-Host "Masukkan pilihan [1 atau 2] (Default: 1)"
        if ($inputChoice -eq "2") { $choice = "project" } else { $choice = "global" }
    }
}

if ($choice -eq "project") {
    $baseDir = Join-Path (Get-Location) ".agents\plugins"
    Write-Host "`nMode   : Project-Scoped ($baseDir)" -ForegroundColor Cyan
} else {
    $baseDir = Join-Path $HOME ".gemini\config\plugins"
    Write-Host "`nMode   : Global ($baseDir)" -ForegroundColor Cyan
}

# 2. Resolve Plugins to Install
$selectedInput = $Only
if (-not $selectedInput -and -not $NonInteractive) {
    Write-Host "`nPilih plugin MyDev Studio yang ingin dipasang:`n" -ForegroundColor Yellow
    Write-Host "  [1] Semua 6 Plugin (Rekomendasi — Full 6-Stage SDLC)" -ForegroundColor White
    foreach ($s in $AllStages) {
        Write-Host ("      - {0,-13} ({1})" -f $s.Name, $s.Label) -ForegroundColor Gray
    }
    Write-Host "`n  [2] Pilih sebagian tahap (contoh: plan,design,build)`n" -ForegroundColor White

    $pkgChoice = Read-Host "Masukkan pilihan [1 atau 2] (Default: 1)"
    if ($pkgChoice -eq "2") {
        $selectedInput = Read-Host "Masukkan tahap dipisah koma [plan,design,build,test,deploy,ops]"
    }
}

$selectedStages = @()
if (-not $selectedInput -or $selectedInput.Trim().ToLower() -eq "all") {
    $selectedStages = $AllStages
} else {
    $tokens = $selectedInput.Split(",") | ForEach-Object { $_.Trim().ToLower() } | Where-Object { $_ }
    foreach ($tok in $tokens) {
        $norm = $tok -replace "^mydev-", ""
        $match = $AllStages | Where-Object { $_.Key -eq $norm }
        if (-not $match) {
            Write-Host "Error: Tahap tidak dikenal '$tok'. Pilihan valid: plan, design, build, test, deploy, ops." -ForegroundColor Red
            exit 1
        }
        if (-not ($selectedStages | Where-Object { $_.Key -eq $match.Key })) {
            $selectedStages += $match
        }
    }
}

if ($selectedStages.Count -eq 0) {
    Write-Host "Tidak ada plugin yang dipilih. Keluar." -ForegroundColor Yellow
    exit 0
}

if (-not (Test-Path $baseDir)) {
    New-Item -ItemType Directory -Path $baseDir -Force | Out-Null
}

# 3. Install / Update Loop
$installedCount = 0
$updatedCount = 0
$skippedCount = 0
$failedPlugins = @()

Write-Host "`nMemproses $($selectedStages.Count) plugin MyDev Studio...`n" -ForegroundColor Yellow

foreach ($stage in $selectedStages) {
    $pluginName = $stage.Name
    $repoUrl = "$OrgUrl/$pluginName.git"
    $targetDir = Join-Path $baseDir $pluginName

    Write-Host "-> [$pluginName] $($stage.Label)" -ForegroundColor White

    if (Test-Path "$targetDir\.git") {
        $prevPref = $ErrorActionPreference
        $ErrorActionPreference = "Continue"
        try {
            & git -C $targetDir pull --rebase 2>&1 | Out-Null
            if ($LASTEXITCODE -eq 0) {
                Write-Host "   [UPDATED] Diperbarui ke versi terbaru ($targetDir)" -ForegroundColor Green
                $updatedCount++
            } else {
                Write-Host "   [WARN] git pull gagal (mungkin offline/ada edit lokal); mempertahankan versi lokal." -ForegroundColor DarkYellow
                $skippedCount++
            }
        } finally {
            $ErrorActionPreference = $prevPref
        }
    } elseif (-not (Test-Path $targetDir)) {
        $prevPref = $ErrorActionPreference
        $ErrorActionPreference = "Continue"
        try {
            & git clone --quiet $repoUrl $targetDir 2>&1 | Out-Null
            if ($LASTEXITCODE -eq 0) {
                Write-Host "   [INSTALLED] Berhasil di-clone ke $targetDir" -ForegroundColor Green
                $installedCount++
            } else {
                Write-Host "   [FAILED] Gagal clone $repoUrl (exit $LASTEXITCODE)" -ForegroundColor Red
                $failedPlugins += $pluginName
            }
        } finally {
            $ErrorActionPreference = $prevPref
        }
    } else {
        Write-Host "   [SKIPPED] Direktori sudah ada (bukan git repo): $targetDir" -ForegroundColor Yellow
        $skippedCount++
    }
}

# 4. Summary
Write-Host "`n============================================================" -ForegroundColor Green
if ($failedPlugins.Count -eq 0) {
    Write-Host "  MyDev Studio Suite Berhasil Dipasang / Diperbarui!" -ForegroundColor Green
} else {
    Write-Host "  Instalasi Selesai dengan Peringatan ($($failedPlugins.Count) gagal)" -ForegroundColor Yellow
}
Write-Host "============================================================" -ForegroundColor Green
Write-Host "Mode      : $choice" -ForegroundColor White
Write-Host "Direktori : $baseDir" -ForegroundColor Gray
Write-Host "Ringkasan : Installed=$installedCount | Updated=$updatedCount | Skipped=$skippedCount | Failed=$($failedPlugins.Count)" -ForegroundColor White

if ($failedPlugins.Count -gt 0) {
    Write-Host "Gagal     : $($failedPlugins -join ', ')" -ForegroundColor Red
}

Write-Host "`nLangkah selanjutnya:" -ForegroundColor White
Write-Host "  1. Reload / Restart Antigravity jika plugin belum langsung muncul." -ForegroundColor Gray
Write-Host "  2. Cek Customizations -> Plugins (mydev-plan s/d mydev-ops)." -ForegroundColor Gray
Write-Host "  3. Mulai proyek baru dengan prompt ke 'mydev-plan' -> output tersimpan di docs/01-plan/<slug>/." -ForegroundColor Gray
Write-Host "Organization: https://github.com/mydev-studio`n" -ForegroundColor Gray

if ($failedPlugins.Count -gt 0) { exit 1 }
