# ⚡ Inicio Rápido - n8n + Ollama en 5 Minutos

Guía express para tener n8n con Ollama funcionando en menos de 5 minutos.

## 📋 Pre-requisitos

- ✅ Docker Desktop instalado y corriendo
- ✅ PowerShell abierto
- ✅ 8 GB RAM disponible
- ✅ 10 GB espacio en disco

---

## 🚀 Paso a Paso

### 1️⃣ Navega al directorio del proyecto

```powershell
cd C:\Users\santi\Documents\Trabajo\mansfeld\n8n-deploy
```

### 2️⃣ Levanta los servicios

```powershell
docker-compose up -d
```

**Tiempo estimado**: 2-3 minutos (descarga de imágenes la primera vez)

### 3️⃣ Verifica que todo esté corriendo

```powershell
docker-compose ps
```

**Esperado**: Todos los servicios en estado `Up (healthy)`

```
NAME            STATUS         PORTS
n8n-main        Up (healthy)   0.0.0.0:5678->5678/tcp
n8n-ollama      Up (healthy)   0.0.0.0:11434->11434/tcp
n8n-postgres    Up (healthy)   
n8n-redis       Up (healthy)
```

### 4️⃣ Accede a n8n

Abre tu navegador: **http://localhost:5678**

**Primera vez**:
1. Crea tu cuenta de administrador
2. Email: tu email
3. Password: elige una contraseña segura
4. ¡Listo! Ya estás en n8n 🎉

### 5️⃣ Descarga un modelo de IA

```powershell
# Recomendado para empezar (ligero y rápido)
docker exec n8n-ollama ollama pull llama3.2
```

**Tiempo estimado**: 1-2 minutos (~2 GB)

**Alternativa con script interactivo**:
```powershell
.\scripts\pull-ollama-models.ps1
```

---

## ✅ Verificación Rápida

### Test 1: Ollama está funcionando

```powershell
docker exec n8n-ollama ollama list
```

**Esperado**: Deberías ver `llama3.2` en la lista

### Test 2: n8n puede acceder a Ollama

1. En n8n, crea un nuevo workflow
2. Agrega nodo **Manual Trigger**
3. Agrega nodo **HTTP Request**:
   - URL: `http://ollama:11434/api/tags`
   - Method: GET
4. Click en **Test workflow**
5. Deberías ver la lista de modelos en JSON

---

## 🎯 Primeros Pasos

### Opción A: Importar flujos de ejemplo

1. En n8n, ve a **Workflows**
2. Click **Import from File**
3. Selecciona: `config/flows/01-ollama-healthcheck.json`
4. Click **Save**
5. Click **Test workflow**

**Resultado**: Verás el estado de Ollama y modelos instalados

### Opción B: Crear tu primer flujo con IA

1. Nuevo workflow
2. Agrega nodos:
   - **Manual Trigger**
   - **HTTP Request** (configurar para Ollama)
   - **Set** (formatear respuesta)
3. Pruébalo y guárdalo

**Ver guía completa**: `config/flows/README.md`

---

## 🔥 Prueba Rápida con API

Una vez que tengas el flujo `03-webhook-ollama-api.json` importado y **activado**:

```powershell
$body = @{
    question = "¿Qué es n8n en una frase?"
    model = "llama3.2"
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:5678/webhook/ai-chat" -Method POST -Body $body -ContentType "application/json"
```

**Respuesta esperada** (en ~5-10 segundos):
```json
{
  "success": true,
  "question": "¿Qué es n8n en una frase?",
  "answer": "n8n es una plataforma de automatización...",
  "model": "llama3.2",
  "tokens": 25,
  "timestamp": "2025-10-31T..."
}
```

---

## 🛠️ Comandos Útiles

### Ver logs en tiempo real
```powershell
# Todos los servicios
docker-compose logs -f

# Solo n8n
docker-compose logs -f n8n

# Solo Ollama
docker-compose logs -f ollama
```

### Reiniciar servicios
```powershell
docker-compose restart
```

### Detener todo
```powershell
docker-compose down
```

### Volver a levantar
```powershell
docker-compose up -d
```

### Backup rápido
```powershell
.\scripts\backup.ps1
```

---

## ❓ Solución de Problemas Rápidos

### n8n no carga
```powershell
# Ver logs de error
docker-compose logs n8n

# Reiniciar
docker-compose restart n8n
```

### Ollama no responde
```powershell
# Verificar que esté corriendo
docker ps | Select-String ollama

# Ver logs
docker-compose logs ollama

# Reiniciar
docker-compose restart ollama
```

### "Modelo no encontrado"
```powershell
# Listar modelos instalados
docker exec n8n-ollama ollama list

# Descargar el modelo faltante
docker exec n8n-ollama ollama pull llama3.2
```

### Puerto 5678 ya en uso
Edita `.env` y cambia:
```env
N8N_PORT=5679
```
Luego:
```powershell
docker-compose down
docker-compose up -d
```

---

## 📚 Próximos Pasos

1. ✅ **Lee el README completo**: `README.md`
2. 🔧 **Explora los flujos de ejemplo**: `config/flows/`
3. 🎓 **Aprende n8n**: https://docs.n8n.io/
4. 🤖 **Experimenta con modelos**: https://ollama.com/library
5. 🚀 **Activa workers** cuando necesites escalar (ver README)

---

## 🎉 ¡Felicitaciones!

Ya tienes un entorno completo de **n8n + Ollama** funcionando localmente.

**Ahora puedes**:
- ✨ Crear automatizaciones con IA
- 🤖 Construir chatbots inteligentes
- 📧 Procesar emails con IA
- 🔗 Integrar APIs con LLMs locales
- 📊 Analizar datos con AI

**Sin límites de API, sin costos de OpenAI, 100% local y privado** 🔒

---

**¿Necesitas ayuda?** Consulta el `README.md` principal o la documentación oficial de n8n.
