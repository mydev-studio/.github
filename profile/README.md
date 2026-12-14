# MyDev Studio

> **6 Modular AI Agent Plugins for the Complete Solo Software Development Lifecycle** — built for **Google Antigravity** and **Claude Code**.

`MyDev Studio` turns solo software engineering from chaotic *vibe coding* into a disciplined, closed-loop 6-stage pipeline with deterministic Python stdlib quality gates, anti-sycophancy critics, anti-AI-slop design rules, and zero mandatory MCP setup.

---

## Closed-Loop 6-Stage Architecture

```mermaid
flowchart LR
    Biz["Optional Upstream\nmybiz-research"] -.-> P1
    P1["1. mydev-plan\ndocs/01-plan/"] --> P2["2. mydev-design\ndocs/02-design/"]
    P2 --> P3["3. mydev-build\ndocs/03-build/"]
    P3 --> P4["4. mydev-test\ndocs/04-test/"]
    P4 --> P5["5. mydev-deploy\ndocs/05-deploy/"]
    P5 --> P6["6. mydev-ops\ndocs/06-ops/"]
    P6 -- "ITERATE (Delta Spec Brief)" --> P1
```

Every plugin persists structured Markdown artifacts inside your project's `docs/01-plan/` through `docs/06-ops/` folders so each stage reads the previous stage's verified `HANDOFF.md` without context rot.

---

## One-Liner Combined Installer (All 6 Plugins + Optional Companions)

