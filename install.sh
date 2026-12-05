#!/usr/bin/env bash
set -euo pipefail

# Cores
BOLD='\033[1m'
CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
RED='\033[0;31m'
RESET='\033[0m'

REPO_URL="https://github.com/jrcarls/toolbox-fast-scripts.git"
DEFAULT_CLONE_DIR="${TOOLBOX_DIR:-$HOME/.local/share/toolbox-fast-scripts}"
INSTALL_DIR="${INSTALL_DIR:-$HOME/.local/bin}"
CMD_NAME="tb"
TARGET_LINK="$INSTALL_DIR/$CMD_NAME"

# Detecta se o instalador está sendo executado dentro de um clone local do repositório
detect_local_repo() {
    local src="${BASH_SOURCE[0]:-}"
    [ -n "$src" ] && [ -f "$src" ] || return 1

    local dir
    dir="$(cd -P "$(dirname "$src")" && pwd)"
    if [ -f "$dir/$CMD_NAME" ]; then
        echo "$dir"
        return 0
    fi
    return 1
}

uninstall() {
    if [ -L "$TARGET_LINK" ]; then
        rm -f "$TARGET_LINK"
        echo -e "${GREEN}✓ Comando '${CMD_NAME}' removido de ${TARGET_LINK}${RESET}"
    elif [ -e "$TARGET_LINK" ]; then
        echo -e "${RED}Erro:${RESET} ${TARGET_LINK} não é um symlink gerenciado por este instalador. Remova manualmente se desejar." >&2
        exit 1
    else
        echo -e "${YELLOW}Comando '${CMD_NAME}' não está instalado em ${TARGET_LINK}.${RESET}"
    fi

    if [ -d "$DEFAULT_CLONE_DIR" ]; then
        echo -e "${YELLOW}Nota:${RESET} o repositório clonado permanece em ${DEFAULT_CLONE_DIR}."
        echo -e "      Para removê-lo também: ${CYAN}rm -rf \"${DEFAULT_CLONE_DIR}\"${RESET}"
    fi
}

check_path() {
    case ":$PATH:" in
        *":$INSTALL_DIR:"*)
            return 0
            ;;
        *)
            local rc_file="$HOME/.profile"
            case "${SHELL:-}" in
                */zsh)  rc_file="$HOME/.zshrc" ;;
                */bash) rc_file="$HOME/.bashrc" ;;
            esac
            echo ""
            echo -e "${YELLOW}Aviso:${RESET} ${INSTALL_DIR} não está no seu PATH."
            echo -e "Adicione ao seu ${BOLD}${rc_file}${RESET}:"
            echo ""
            local path_entry="$INSTALL_DIR"
            [ "$INSTALL_DIR" = "$HOME/.local/bin" ] && path_entry='$HOME/.local/bin'
            echo -e "  ${CYAN}echo 'export PATH=\"${path_entry}:\$PATH\"' >> ${rc_file} && source ${rc_file}${RESET}"
            echo ""
            ;;
    esac
}

install() {
    local repo_dir=""

    if repo_dir="$(detect_local_repo)"; then
        echo -e "${CYAN}Instalando a partir do repositório local:${RESET} ${repo_dir}"
    else
        repo_dir="$DEFAULT_CLONE_DIR"
        if ! command -v git >/dev/null 2>&1; then
            echo -e "${RED}Erro:${RESET} 'git' é necessário para instalação remota." >&2
            exit 1
        fi

        if [ -d "$repo_dir/.git" ]; then
            echo -e "${CYAN}Atualizando repositório existente em ${repo_dir}...${RESET}"
            git -C "$repo_dir" pull --ff-only
        else
            echo -e "${CYAN}Clonando repositório em ${repo_dir}...${RESET}"
            mkdir -p "$(dirname "$repo_dir")"
            git clone "$REPO_URL" "$repo_dir"
        fi
    fi

    chmod +x "$repo_dir/$CMD_NAME" "$repo_dir/install.sh"
    mkdir -p "$INSTALL_DIR"

    if [ -e "$TARGET_LINK" ] && [ ! -L "$TARGET_LINK" ]; then
        echo -e "${RED}Erro:${RESET} já existe um arquivo (não symlink) em ${TARGET_LINK}." >&2
        echo -e "Remova-o manualmente ou defina INSTALL_DIR=/outro/caminho." >&2
        exit 1
    fi

    ln -sfn "$repo_dir/$CMD_NAME" "$TARGET_LINK"

    echo ""
    echo -e "${GREEN}${BOLD}✓ '${CMD_NAME}' instalado com sucesso!${RESET}"
    echo -e "  Link: ${CYAN}${TARGET_LINK} -> ${repo_dir}/${CMD_NAME}${RESET}"
    check_path
    echo ""
    echo -e "  Teste com: ${CYAN}${CMD_NAME} list${RESET} ou ${CYAN}${CMD_NAME} django meu_projeto${RESET}"
}

case "${1:-}" in
    --uninstall|-u)
        uninstall
        ;;
    --help|-h)
        echo "Uso: ./install.sh [--uninstall]"
        echo ""
        echo "Variáveis opcionais:"
        echo "  INSTALL_DIR   Diretório do symlink (padrão: \$HOME/.local/bin)"
        echo "  TOOLBOX_DIR   Diretório do clone remoto (padrão: \$HOME/.local/share/toolbox-fast-scripts)"
        ;;
    "")
        install
        ;;
    *)
        echo -e "${RED}Opção inválida:${RESET} $1" >&2
        echo "Use: ./install.sh [--uninstall | --help]" >&2
        exit 1
        ;;
esac
