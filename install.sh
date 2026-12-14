#!/usr/bin/env bash
# ==============================================================================
#  MyDev Studio — Combined Universal Installer (macOS, Linux, WSL, Git Bash)
#  Organization: MyDev Studio (https://github.com/mydev-studio)
#  Installs / updates all 6 modular solo-developer plugins (+ optional companions:
#  mybiz-research & figcraft-studio) in one command.
# ==============================================================================

set -e

ORG_URL="https://github.com/mydev-studio"
ALL_KEYS=(core plan design build test deploy ops)
ALL_COMPANIONS=(mybiz figcraft)

CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
GRAY='\033[0;90m'
NC='\033[0m'

plugin_name_for() {
    case "$1" in
        core|plan|design|build|test|deploy|ops) echo "mydev-$1" ;;
        mybiz)    echo "mybiz-research" ;;
        figcraft) echo "figcraft-studio" ;;
        *)        echo "" ;;
    esac
}

plugin_url_for() {
    case "$1" in
        core|plan|design|build|test|deploy|ops) echo "${ORG_URL}/mydev-$1.git" ;;
        mybiz)    echo "https://github.com/mybiz-studio/mybiz-research.git" ;;
        figcraft) echo "https://github.com/donihadimas/figcraft-studio.git" ;;
        *)        echo "" ;;
    esac
}

plugin_label_for() {
    case "$1" in
        core)     echo "Master Router: Auto-detects SDLC stage (01..06) & routes to the right plugin" ;;
        plan)     echo "Stage 1: Discovery, Grill-Me, MVP Scope, Spec/Delta & Vertical Slices" ;;
        design)   echo "Stage 2: Pragmatic Arch, Schema, Contracts, Anti-Slop UI & TASKS.md" ;;
        build)    echo "Stage 3: Subagent Build, TDD, Anti-Bloat, Clean Comments & Dual-Axis Review" ;;
        test)     echo "Stage 4: Spec-First QA, Explore & Crystallize E2E, Security & WCAG AA" ;;
        deploy)   echo "Stage 5: Zero-Ops CI/CD, Safe Migrations, Human Prod Gate & Smoke/Rollback" ;;
        ops)      echo "Stage 6: Calm Ops, Incident Triage, Postmortem, Retention & Next-Cycle Loop" ;;
        mybiz)    echo "Companion (Pre-Stage 1): Market, Academic, Competitor & Mom Test Research" ;;
        figcraft) echo "Companion (Stage 2 UI): FigCraft MCP Canvas, ui-ux-pro-max & 100-pt Audit" ;;
        *)        echo "" ;;
    esac
}

usage() {
    echo "MyDev Studio — Combined Universal Installer"
    echo "Usage: $0 [global|project] [--only core,plan,design] [--with mybiz,figcraft|all] [--non-interactive|-y]"
    echo ""
    echo "Valid stages for --only     : core, plan, design, build, test, deploy, ops (or 'all' / 'none')"
    echo "Optional companions (--with): mybiz (mybiz-research), figcraft (figcraft-studio), all"
}

SCOPE=""
ONLY=""
WITH=""
NON_INTERACTIVE=false

while [ $# -gt 0 ]; do
    case "$1" in
        global|project)
            SCOPE="$1"
            ;;
        --scope)
            shift
            SCOPE="${1:-}"
            ;;
        --only)
            shift
            ONLY="${1:-}"
            ;;
        --with)
            shift
            WITH="${1:-}"
            ;;
        --non-interactive|-y)
            NON_INTERACTIVE=true
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo -e "${RED}Error: Argumen tidak dikenali: '$1'.${NC}"
            usage
            exit 1
            ;;
    esac
    shift
done

clear 2>/dev/null || true
echo -e "${CYAN}============================================================${NC}"
echo -e "${CYAN}         MyDev Studio — Combined Plugin Installer           ${NC}"
echo -e "${CYAN}          6-Stage Solo Developer AI Agent Suite             ${NC}"
echo -e "${CYAN}============================================================${NC}"
echo -e "${GRAY}Antigravity & Claude Code compatible | Zero-MCP Core.\n${NC}"

if ! command -v git >/dev/null 2>&1; then
    echo -e "${RED}Error: Git tidak ditemukan. Silakan install Git terlebih dahulu.${NC}"
    exit 1
fi

if [ -n "$SCOPE" ] && [ "$SCOPE" != "global" ] && [ "$SCOPE" != "project" ]; then
    echo -e "${RED}Error: Scope tidak valid: '$SCOPE'. Gunakan 'global' atau 'project'.${NC}"
    exit 1
fi