Install or update all 6 `mydev-*` plugins at once (**Global** or **Project-Scoped**), with optional opt-in installation of companion plugins **[`mybiz-research`](https://github.com/mybiz-studio/mybiz-research)** and **[`figcraft-studio`](https://github.com/donihadimas/figcraft-studio)**.

### Windows (PowerShell)
```powershell
irm https://raw.githubusercontent.com/mydev-studio/.github/main/install.ps1 | iex
```

**Non-interactive / selective / companion examples (PowerShell):**
```powershell
# Install all 6 MyDev plugins globally without prompts
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/mydev-studio/.github/main/install.ps1))) -Scope global -NonInteractive

# Install all 6 MyDev plugins + both companions (mybiz-research & figcraft-studio)
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/mydev-studio/.github/main/install.ps1))) -Scope global -With "all" -NonInteractive

# Install selected stages + figcraft-studio only into current project
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/mydev-studio/.github/main/install.ps1))) -Scope project -Only "plan,design,build" -With "figcraft"
```

### macOS / Linux / WSL / Git Bash
```bash
curl -fsSL https://raw.githubusercontent.com/mydev-studio/.github/main/install.sh | bash
```

**Non-interactive / selective / companion examples (Bash):**
```bash
# Install all 6 MyDev plugins globally without prompts
curl -fsSL https://raw.githubusercontent.com/mydev-studio/.github/main/install.sh | bash -s -- global --non-interactive

# Install all 6 MyDev plugins + both companions (mybiz-research & figcraft-studio)
curl -fsSL https://raw.githubusercontent.com/mydev-studio/.github/main/install.sh | bash -s -- global --with all --non-interactive

# Install selected stages + mybiz-research only into current project
curl -fsSL https://raw.githubusercontent.com/mydev-studio/.github/main/install.sh | bash -s -- project --only plan,design,build --with mybiz
```

> **Prerequisites:** `git` and `python 3.9+` (for deterministic zero-dependency validator scripts). All 6 core plugins are **Zero-MCP** out of the box, with optional BYOK `mcp_config.optional.json` templates in every repo.

---

## The 7 Modular Plugins (Master Router + 6 SDLC Stages)

| Stage | Plugin | Output Path | Core Capabilities | Skills / Agents |
| :---: | :--- | :--- | :--- | :---: |
| **0** | **[`mydev-core`](https://github.com/mydev-studio/mydev-core)** | *(Router)* | **Master SDLC Meta-Orchestrator:** scans `docs/01-plan/`..`docs/06-ops/` & installed plugins via `detect_stage.py`, displays SDLC board, and routes cleanly to the right plugin | 1 / 0 |
| **1** | **[`mydev-plan`](https://github.com/mydev-studio/mydev-plan)** | `docs/01-plan/<slug>/` | Socratic `grill-me`, Ruthless MVP Scoping, Lean PRD, Greenfield Spec / Brownfield **Delta Spec**, Vertical Slices (`SLICES.md`), Risks & Quality Gate | 8 / 3 |
| **2** | **[`mydev-design`](https://github.com/mydev-studio/mydev-design)** | `docs/02-design/<slug>/` | Pragmatic Monolith, `ADR-Lite`, `Threat Model Lite`, Schema ERD, API Contracts, Anti-AI-Slop Design System, Wireframe→Hi-Fi (FigCraft/Stitch Hybrid Bridge), Maker–Checker Audit, & Atomic `TASKS.md` | 8 / 4 |
| **3** | **[`mydev-build`](https://github.com/mydev-studio/mydev-build)** | `docs/03-build/<slug>/` | Subagent-Driven Build from `TASKS.md`, Strict TDD, 7-Rung Anti-Bloat, Karpathy Surgical Deep Modules, Clean Comments (*Why, Never What*), Context7 Live Docs, Systematic Debugging, Iron Law Verification, Code Simplifier, & Dual-Axis Review | 14 / 4 |
| **4** | **[`mydev-test`](https://github.com/mydev-studio/mydev-test)** | `docs/04-test/<slug>/` | Spec-First Anti-Bias QA Matrix (`<= 10` Tier-1 E2E), Explore & Crystallize (Playwright/Chrome DevTools MCP), Contract Integration QA, OWASP Security Probes, WCAG AA A11y, Flake Triage, & `GO_FOR_DEPLOY` Gate | 8 / 4 |
| **5** | **[`mydev-deploy`](https://github.com/mydev-studio/mydev-deploy)** | `docs/05-deploy/<slug>/` | Zero-Ops Single-File GitHub Actions, PaaS/Container/SemVer Shipper, Expand & Contract DB Migration Audit, Secret-Leak Scanner, Pre-Launch Observability, Mandatory **Human Production Gate**, Post-Deploy Smoke Tests & Instant Rollback | 8 / 3 |
| **6** | **[`mydev-ops`](https://github.com/mydev-studio/mydev-ops)** | `docs/06-ops/<slug>/` | Fatigue-Free Ops Playbook, Grouped Weekly Renovate/Dependabot, Contain-First Incident Triage, Blameless 5-Whys Postmortem, Anti-Vanity Retention Review, & `PERSIST / ITERATE / PIVOT / SUNSET` Loop | 6 / 3 |

---

## Install Individual Plugins

Prefer installing a single stage? Each repository ships its own standalone installer:

| Plugin | Windows (PowerShell) | macOS / Linux / WSL |
| :--- | :--- | :--- |
| `mydev-plan` | `irm https://raw.githubusercontent.com/mydev-studio/mydev-plan/main/install.ps1 \| iex` | `curl -fsSL https://raw.githubusercontent.com/mydev-studio/mydev-plan/main/install.sh \| bash` |
| `mydev-design` | `irm https://raw.githubusercontent.com/mydev-studio/mydev-design/main/install.ps1 \| iex` | `curl -fsSL https://raw.githubusercontent.com/mydev-studio/mydev-design/main/install.sh \| bash` |
| `mydev-build` | `irm https://raw.githubusercontent.com/mydev-studio/mydev-build/main/install.ps1 \| iex` | `curl -fsSL https://raw.githubusercontent.com/mydev-studio/mydev-build/main/install.sh \| bash` |
| `mydev-test` | `irm https://raw.githubusercontent.com/mydev-studio/mydev-test/main/install.ps1 \| iex` | `curl -fsSL https://raw.githubusercontent.com/mydev-studio/mydev-test/main/install.sh \| bash` |
| `mydev-deploy` | `irm https://raw.githubusercontent.com/mydev-studio/mydev-deploy/main/install.ps1 \| iex` | `curl -fsSL https://raw.githubusercontent.com/mydev-studio/mydev-deploy/main/install.sh \| bash` |
| `mydev-ops` | `irm https://raw.githubusercontent.com/mydev-studio/mydev-ops/main/install.ps1 \| iex` | `curl -fsSL https://raw.githubusercontent.com/mydev-studio/mydev-ops/main/install.sh \| bash` |

---

## Companion Ecosystems

- **[MyBiz Studio (`mybiz-research`)](https://github.com/mybiz-studio/mybiz-research):** Evidence-first market, academic, competitor, and community validation — `mydev-plan` automatically ingests `docs/research/*/report.md`.
- **[FigCraft Studio (`figcraft-studio`)](https://github.com/donihadimas/figcraft-studio):** Native FigCraft MCP canvas automation + `ui-ux-pro-max` — `mydev-design` automatically bridges to it when installed without prompt conflicts.

---

## Design Philosophy

1. **Zero Mandatory MCPs:** Every core workflow runs cleanly out of the box with Python 3.9+ stdlib validators (`validate_*.py`).
2. **Dual-Compatible:** Every repo includes both `plugin.json` (Antigravity) and `.claude-plugin/plugin.json` (Claude Code).
3. **Maker–Checker & Anti-Sycophancy:** Dedicated red-team critics and independent reviewers prevent scope creep, overengineering, AI slop, comment slop, and unverified completion claims.
4. **Bilingual Adaptive:** Responds and authors project specs in Indonesian or English matching your prompt.
