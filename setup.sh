#!/usr/bin/env bash
# ============================================================
# Setup script - run inside WSL / Linux
# ============================================================
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "==> Creando entorno virtual..."
python3 -m venv "$PROJECT_DIR/venv"
source "$PROJECT_DIR/venv/bin/activate"

echo "==> Instalando dependencias..."
pip install --upgrade pip
pip install -r "$PROJECT_DIR/requirements.txt"

echo "==> Copiando archivos .service..."
sudo cp "$PROJECT_DIR/items-api.service" /etc/systemd/system/items-api.service
sudo cp "$PROJECT_DIR/ngrok-items-api.service" /etc/systemd/system/ngrok-items-api.service

# Adjust paths in the service files to match the real project location
sudo sed -i "s|/root/items-api|$PROJECT_DIR|g" /etc/systemd/system/items-api.service
sudo sed -i "s|User=root|User=$(whoami)|g" /etc/systemd/system/items-api.service
sudo sed -i "s|User=root|User=$(whoami)|g" /etc/systemd/system/ngrok-items-api.service

sudo systemctl daemon-reload
sudo systemctl enable items-api.service
sudo systemctl start items-api.service

echo "==> Items API corriendo en http://localhost:8000"
echo "==> Documentación: http://localhost:8000/docs"
echo ""
echo "Para activar ngrok:"
echo "  1. ngrok config add-authtoken <TU_TOKEN>"
echo "  2. sudo systemctl enable --now ngrok-items-api.service"
