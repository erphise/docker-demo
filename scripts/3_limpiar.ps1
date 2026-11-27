# =====================================================================
# THD Expo - Demo Docker | 3_limpiar.ps1  (Windows PowerShell)
# Elimina SOLO los recursos creados por la demo. No toca otros
# contenedores, imágenes ni volúmenes del equipo (no usa "prune").
# Uso: powershell -ExecutionPolicy Bypass -File .\scripts\3_limpiar.ps1
#      Añade -BorrarImagenes para quitar también thd-expo-web:1.0
# =====================================================================
param([switch]$BorrarImagenes)
Set-Location (Split-Path $PSScriptRoot -Parent)

docker compose down                      2>$null
docker rm -f web1 web2                   2>$null
docker volume rm datos-demo              2>$null

if ($BorrarImagenes) {
  docker image rm thd-expo-web:1.0       2>$null
  Write-Host "Imagen thd-expo-web:1.0 eliminada (nginx:stable-alpine se conserva)."
}
Write-Host "Limpieza de la demo terminada." -ForegroundColor Green
docker ps -a --filter "name=web" --filter "name=thd-expo"
