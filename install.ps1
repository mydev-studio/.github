# ==============================================================================
#  MyDev Studio - Combined Universal Installer (Windows PowerShell)
#  Organization: MyDev Studio (https://github.com/mydev-studio)
#  Installs / updates mydev-core + all 6 solo-developer plugins (+ optional
#  companions: mybiz-research & figcraft-studio) in one command.
# ==============================================================================

& {
    param (
        [ValidateSet("global", "project", "")]
        [string]$Scope = "",
        [string]$Only = "",
        [string]$With = "",
        [switch]$NonInteractive,
        [switch]$Help
    )

    $ErrorActionPreference = "Stop"
    $OrgUrl = "https://github.com/mydev-studio"

    $AllStages = @(
        @{ Key = "core";   Name = "mydev-core";   Url = "$OrgUrl/mydev-core.git";   Label = "Master Router: Auto-detects SDLC stage (01..06) & routes to the right plugin" },
        @{ Key = "plan";   Name = "mydev-plan";   Url = "$OrgUrl/mydev-plan.git";   Label = "Stage 1: Discovery, Grill-Me, MVP Scope, Spec/Delta & Vertical Slices" },
        @{ Key = "design"; Name = "mydev-design"; Url = "$OrgUrl/mydev-design.git"; Label = "Stage 2: Pragmatic Arch, Schema, Contracts, Anti-Slop UI & TASKS.md" },
        @{ Key = "build";  Name = "mydev-build";  Url = "$OrgUrl/mydev-build.git";  Label = "Stage 3: Subagent Build, TDD, Anti-Bloat, Clean Comments & Dual-Axis Review" },
        @{ Key = "test";   Name = "mydev-test";   Url = "$OrgUrl/mydev-test.git";   Label = "Stage 4: Spec-First QA, Explore & Crystallize E2E, Security & WCAG AA" },
        @{ Key = "deploy"; Name = "mydev-deploy"; Url = "$OrgUrl/mydev-deploy.git"; Label = "Stage 5: Zero-Ops CI/CD, Safe Migrations, Human Prod Gate & Smoke/Rollback" },
        @{ Key = "ops";    Name = "mydev-ops";    Url = "$OrgUrl/mydev-ops.git";    Label = "Stage 6: Calm Ops, Incident Triage, Postmortem, Retention & Next-Cycle Loop" }
    )

    $AllCompanions = @(
        @{ Key = "mybiz";    Aliases = @("mybiz", "research", "mybiz-research"); Name = "mybiz-research";  Url = "https://github.com/mybiz-studio/mybiz-research.git"; Label = "Companion (Pre-Stage 1): Market, Academic, Competitor & Mom Test Research" },
        @{ Key = "figcraft"; Aliases = @("figcraft", "figcraft-studio");         Name = "figcraft-studio"; Url = "https://github.com/donihadimas/figcraft-studio.git"; Label = "Companion (Stage 2 UI): FigCraft MCP Canvas, ui-ux-pro-max & 100-pt Audit" }
    )

    if ($Help) {
        Write-Host "MyDev Studio - Combined Universal Installer (Windows PowerShell)" -ForegroundColor Cyan
        Write-Host "Usage:"
        Write-Host "  irm https://raw.githubusercontent.com/mydev-studio/.github/main/install.ps1 | iex"
        Write-Host "  .\install.ps1 [-Scope global|project] [-Only core,plan,design] [-With mybiz,figcraft|all] [-NonInteractive]"
        Write-Host ""
        Write-Host "Optional Companions (-With): mybiz (mybiz-research), figcraft (figcraft-studio), all"
        return
    }

    try { Clear-Host } catch {}
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host "         MyDev Studio - Combined Plugin Installer           " -ForegroundColor Cyan
    Write-Host "          Master Router + 6-Stage Solo Dev Suite            " -ForegroundColor Cyan
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host "Antigravity & Claude Code compatible | Zero-MCP Core.`n" -ForegroundColor Gray

    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        Write-Host "Error: Git tidak ditemukan di komputer ini." -ForegroundColor Red
        Write-Host "Silakan install Git terlebih dahulu: winget install Git.Git`n" -ForegroundColor Yellow
        return
    }

    # 1. Resolve Scope
    $choice = $Scope
    if (-not $choice) {
        if ($NonInteractive) {
            $choice = "global"
        } else {
            Write-Host "Pilih mode instalasi yang Anda inginkan:`n" -ForegroundColor Yellow
            Write-Host "  [1] Global Installation (Rekomendasi - install 1x untuk SEMUA project)" -ForegroundColor White
            Write-Host "      -> Lokasi: $HOME\.gemini\config\plugins\" -ForegroundColor Gray
            Write-Host "      -> Otomatis aktif di semua workspace/project di komputer ini.`n" -ForegroundColor Gray

            $currentDir = (Get-Location).Path
            Write-Host "  [2] Project-Scoped Installation (Khusus 1 project / repo tim)" -ForegroundColor White
            Write-Host "      -> Lokasi: $currentDir\.agents\plugins\" -ForegroundColor Gray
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

    # 2. Resolve Core MyDev Studio Plugins
    $selectedInput = $Only
    if (-not $selectedInput -and -not $NonInteractive) {
        Write-Host "`nPilih plugin MyDev Studio yang ingin dipasang:`n" -ForegroundColor Yellow
        Write-Host "  [1] Semua 7 Plugin (Rekomendasi - Master Router + Full 6-Stage SDLC)" -ForegroundColor White
        foreach ($s in $AllStages) {
            Write-Host ("      - {0,-13} ({1})" -f $s.Name, $s.Label) -ForegroundColor Gray
        }
        Write-Host "`n  [2] Pilih sebagian tahap (contoh: core,plan,design,build)`n" -ForegroundColor White

        $pkgChoice = Read-Host "Masukkan pilihan [1 atau 2] (Default: 1)"
        if ($pkgChoice -eq "2") {
            $selectedInput = Read-Host "Masukkan tahap dipisah koma [core,plan,design,build,test,deploy,ops]"
        }
    }

    $selectedPlugins = @()
    if (-not $selectedInput -or $selectedInput.Trim().ToLower() -eq "all") {
        $selectedPlugins += $AllStages
    } elseif ($selectedInput.Trim().ToLower() -ne "none") {
        $tokens = $selectedInput.Split(",") | ForEach-Object { $_.Trim().ToLower() } | Where-Object { $_ }
        foreach ($tok in $tokens) {
            $norm = $tok -replace "^mydev-", ""
            $match = $AllStages | Where-Object { $_.Key -eq $norm }
            if (-not $match) {
                Write-Host "Error: Tahap tidak dikenal '$tok'. Pilihan valid: core, plan, design, build, test, deploy, ops." -ForegroundColor Red
                return
            }
            if (-not ($selectedPlugins | Where-Object { $_.Name -eq $match.Name })) {
                $selectedPlugins += $match
            }
        }
    }

    # 3. Resolve Optional Companion Plugins (mybiz-research & figcraft-studio)
    $companionInput = $With
    if (-not $companionInput -and -not $NonInteractive) {
        Write-Host "`n[Opsional] Pasang Companion Plugins? (Tekan Enter untuk lewati)`n" -ForegroundColor Yellow
        Write-Host "  [0] Tidak usah / Lewati (Default - hanya MyDev Studio)" -ForegroundColor White
        Write-Host "  [1] mybiz-research   - Pre-Stage 1: Riset pasar, jurnal ilmiah, kompetitor & Mom Test" -ForegroundColor White
        Write-Host "  [2] figcraft-studio  - Stage 2 UI Boost: FigCraft MCP Canvas, ui-ux-pro-max & 100-pt Audit" -ForegroundColor White
        Write-Host "  [3] Keduanya (mybiz-research + figcraft-studio)`n" -ForegroundColor White

        $compChoice = Read-Host "Masukkan pilihan [0, 1, 2, atau 3] (Default: 0)"
        switch ($compChoice.Trim()) {
            "1" { $companionInput = "mybiz" }
            "2" { $companionInput = "figcraft" }
            "3" { $companionInput = "all" }
            default { $companionInput = "" }
        }
    }

    if ($companionInput -and $companionInput.Trim().ToLower() -ne "none") {
        if ($companionInput.Trim().ToLower() -eq "all") {
            $selectedPlugins += $AllCompanions
        } else {
            $compTokens = $companionInput.Split(",") | ForEach-Object { $_.Trim().ToLower() } | Where-Object { $_ }
            foreach ($ctok in $compTokens) {
                $cmatch = $AllCompanions | Where-Object { $_.Aliases -contains $ctok }
                if (-not $cmatch) {
                    Write-Host "Error: Companion tidak dikenal '$ctok'. Pilihan valid: mybiz (mybiz-research), figcraft (figcraft-studio), all." -ForegroundColor Red
                    return
                }
                if (-not ($selectedPlugins | Where-Object { $_.Name -eq $cmatch.Name })) {
                    $selectedPlugins += $cmatch
                }
            }
        }
    }

    if ($selectedPlugins.Count -eq 0) {
        Write-Host "Tidak ada plugin yang dipilih. Keluar." -ForegroundColor Yellow
        return
    }

    if (-not (Test-Path $baseDir)) {
        New-Item -ItemType Directory -Path $baseDir -Force | Out-Null
    }

    # 4. Install / Update Loop
    $installedCount = 0
    $updatedCount = 0
    $skippedCount = 0
    $failedPlugins = @()

    Write-Host "`nMemproses $($selectedPlugins.Count) plugin...`n" -ForegroundColor Yellow

    foreach ($pkg in $selectedPlugins) {
        $pluginName = $pkg.Name
        $repoUrl = $pkg.Url
        $targetDir = Join-Path $baseDir $pluginName

        Write-Host "-> [$pluginName] $($pkg.Label)" -ForegroundColor White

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

    # 5. Summary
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
    Write-Host "  2. Cek Customizations -> Plugins untuk memverifikasi semua plugin yang terpasang." -ForegroundColor Gray
    Write-Host "  3. Mulai proyek baru dengan 'mydev-core' atau 'mydev-plan'." -ForegroundColor Gray
    Write-Host "Organization: https://github.com/mydev-studio`n" -ForegroundColor Gray
} @args
