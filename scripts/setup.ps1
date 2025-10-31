# ============================================
# n8n Setup Script
# ============================================
# Crea la estructura de carpetas necesaria

Write-Host "🚀 Creando estructura de carpetas para n8n..." -ForegroundColor Cyan

$folders = @(
    "logs\n8n-main",
    "logs\n8n-workers",
    "backups\postgres",
    "backups\n8n-exports",
    "config\flows",
    "config\credentials"
)

foreach ($folder in $folders) {
    New-Item -ItemType Directory -Force -Path $folder | Out-Null
    Write-Host "✓ Creada: $folder" -ForegroundColor Green
}

# Crear archivos .gitkeep
$gitkeepFiles = @(
    "logs\.gitkeep",
    "backups\.gitkeep",
    "config\credentials\.gitkeep"
)

foreach ($file in $gitkeepFiles) {
    New-Item -ItemType File -Force -Path $file | Out-Null
}

Write-Host "`n✅ Estructura de carpetas creada correctamente!" -ForegroundColor Green
Write-Host "`n📝 Siguiente paso: ejecuta 'docker-compose up -d'" -ForegroundColor Yellow
