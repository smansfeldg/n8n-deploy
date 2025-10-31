# 📁 Flujos de Ejemplo para n8n + Ollama

Esta carpeta contiene flujos preconfigurados listos para importar en n8n.

## 🚀 Cómo Importar Flujos

### Opción 1: Desde la UI de n8n

1. Abre n8n en http://localhost:5678
2. Ve a **Workflows** (menú lateral izquierdo)
3. Click en **Add workflow** → **Import from File**
4. Selecciona el archivo `.json` que quieras importar
5. Click en **Save** para guardar el workflow

### Opción 2: Desde la carpeta compartida

Los flujos en esta carpeta están disponibles como solo lectura en el contenedor de n8n:
```
/home/node/.n8n/workflows/
```

## 📝 Flujos Disponibles

### 1. `01-ollama-healthcheck.json`

**Descripción**: Verifica que Ollama esté funcionando y lista los modelos instalados.

**Cómo usar**:
1. Importa el flujo
2. Click en "Test workflow"
3. Deberías ver la lista de modelos instalados

**Respuesta esperada**:
```json
{
  "status": "OK",
  "models_count": 1,
  "models": "llama3.2"
}
```

---

### 2. `02-chat-ollama.json`

**Descripción**: Chat básico con Ollama usando una pregunta predefinida.

**Cómo usar**:
1. Importa el flujo
2. (Opcional) Modifica la pregunta en el nodo "Set Question"
3. Click en "Test workflow"
4. Espera la respuesta de la IA (puede tomar 5-30 segundos)

**Ejemplo de salida**:
```json
{
  "question": "¿Cuál es la capital de Chile?",
  "answer": "La capital de Chile es Santiago...",
  "model": "llama3.2",
  "tokens_generated": 45
}
```

**Personalización**:
- Cambia el modelo editando `"model": "llama3.2"` en el nodo "Ask Ollama"
- Ajusta la temperatura (creatividad) entre 0.0 (preciso) y 1.0 (creativo)

---

### 3. `03-webhook-ollama-api.json`

**Descripción**: API REST que recibe preguntas vía POST y responde usando Ollama.

**Cómo usar**:
1. Importa el flujo
2. **Actívalo** (toggle en la esquina superior derecha)
3. Copia la URL del webhook (ej: `http://localhost:5678/webhook/ai-chat`)

**Ejemplo de petición**:

```powershell
# PowerShell
$body = @{
    question = "Explícame qué es Docker en 50 palabras"
    model = "llama3.2"
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:5678/webhook/ai-chat" -Method POST -Body $body -ContentType "application/json"
```

```bash
# cURL (bash/Linux/Mac)
curl -X POST http://localhost:5678/webhook/ai-chat \
  -H "Content-Type: application/json" \
  -d '{
    "question": "Explícame qué es Docker en 50 palabras",
    "model": "llama3.2"
  }'
```

**Respuesta**:
```json
{
  "success": true,
  "question": "Explícame qué es Docker en 50 palabras",
  "answer": "Docker es una plataforma de contenedores...",
  "model": "llama3.2",
  "tokens": 52,
  "timestamp": "2025-10-31T12:34:56.789Z"
}
```

**Parámetros del POST**:
- `question` (requerido): La pregunta o prompt para la IA
- `model` (opcional): Modelo a usar (default: `llama3.2`)

**Modelos soportados**:
- `llama3.2` (ligero, rápido)
- `llama3.1:8b` (mejor calidad)
- `mistral` (equilibrado)
- `codellama` (para código)

---

## 🔧 Configuración de Credenciales

Algunos flujos avanzados pueden requerir configurar credenciales de Ollama:

1. Ve a **Settings** → **Credentials**
2. Click en **Add Credential**
3. Busca **"Ollama"** o **"HTTP Request"**
4. Configura:
   - **Base URL**: `http://ollama:11434`
   - **Authentication**: None (Ollama local no requiere auth)

## 💡 Tips

### Mejorar Rendimiento
- Usa modelos más pequeños (`llama3.2`, `gemma2:2b`) para respuestas rápidas
- Reduce la longitud máxima de respuesta si solo necesitas respuestas cortas
- Ajusta `temperature` a 0.3-0.5 para respuestas más consistentes

### Troubleshooting
- **Error de conexión**: Verifica que Ollama esté corriendo con `docker-compose ps`
- **Modelo no encontrado**: Descarga el modelo con `docker exec n8n-ollama ollama pull llama3.2`
- **Respuesta lenta**: Es normal la primera vez (carga el modelo), luego será más rápido

### Próximos Pasos
- Combina con nodos de Email para responder emails automáticamente
- Usa con Google Sheets para procesar datos con IA
- Crea chatbots con Telegram o Slack
- Genera contenido para redes sociales

---

## 📚 Recursos

- [n8n Documentation](https://docs.n8n.io/)
- [Ollama Models Library](https://ollama.com/library)
- [n8n Community Templates](https://n8n.io/workflows)
- [LangChain + n8n](https://docs.n8n.io/integrations/builtin/cluster-nodes/root-nodes/n8n-nodes-langchain.chatollama/)

---

**¿Creaste un flujo útil?** Compártelo con la comunidad o agrégalo a esta carpeta para futuras referencias 🚀
