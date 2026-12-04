#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Script para levantar el proyecto Andes Market localmente con Docker Compose

.DESCRIPTION
    Este script levanta toda la aplicación (Base de datos, API y Frontend)
    usando Docker Compose para testing local.

.EXAMPLE
    .\local-start.ps1
#>

Write-Host "🚀 Iniciando Andes Market localmente..." -ForegroundColor Cyan
Write-Host ""

# Verificar que Docker esté corriendo
Write-Host "📋 Verificando Docker..." -ForegroundColor Yellow
try {
    docker ps | Out-Null
    Write-Host "✓ Docker está corriendo" -ForegroundColor Green
} catch {
    Write-Host "✗ Docker no está corriendo. Por favor inicia Docker Desktop." -ForegroundColor Red
    exit 1
}

# Levantar los servicios
Write-Host ""
Write-Host "🐳 Levantando servicios con Docker Compose..." -ForegroundColor Yellow
docker compose up -d

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "✓ Servicios levantados exitosamente!" -ForegroundColor Green
    Write-Host ""
    Write-Host "📊 Estado de los contenedores:" -ForegroundColor Cyan
    docker compose ps
    
    Write-Host ""
    Write-Host "🌐 Accede a la aplicación en:" -ForegroundColor Cyan
    Write-Host "   Frontend:  http://localhost" -ForegroundColor White
    Write-Host "   API:       http://localhost:3000" -ForegroundColor White
    Write-Host "   API Health: http://localhost:3000/api/health" -ForegroundColor White
    Write-Host ""
    Write-Host "📝 Comandos útiles:" -ForegroundColor Cyan
    Write-Host "   Ver logs:           docker compose logs -f" -ForegroundColor White
    Write-Host "   Ver logs API:       docker compose logs -f api" -ForegroundColor White
    Write-Host "   Ver logs Frontend:  docker compose logs -f frontend" -ForegroundColor White
    Write-Host "   Detener servicios:  docker compose down" -ForegroundColor White
    Write-Host "   Reiniciar:          docker compose restart" -ForegroundColor White
    Write-Host ""
} else {
    Write-Host ""
    Write-Host "✗ Error al levantar los servicios" -ForegroundColor Red
    exit 1
}
