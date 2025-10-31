# ============================================
# Ollama Models Downloader
# ============================================
# Descarga modelos de IA para Ollama

$ErrorActionPreference = "Stop"

Write-Host "🤖 Descargador de Modelos de Ollama" -ForegroundColor Cyan
Write-Host "====================================`n" -ForegroundColor Cyan

# Verificar que Ollama esté corriendo
try {
    $ollamaRunning = docker ps --filter "name=n8n-ollama" --filter "status=running" --format "{{.Names}}"
    if (-not $ollamaRunning) {
        Write-Host "❌ Error: Contenedor n8n-ollama no está corriendo" -ForegroundColor Red
        Write-Host "   Ejecuta: docker-compose up -d ollama" -ForegroundColor Yellow
        exit 1
    }
} catch {
    Write-Host "❌ Error: Docker no está corriendo" -ForegroundColor Red
    exit 1
}

# Modelos disponibles
$models = @{
    "1" = @{ Name = "llama3.2"; Size = "~2 GB"; Description = "Ligero y rápido (RECOMENDADO)" }
    "2" = @{ Name = "llama3.1:8b"; Size = "~4.7 GB"; Description = "Mejor calidad de respuesta" }
    "3" = @{ Name = "mistral"; Size = "~4.1 GB"; Description = "Equilibrado y eficiente" }
    "4" = @{ Name = "codellama"; Size = "~3.8 GB"; Description = "Especializado en código" }
    "5" = @{ Name = "gemma2:2b"; Size = "~1.6 GB"; Description = "Muy ligero, para testing" }
    "6" = @{ Name = "llama3.1:70b"; Size = "~40 GB"; Description = "Máxima calidad (GPU requerida)" }
}

Write-Host "Modelos disponibles:`n" -ForegroundColor Yellow

foreach ($key in $models.Keys | Sort-Object) {
    $model = $models[$key]
    Write-Host "  $key. $($model.Name) - $($model.Size)" -ForegroundColor Cyan
    Write-Host "     $($model.Description)" -ForegroundColor Gray
    Write-Host ""
}

Write-Host "Ingresa los números de los modelos a descargar (separados por coma)" -ForegroundColor Yellow
Write-Host "Ejemplo: 1,3  (para descargar llama3.2 y mistral)" -ForegroundColor Gray
Write-Host ""

$selection = Read-Host "Tu selección"

if ([string]::IsNullOrWhiteSpace($selection)) {
    Write-Host "❌ No se seleccionó ningún modelo" -ForegroundColor Red
    exit 0
}

# Procesar selección
$selectedNumbers = $selection -split ',' | ForEach-Object { $_.Trim() }

foreach ($num in $selectedNumbers) {
    if ($models.ContainsKey($num)) {
        $model = $models[$num]
        Write-Host "`n📥 Descargando $($model.Name)..." -ForegroundColor Cyan
        Write-Host "   Tamaño estimado: $($model.Size)" -ForegroundColor Gray
        Write-Host "   (Esto puede tomar varios minutos...)`n" -ForegroundColor Yellow
        
        try {
            docker exec n8n-ollama ollama pull $model.Name
            Write-Host "`n✓ $($model.Name) descargado correctamente!" -ForegroundColor Green
        } catch {
            Write-Host "`n❌ Error al descargar $($model.Name): $_" -ForegroundColor Red
        }
    } else {
        Write-Host "`n⚠️  Número inválido: $num (ignorado)" -ForegroundColor Yellow
    }
}

# Mostrar modelos instalados
Write-Host "`n📋 Modelos instalados actualmente:" -ForegroundColor Cyan
docker exec n8n-ollama ollama list

Write-Host "`n✅ Proceso completado!" -ForegroundColor Green
Write-Host "`n💡 Para usar estos modelos en n8n:" -ForegroundColor Yellow
Write-Host "   1. Ve a Settings → Credentials" -ForegroundColor Gray
Write-Host "   2. Crea credencial 'Ollama API'" -ForegroundColor Gray
Write-Host "   3. URL: http://ollama:11434" -ForegroundColor Gray
Write-Host "   4. Usa el modelo en nodos de AI/LangChain`n" -ForegroundColor Gray
