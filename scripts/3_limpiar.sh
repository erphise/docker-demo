#!/usr/bin/env bash
# THD Expo - Demo Docker | 3_limpiar.sh (Linux / macOS / WSL)
# Elimina SOLO los recursos de la demo (no usa "prune").
# Uso: bash scripts/3_limpiar.sh            -> contenedores, red y volumen de la demo
#      bash scripts/3_limpiar.sh --imagenes -> además borra thd-expo-web:1.0
cd "$(dirname "$0")/.."
docker compose down          2>/dev/null
docker rm -f web1 web2       2>/dev/null
docker volume rm datos-demo  2>/dev/null
if [ "${1:-}" = "--imagenes" ]; then
  docker image rm thd-expo-web:1.0 2>/dev/null && echo "Imagen thd-expo-web:1.0 eliminada (nginx:stable-alpine se conserva)."
fi
echo "Limpieza de la demo terminada."
docker ps -a --filter "name=web" --filter "name=thd-expo"
