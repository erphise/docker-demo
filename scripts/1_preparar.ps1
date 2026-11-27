# =====================================================================
# THD Expo - Demo Docker | 1_preparar.ps1  (Windows PowerShell)
# Ejecutar LA VÍSPERA y otra vez 30 min antes de la feria, CON Internet.
# Uso (desde la carpeta Docker_Demo):  powershell -ExecutionPolicy Bypass -File .\scripts\1_preparar.ps1
# No borra nada: solo descarga, construye y guarda una copia offline.
# =====================================================================
$ErrorActionPreference = "Continue"
function Comprobar($paso) { if ($LASTEXITCODE -ne 0) { Write-Host "ERROR en: $paso (codigo $LASTEXITCODE). Revisa el README > Errores frecuentes." -ForegroundColor Red; exit 1 } }
Set-Location (Split-Path $PSScriptRoot -Parent)

Write-Host "`n[1/5] Comprobando que Docker responde..." -ForegroundColor Cyan
docker version --format "Cliente {{.Client.Version}} | Motor {{.Server.Version}}"
docker compose version
Comprobar "Docker no responde: abre Docker Desktop y espera a que diga Engine running"

Write-Host "`n[2/5] Descargando la imagen base oficial (nginx:stable-alpine)..." -ForegroundColor Cyan
docker pull nginx:stable-alpine
Comprobar "descarga de nginx:stable-alpine (hay Internet?)"

Write-Host "`n[3/5] Construyendo la imagen de la demo (thd-expo-web:1.0)..." -ForegroundColor Cyan
docker build -t thd-expo-web:1.0 ./web
Comprobar "construccion de la imagen"

Write-Host "`n[4/5] Validando compose.yaml..." -ForegroundColor Cyan
docker compose config -q
Comprobar "validacion de compose.yaml"
Write-Host "compose.yaml correcto"

Write-Host "`n[5/5] Guardando copia offline de las imagenes (plan B sin Internet)..." -ForegroundColor Cyan
docker save -o .\offline\thd-expo-imagenes.tar nginx:stable-alpine thd-expo-web:1.0
Comprobar "docker save"
Get-Item .\offline\thd-expo-imagenes.tar | Select-Object Name, @{n="MB";e={[math]::Round($_.Length/1MB,1)}}

Write-Host "`nListo. Ejecuta ahora .\scripts\2_comprobar.ps1" -ForegroundColor Green
