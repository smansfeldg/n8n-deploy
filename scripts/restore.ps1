# ============================================
# n8n Restore Script
# ============================================
# Restaura backup de PostgreSQL

param(
    [Parameter(Mandatory=$true)]
    [string]$BackupFile
)

$ErrorActionPreference = "Stop"

Write-Host "🔄 Iniciando restauración de n8n..." -ForegroundColor Cyan

# Verificar que el archivo de backup existe
if (-not (Test-Path $BackupFile)) {
    Write-Host "❌ Error: Archivo de backup no encontrado: $BackupFile" -ForegroundColor Red
    exit 1
}

# Verificar que Docker esté corriendo
try {
    docker ps | Out-Null
} catch {
    Write-Host "❌ Error: Docker no está corriendo" -ForegroundColor Red
    exit 1
}

# Verificar que el contenedor de PostgreSQL esté corriendo
$postgresRunning = docker ps --filter "name=n8n-postgres" --filter "status=running" --format "{{.Names}}"
if (-not $postgresRunning) {
    Write-Host "❌ Error: Contenedor n8n-postgres no está corriendo" -ForegroundColor Red
    Write-Host "   Ejecuta: docker-compose up -d postgres" -ForegroundColor Yellow
    exit 1
}

# ============================================
# Confirmación
# ============================================
Write-Host "`n⚠️  ADVERTENCIA: Esta operación sobrescribirá la base de datos actual" -ForegroundColor Yellow
Write-Host "Archivo de backup: $BackupFile" -ForegroundColor Cyan
$confirmation = Read-Host "¿Continuar? (s/n)"

if ($confirmation -ne 's' -and $confirmation -ne 'S') {
    Write-Host "❌ Operación cancelada por el usuario" -ForegroundColor Red
    exit 0
}

# ============================================
# Detener n8n temporalmente
# ============================================
Write-Host "`n⏸️  Deteniendo n8n..." -ForegroundColor Yellow
docker-compose stop n8n n8n-worker 2>$null

# ============================================
# Restaurar PostgreSQL
# ============================================
Write-Host "`n📥 Restaurando base de datos PostgreSQL..." -ForegroundColor Yellow

try {
    # Eliminar conexiones activas
    docker exec n8n-postgres psql -U n8n -d postgres -c "SELECT pg_terminate_backend(pg_stat_activity.pid) FROM pg_stat_activity WHERE pg_stat_activity.datname = 'n8n' AND pid <> pg_backend_pid();" 2>$null
    
    # Eliminar base de datos actual
    docker exec n8n-postgres psql -U n8n -d postgres -c "DROP DATABASE IF EXISTS n8n;" 2>$null
    
    # Crear base de datos nueva
    docker exec n8n-postgres psql -U n8n -d postgres -c "CREATE DATABASE n8n;" 2>$null
    
    # Restaurar desde backup
    Get-Content $BackupFile | docker exec -i n8n-postgres psql -U n8n -d n8n
    
    Write-Host "✓ Base de datos restaurada correctamente" -ForegroundColor Green
    
} catch {
    Write-Host "❌ Error al restaurar PostgreSQL: $_" -ForegroundColor Red
    Write-Host "`n🔄 Reiniciando servicios..." -ForegroundColor Yellow
    docker-compose up -d
    exit 1
}

# ============================================
# Reiniciar n8n
# ============================================
Write-Host "`n🔄 Reiniciando n8n..." -ForegroundColor Yellow
docker-compose up -d

# Esperar a que n8n esté listo
Write-Host "⏳ Esperando a que n8n esté listo..." -ForegroundColor Yellow
Start-Sleep -Seconds 10

# Verificar estado
$n8nStatus = docker ps --filter "name=n8n-main" --filter "status=running" --format "{{.Names}}"
if ($n8nStatus) {
    Write-Host "`n✅ Restauración completada exitosamente!" -ForegroundColor Green
    Write-Host "🌐 n8n disponible en: http://localhost:5678" -ForegroundColor Cyan
} else {
    Write-Host "`n⚠️  n8n no está corriendo. Verifica los logs:" -ForegroundColor Yellow
    Write-Host "   docker-compose logs n8n" -ForegroundColor Gray
}
