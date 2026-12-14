# MyDev Studio — Organization Profile & Combined Installer (`.github`)

This repository hosts the GitHub organization profile for **[MyDev Studio](https://github.com/mydev-studio)** (`profile/README.md`) and the universal combined installers (`install.ps1` and `install.sh`) for the Master Router + all 6 modular solo-developer plugins (+ optional companions `mybiz-research` & `figcraft-studio`):

0. [`mydev-core`](https://github.com/mydev-studio/mydev-core) *(Master SDLC Router & Meta-Orchestrator)*
1. [`mydev-plan`](https://github.com/mydev-studio/mydev-plan)
2. [`mydev-design`](https://github.com/mydev-studio/mydev-design)
3. [`mydev-build`](https://github.com/mydev-studio/mydev-build)
4. [`mydev-test`](https://github.com/mydev-studio/mydev-test)
5. [`mydev-deploy`](https://github.com/mydev-studio/mydev-deploy)
6. [`mydev-ops`](https://github.com/mydev-studio/mydev-ops)

## Quick Install All 6 Plugins

**Windows (PowerShell):**
```powershell
irm https://raw.githubusercontent.com/mydev-studio/.github/main/install.ps1 | iex
```

**macOS / Linux / WSL / Git Bash:**
```bash
curl -fsSL https://raw.githubusercontent.com/mydev-studio/.github/main/install.sh | bash
```

See [profile/README.md](profile/README.md) for full documentation, selective stage installation (`--only`), optional companion plugins (`--with mybiz,figcraft` / `-With "all"`), and architecture overview.
