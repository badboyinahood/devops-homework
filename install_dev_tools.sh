#!/usr/bin/env bash
set -euo pipefail

echo "Starting development tools installation..."

# Update package lists
sudo apt-get update

# Install Docker if missing
if ! command -v docker >/dev/null 2>&1; then
    echo "Installing Docker..."
    sudo apt-get install -y docker.io
else
    echo "Docker is already installed."
fi

# Install Docker Compose if missing
if ! docker compose version >/dev/null 2>&1; then
    echo "Installing Docker Compose..."
    sudo apt-get install -y docker-compose-v2
else
    echo "Docker Compose is already installed."
fi

# Install Python 3.9+ if missing
if ! command -v python3 >/dev/null 2>&1 || ! python3 -c 'import sys; exit(0 if sys.version_info >= (3, 9) else 1)'; then
    echo "Installing Python..."
    sudo apt-get install -y python3 python3-venv python3-pip
else
    echo "Python 3.9+ is already installed."
    sudo apt-get install -y python3-venv
fi

# Create virtual environment and install Django if missing
VENV_DIR="$HOME/.devops-django-venv"

if [ ! -x "$VENV_DIR/bin/python" ]; then
    echo "Creating Python virtual environment..."
    python3 -m venv "$VENV_DIR"
fi

if ! "$VENV_DIR/bin/python" -c 'import django' >/dev/null 2>&1; then
    echo "Installing Django..."
    "$VENV_DIR/bin/python" -m pip install --upgrade pip
    "$VENV_DIR/bin/python" -m pip install Django
else
    echo "Django is already installed."
fi

echo "Installation completed!"
echo "Docker: $(docker --version)"
echo "Docker Compose: $(docker compose version)"
echo "Python: $(python3 --version)"
echo "Django: $("$VENV_DIR/bin/python" -m django --version)"
