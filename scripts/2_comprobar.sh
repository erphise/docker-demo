#!/usr/bin/env bash
# THD Expo - Demo Docker | 2_comprobar.sh (Linux / macOS / WSL)
# Ensayo automático (Acto 1 + Acto 2) con limpieza al final.
set -uo pipefail
cd "$(dirname "$0")/.."
fallos=0
prueba() {  # nombre url patron
  r=$(curl -s --max-time 5 "$2")
  if grep -q "$3" <<<"$r"; then echo "  OK    $1 -> $r"; else echo "  FALLO $1 -> $r"; fallos=$((fallos+1)); fi
}

echo "Aviso: los puertos 8080, 8081 y 8090 deben estar libres."
echo "[Acto 1] Contenedor en solitario"
docker rm -f web1 >/dev/null 2>&1
docker run -d --name web1 -p 8080:80 thd-expo-web:1.0 >/dev/null
sleep 2
prueba "web /info" "http://localhost:8080/info" '"servicio":"web"'

echo "[Acto 2] Docker Compose + escalado"
docker compose up -d
docker compose up -d --scale backend=3
sleep 3
prueba "backend via web" "http://localhost:8090/api/" '"servicio":"backend"'
docker compose ps

echo "Limpiando el ensayo..."
docker compose down
docker rm -f web1 >/dev/null

if [ "$fallos" -eq 0 ]; then echo "TODO CORRECTO: la demo está lista."; else echo "Hay $fallos fallo(s). Revisa 'Errores frecuentes' en el README."; exit 1; fi
