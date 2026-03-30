#!/usr/bin/env bash
# ============================================================
# Setup n8n con Docker + systemd + ngrok
# ============================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "==> Verificando Docker..."
if ! command -v docker &>/dev/null; then
    echo "Docker no está instalado. Instalando..."
    curl -fsSL https://get.docker.com | sh
    sudo usermod -aG docker "$(whoami)"
    echo "Docker instalado. Cierre e inicie sesión para que los permisos de grupo surtan efecto."
fi

echo "==> Copiando archivos .service..."
sudo cp "$SCRIPT_DIR/n8n.service" /etc/systemd/system/n8n.service
sudo cp "$SCRIPT_DIR/ngrok-n8n.service" /etc/systemd/system/ngrok-n8n.service

sudo sed -i "s|/root/items-api/n8n|$SCRIPT_DIR|g" /etc/systemd/system/n8n.service
sudo sed -i "s|User=root|User=$(whoami)|g" /etc/systemd/system/n8n.service
sudo sed -i "s|User=root|User=$(whoami)|g" /etc/systemd/system/ngrok-n8n.service

sudo systemctl daemon-reload
sudo systemctl enable n8n.service
sudo systemctl start n8n.service

echo "==> n8n corriendo en http://localhost:5678"
echo ""
echo "Para activar ngrok para n8n:"
echo "  1. ngrok config add-authtoken <TU_TOKEN>   (si no lo has hecho)"
echo "  2. sudo systemctl enable --now ngrok-n8n.service"
