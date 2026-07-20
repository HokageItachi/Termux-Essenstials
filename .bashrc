#!/bin/bash


gc() {
    local out="${2:-pg}"
    gcc -Wall -Wextra -g "$1" -o "$out" && echo && "./$out" && echo
}

gg() {
    local out="${2:-pg}"
    g++ -std=c++17 -Wall -Wextra -g "$1" -o "$out" && echo && "./$out" && echo
}


cs() {
    local IP PASSWORD

    # 1. Prefer Wi-Fi
    IP=$(ifconfig wlan0 2>/dev/null | awk '/inet / {print $2}')

    # 2. Fallback to first non-loopback, non-dummy IP
    if [ -z "$IP" ]; then
        IP=$(ifconfig 2>/dev/null | awk '
            /inet / {
                if ($2 != "127.0.0.1" &&
                    $2 != "192.0.0.4") {
                    print $2
                    exit
                }
            }')
    fi

    [ -z "$IP" ] && IP="127.0.0.1"

    if [ -f ~/.config/code-server/config.yaml ]; then
        PASSWORD=$(awk '/^password:/ {print $2}' ~/.config/code-server/config.yaml)
    else
        PASSWORD="Config file not found!"
    fi

    clear
    echo "========================================"
    echo "        CODE-SERVER INFORMATION"
    echo "========================================"
    echo "Network URL : http://$IP:8080"
    echo "Local URL   : http://127.0.0.1:8080"
    echo "Password    : $PASSWORD"
    echo "========================================"
    echo

    code-server --bind-addr 0.0.0.0:8080
}


# ---------------- Git Prompt ----------------

git_prompt() {
    git rev-parse --is-inside-work-tree &>/dev/null || return

    local branch status

    branch=$(git symbolic-ref --short HEAD 2>/dev/null || git rev-parse --short HEAD)

    if ! git diff --quiet 2>/dev/null || ! git diff --cached --quiet 2>/dev/null; then
        status="✗"
    else
        status="✓"
    fi

    printf "\001\e[1;35m\002 [ %s %s ]\001\e[0m\002" "$branch" "$status"
}

PS1='\[\e[1;34m\]╭───\[\e[1;32m\]≼\[\e[1;33m\]'"$prompt"'\[\e[1;34m\]•\[\e[1;30m\]\w\[\e[1;32m\]≽$(git_prompt)
\[\e[1;34m\]╰──╼\[\e[1;32m\]✠\[\e[0m\] '


# -------- Virtual Environment Activation ----------
activate() {
    local VENV PYTHON

    # Prefer .venv over venv
    if [ -d ".venv" ]; then
        VENV=".venv"
    elif [ -d "venv" ]; then
        VENV="venv"
    else
        echo "📦 No virtual environment found. Creating .venv..."

        # Find Python
        if command -v python3 >/dev/null 2>&1; then
            PYTHON="python3"
        elif command -v python >/dev/null 2>&1; then
            PYTHON="python"
        else
            echo "❌ Python is not installed or not in PATH."
            return 1
        fi

        # Create virtual environment
        "$PYTHON" -m venv .venv || {
            echo "❌ Failed to create virtual environment."
            return 1
        }

        VENV=".venv"
    fi

    # Activate virtual environment
    if [ -f "$VENV/bin/activate" ]; then
        . "$VENV/bin/activate"
    elif [ -f "$VENV/Scripts/activate" ]; then
        . "$VENV/Scripts/activate"
    else
        echo "❌ Activation script not found in '$VENV'."
        return 1
    fi

    echo "✅ Activated virtual environment: $VENV"
}