# 1. Resolve Scope
if [ -z "$SCOPE" ]; then
    if [ "$NON_INTERACTIVE" = true ] || [ ! -r /dev/tty ]; then
        SCOPE="global"
        echo -e "${YELLOW}Mode non-interaktif terdeteksi — menggunakan default: Global Installation.${NC}"
    else
        echo -e "${YELLOW}Pilih mode instalasi yang Anda inginkan:\n${NC}"
        echo -e "  [1] Global Installation (Rekomendasi — install 1x untuk SEMUA project)"
        echo -e "${GRAY}      -> Lokasi: $HOME/.gemini/config/plugins/${NC}"
        echo -e "${GRAY}      -> Otomatis aktif di semua workspace/project di komputer ini.\n${NC}"
        echo -e "  [2] Project-Scoped Installation (Khusus 1 project / repo tim)"
        echo -e "${GRAY}      -> Lokasi: $(pwd)/.agents/plugins/${NC}"
        echo -e "${GRAY}      -> Hanya aktif di folder project saat ini: $(pwd)\n${NC}"
        if read -r -p "Masukkan pilihan [1 atau 2] (Default: 1): " INPUT_CHOICE </dev/tty; then
            if [ "$INPUT_CHOICE" = "2" ]; then SCOPE="project"; else SCOPE="global"; fi
        else
            SCOPE="global"
        fi
    fi
fi

if [ "$SCOPE" = "project" ]; then
    BASE_DIR="$(pwd)/.agents/plugins"
    SCOPE_LABEL="Project-Scoped (khusus project: $(pwd))"
else
    BASE_DIR="$HOME/.gemini/config/plugins"
    SCOPE_LABEL="Global (aktif di semua project)"
fi

echo -e "\n${CYAN}Mode   :${NC} $SCOPE_LABEL"
echo -e "${CYAN}Target :${NC} $BASE_DIR"

# 2. Resolve Core MyDev Studio Plugins
if [ -z "$ONLY" ] && [ "$NON_INTERACTIVE" = false ] && [ -r /dev/tty ]; then
    echo -e "\n${YELLOW}Pilih plugin MyDev Studio yang ingin dipasang:\n${NC}"
    echo -e "  [1] Semua 7 Plugin (Rekomendasi — Master Router + Full 6-Stage SDLC)"
    for k in "${ALL_KEYS[@]}"; do
        printf "${GRAY}      - mydev-%-7s (%s)${NC}\n" "$k" "$(plugin_label_for "$k")"
    done
    echo -e "\n  [2] Pilih sebagian tahap (contoh: core,plan,design,build)\n"
    if read -r -p "Masukkan pilihan [1 atau 2] (Default: 1): " PKG_CHOICE </dev/tty; then
        if [ "$PKG_CHOICE" = "2" ]; then
            read -r -p "Masukkan tahap dipisah koma [core,plan,design,build,test,deploy,ops]: " ONLY </dev/tty || true
        fi
    fi
fi

SELECTED_KEYS=()
ONLY_LOWER="$(echo "$ONLY" | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]')"
if [ -z "$ONLY_LOWER" ] || [ "$ONLY_LOWER" = "all" ]; then
    SELECTED_KEYS=("${ALL_KEYS[@]}")
elif [ "$ONLY_LOWER" != "none" ]; then
    IFS=',' read -ra RAW_TOKENS <<< "$ONLY"
    for raw in "${RAW_TOKENS[@]}"; do
        tok="$(echo "$raw" | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]')"
        tok="${tok#mydev-}"
        [ -z "$tok" ] && continue
        case "$tok" in
            core|plan|design|build|test|deploy|ops) ;;
            *)
                echo -e "${RED}Error: Tahap tidak dikenal '$raw'. Pilihan valid: core, plan, design, build, test, deploy, ops.${NC}"
                exit 1
                ;;
        esac
        ALREADY=false
        for existing in "${SELECTED_KEYS[@]}"; do
            if [ "$existing" = "$tok" ]; then ALREADY=true; break; fi
        done
        if [ "$ALREADY" = false ]; then
            SELECTED_KEYS+=("$tok")
        fi
    done
fi

# 3. Resolve Optional Companion Plugins (mybiz-research & figcraft-studio)
if [ -z "$WITH" ] && [ "$NON_INTERACTIVE" = false ] && [ -r /dev/tty ]; then
    echo -e "\n${YELLOW}[Opsional] Pasang Companion Plugins? (Tekan Enter untuk lewati)\n${NC}"
    echo -e "  [0] Tidak usah / Lewati (Default — hanya MyDev Studio)"
    echo -e "  [1] mybiz-research   — Pre-Stage 1: Riset pasar, jurnal ilmiah, kompetitor & Mom Test"
    echo -e "  [2] figcraft-studio  — Stage 2 UI Boost: FigCraft MCP Canvas, ui-ux-pro-max & 100-pt Audit"
    echo -e "  [3] Keduanya (mybiz-research + figcraft-studio)\n"
    if read -r -p "Masukkan pilihan [0, 1, 2, atau 3] (Default: 0): " COMP_CHOICE </dev/tty; then
        case "$COMP_CHOICE" in
            1) WITH="mybiz" ;;
            2) WITH="figcraft" ;;
            3) WITH="all" ;;
            *) WITH="" ;;
        esac
    fi
