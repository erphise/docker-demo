# =====================================================================
# THD Expo - Demo Docker | 2_comprobar.ps1  (Windows PowerShell)
# Ensayo automático completo (Acto 1 + Acto 2) y limpieza al final.
# Uso: powershell -ExecutionPolicy Bypass -File .\scripts\2_comprobar.ps1
# =====================================================================
$ErrorActionPreference = "Continue"
Set-Location (Split-Path $PSScriptRoot -Parent)
$fallos = 0
function Prueba($nombre, $url, $patron) {
  try {
    $r = (curl.exe -s --max-time 5 $url) -join ""
    if ($r -match $patron) { Write-Host "  OK   $nombre -> $r" -ForegroundColor Green }
    else { Write-Host "  FALLO $nombre -> $r" -ForegroundColor Red; $script:fallos++ }
  } catch { Write-Host "  FALLO $nombre" -ForegroundColor Red; $script:fallos++ }
}

Write-Host "`nAviso: los puertos 8080, 8081 y 8090 deben estar libres." -ForegroundColor Yellow

Write-Host "`n[Acto 1] Contenedor en solitario" -ForegroundColor Cyan
docker rm -f web1 2>$null | Out-Null
docker run -d --name web1 -p 8080:80 thd-expo-web:1.0 | Out-Null
Start-Sleep -Seconds 2
Prueba "web /info" "http://localhost:8080/info" '"servicio":"web"'

Write-Host "`n[Acto 2] Docker Compose + escalado" -ForegroundColor Cyan
docker compose up -d
docker compose up -d --scale backend=3
Start-Sleep -Seconds 3
Prueba "backend via web" "http://localhost:8090/api/" '"servicio":"backend"'
docker compose ps

Write-Host "`nLimpiando el ensayo..." -ForegroundColor Cyan
docker compose down
docker rm -f web1 | Out-Null

if ($fallos -eq 0) { Write-Host "`nTODO CORRECTO: la demo esta lista." -ForegroundColor Green }
else { Write-Host "`nHay $fallos fallo(s). Revisa la seccion 'Errores frecuentes' del README." -ForegroundColor Red }
