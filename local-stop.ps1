#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Script para detener el proyecto Andes Market local

.DESCRIPTION
    Detiene todos los servicios levantados con Docker Compose

.PARAMETER RemoveVolumes
    Si se especifica, también elimina los volúmenes (borra la base de datos)

.EXAMPLE
    .\local-stop.ps1
    
.EXAMPLE
    .\local-stop.ps1 -RemoveVolumes
#>

param(
    [switch]$RemoveVolumes
)

Write-Host "🛑 Deteniendo Andes Market..." -ForegroundColor Cyan
Write-Host ""

if ($RemoveVolumes) {
    Write-Host "⚠️  Deteniendo servicios y eliminando volúmenes (se perderán los datos)..." -ForegroundColor Yellow
    docker compose down -v
} else {
    Write-Host "🐳 Deteniendo servicios (los datos se mantendrán)..." -ForegroundColor Yellow
    docker compose down
}

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "✓ Servicios detenidos exitosamente!" -ForegroundColor Green
    Write-Host ""
    
    if ($RemoveVolumes) {
        Write-Host "🗑️  Volúmenes eliminados (base de datos limpia)" -ForegroundColor Yellow
    } else {
        Write-Host "💾 Datos preservados. Usa './local-start.ps1' para volver a iniciar." -ForegroundColor Green
    }
    Write-Host ""
} else {
    Write-Host ""
    Write-Host "✗ Error al detener los servicios" -ForegroundColor Red
    exit 1
}