fi

WITH_LOWER="$(echo "$WITH" | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]')"
if [ -n "$WITH_LOWER" ] && [ "$WITH_LOWER" != "none" ]; then
    if [ "$WITH_LOWER" = "all" ]; then
        for ck in "${ALL_COMPANIONS[@]}"; do
            SELECTED_KEYS+=("$ck")
        done
    else
        IFS=',' read -ra COMP_TOKENS <<< "$WITH"
        for craw in "${COMP_TOKENS[@]}"; do
            ctok="$(echo "$craw" | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]')"
            [ -z "$ctok" ] && continue
            case "$ctok" in
                mybiz|research|mybiz-research) cnorm="mybiz" ;;
                figcraft|figcraft-studio)      cnorm="figcraft" ;;
                *)
                    echo -e "${RED}Error: Companion tidak dikenal '$craw'. Pilihan valid: mybiz (mybiz-research), figcraft (figcraft-studio), all.${NC}"
                    exit 1
                    ;;
            esac
            ALREADY=false
            for existing in "${SELECTED_KEYS[@]}"; do
                if [ "$existing" = "$cnorm" ]; then ALREADY=true; break; fi
            done
            if [ "$ALREADY" = false ]; then
                SELECTED_KEYS+=("$cnorm")
            fi
        done
    fi
fi

if [ "${#SELECTED_KEYS[@]}" -eq 0 ]; then
    echo -e "${YELLOW}Tidak ada plugin yang dipilih. Keluar.${NC}"
    exit 0
fi

mkdir -p "$BASE_DIR"

# 4. Install / Update Loop
INSTALLED=0
UPDATED=0
SKIPPED=0
FAILED_LIST=()

echo -e "\n${YELLOW}Memproses ${#SELECTED_KEYS[@]} plugin...${NC}\n"

for key in "${SELECTED_KEYS[@]}"; do
    PLUGIN_NAME="$(plugin_name_for "$key")"
    REPO_URL="$(plugin_url_for "$key")"
    TARGET_DIR="${BASE_DIR}/${PLUGIN_NAME}"

    echo -e "-> [${PLUGIN_NAME}] $(plugin_label_for "$key")"

    if [ -d "$TARGET_DIR/.git" ]; then
        if git -C "$TARGET_DIR" pull --rebase >/dev/null 2>&1; then
            echo -e "   ${GREEN}[UPDATED]${NC} Diperbarui ke versi terbaru ($TARGET_DIR)"
            UPDATED=$((UPDATED + 1))
        else
            echo -e "   ${YELLOW}[WARN]${NC} git pull gagal (mungkin offline/ada edit lokal); mempertahankan versi lokal."
            SKIPPED=$((SKIPPED + 1))
        fi
    elif [ ! -d "$TARGET_DIR" ]; then
        if git clone --quiet "$REPO_URL" "$TARGET_DIR" >/dev/null 2>&1; then
            echo -e "   ${GREEN}[INSTALLED]${NC} Berhasil di-clone ke $TARGET_DIR"
            INSTALLED=$((INSTALLED + 1))
        else
            echo -e "   ${RED}[FAILED]${NC} Gagal clone $REPO_URL"
            FAILED_LIST+=("$PLUGIN_NAME")
        fi
    else
        echo -e "   ${YELLOW}[SKIPPED]${NC} Direktori sudah ada (bukan git repo): $TARGET_DIR"
        SKIPPED=$((SKIPPED + 1))
    fi
done

# 5. Summary
echo -e "\n${GREEN}============================================================${NC}"
if [ "${#FAILED_LIST[@]}" -eq 0 ]; then
    echo -e "${GREEN}  MyDev Studio Suite Berhasil Dipasang / Diperbarui!${NC}"
else
    echo -e "${YELLOW}  Instalasi Selesai dengan Peringatan (${#FAILED_LIST[@]} gagal)${NC}"
fi
echo -e "${GREEN}============================================================${NC}"
echo -e "Mode      : $SCOPE_LABEL"
echo -e "Direktori : $BASE_DIR"
echo -e "Ringkasan : Installed=${INSTALLED} | Updated=${UPDATED} | Skipped=${SKIPPED} | Failed=${#FAILED_LIST[@]}"

if [ "${#FAILED_LIST[@]}" -gt 0 ]; then
    echo -e "${RED}Gagal     : ${FAILED_LIST[*]}${NC}"
fi

echo -e "\nLangkah selanjutnya:"
echo -e "  1. Reload / Restart Antigravity jika plugin belum langsung muncul."
echo -e "  2. Cek Customizations -> Plugins untuk memverifikasi semua plugin yang terpasang."
echo -e "  3. Mulai proyek baru dengan 'mydev-plan' (atau 'mybiz-research' dulu jika dipasang)."
echo -e "${GRAY}Organization: https://github.com/mydev-studio${NC}\n"

if [ "${#FAILED_LIST[@]}" -gt 0 ]; then
    exit 1
fi
