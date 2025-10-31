# ============================================
# n8n Backup Script
# ============================================
# Realiza backup completo de PostgreSQL y datos de n8n

param(
    [string]$BackupDir = "backups"
)

$ErrorActionPreference = "Stop"
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"

Write-Host "🔄 Iniciando backup de n8n..." -ForegroundColor Cyan

# Verificar que Docker esté corriendo
try {
    docker ps | Out-Null
} catch {
    Write-Host "❌ Error: Docker no está corriendo" -ForegroundColor Red
    exit 1
}

# Crear directorios de backup si no existen
New-Item -ItemType Directory -Force -Path "$BackupDir\postgres" | Out-Null
New-Item -ItemType Directory -Force -Path "$BackupDir\n8n-exports" | Out-Null

# ============================================
# 1. Backup de PostgreSQL
# ============================================
Write-Host "`n📦 Realizando backup de PostgreSQL..." -ForegroundColor Yellow

$postgresBackup = "$BackupDir\postgres\backup_$timestamp.sql"

try {
    docker exec n8n-postgres pg_dump -U n8n -d n8n > $postgresBackup
    
    if (Test-Path $postgresBackup) {
        $size = (Get-Item $postgresBackup).Length / 1KB
        Write-Host "✓ Backup PostgreSQL creado: $postgresBackup ($([math]::Round($size, 2)) KB)" -ForegroundColor Green
    }
} catch {
    Write-Host "❌ Error al hacer backup de PostgreSQL: $_" -ForegroundColor Red
    exit 1
}

# ============================================
# 2. Backup de volumen n8n_data
# ============================================
Write-Host "`n📦 Realizando backup de datos de n8n..." -ForegroundColor Yellow

$n8nBackup = "$BackupDir\n8n-exports\n8n_backup_$timestamp.tar.gz"

try {
    # Crear backup del volumen usando un contenedor temporal
    docker run --rm `
        -v n8n-data:/data `
        -v ${PWD}/${BackupDir}/n8n-exports:/backup `
        alpine tar czf /backup/n8n_backup_$timestamp.tar.gz -C /data .
    
    if (Test-Path $n8nBackup) {
        $size = (Get-Item $n8nBackup).Length / 1MB
        Write-Host "✓ Backup n8n data creado: $n8nBackup ($([math]::Round($size, 2)) MB)" -ForegroundColor Green
    }
} catch {
    Write-Host "❌ Error al hacer backup de n8n data: $_" -ForegroundColor Red
    exit 1
}

# ============================================
# 3. Resumen
# ============================================
Write-Host "`n✅ Backup completado exitosamente!" -ForegroundColor Green
Write-Host "`n📊 Archivos creados:" -ForegroundColor Cyan
Write-Host "  • PostgreSQL: $postgresBackup"
Write-Host "  • n8n Data:   $n8nBackup"

# ============================================
# 4. Limpieza de backups antiguos (opcional)
# ============================================
Write-Host "`n🧹 Limpiando backups antiguos (más de 30 días)..." -ForegroundColor Yellow

$oldBackups = Get-ChildItem -Path "$BackupDir\postgres", "$BackupDir\n8n-exports" -Recurse -File | 
    Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-30) }

if ($oldBackups) {
    $oldBackups | ForEach-Object {
        Remove-Item $_.FullName -Force
        Write-Host "  • Eliminado: $($_.Name)" -ForegroundColor Gray
    }
} else {
    Write-Host "  • No hay backups antiguos para eliminar" -ForegroundColor Gray
}

Write-Host "`n🎉 Proceso finalizado!" -ForegroundColor Green
