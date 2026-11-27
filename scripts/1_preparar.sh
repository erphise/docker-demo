#!/usr/bin/env bash
# THD Expo - Demo Docker | 1_preparar.sh (Linux / macOS / WSL)
# Ejecutar la víspera y 30 min antes, CON Internet. No borra nada.
# Uso (desde Docker_Demo):  bash scripts/1_preparar.sh
set -euo pipefail
cd "$(dirname "$0")/.."

echo "[1/5] Comprobando Docker..."
docker version --format 'Cliente {{.Client.Version}} | Motor {{.Server.Version}}'
docker compose version

echo "[2/5] Descargando nginx:stable-alpine..."
docker pull nginx:stable-alpine

echo "[3/5] Construyendo thd-expo-web:1.0..."
docker build -t thd-expo-web:1.0 ./web

echo "[4/5] Validando compose.yaml..."
docker compose config -q && echo "compose.yaml correcto"

echo "[5/5] Guardando copia offline..."
docker save -o offline/thd-expo-imagenes.tar nginx:stable-alpine thd-expo-web:1.0
ls -lh offline/thd-expo-imagenes.tar

echo "Listo. Ejecuta ahora: bash scripts/2_comprobar.sh"
