# 🚀 n8n + Ollama Deployment

Despliegue completo de **n8n** con **Ollama** (LLMs locales), **PostgreSQL** y **Redis** usando Docker Compose. Configurado para escalabilidad con workers y listo para producción.

## 📋 Tabla de Contenidos

- [Características](#-características)
- [Requisitos](#-requisitos)
- [Instalación Rápida](#-instalación-rápida)
- [Configuración](#️-configuración)
- [Uso con Ollama](#-uso-con-ollama)
- [Activar Workers](#-activar-workers-escalado-horizontal)
- [Backup y Restauración](#-backup-y-restauración)
- [Solución de Problemas](#-solución-de-problemas)
- [Estructura del Proyecto](#-estructura-del-proyecto)

---

## ✨ Características

✅ **n8n** - Plataforma de automatización con interfaz visual  
✅ **Ollama** - Servidor de LLMs locales (Llama, Mistral, CodeLlama, etc.)  
✅ **PostgreSQL** - Base de datos persistente y escalable  
✅ **Redis** - Cola de mensajes para mode worker  
✅ **Health Checks** - Monitoreo automático de servicios  
✅ **Logs Persistentes** - Logs organizados por servicio  
✅ **Backups Automatizados** - Scripts PowerShell incluidos  
✅ **Listo para Workers** - Escalado horizontal preparado  
✅ **Flujos de Ejemplo** - Templates con Ollama preconfigurados  

---

## 🔧 Requisitos

### Software Necesario
- **Docker Desktop** (v20.10+) - [Descargar](https://www.docker.com/products/docker-desktop)
- **Docker Compose** (v2.0+) - Incluido en Docker Desktop
- **PowerShell** 5.1+ - Incluido en Windows
- **Bash** - Recomendado en Linux para usar los scripts `.sh`

### Hardware Recomendado
- **CPU**: 4 cores (mínimo 2)
- **RAM**: 8 GB (mínimo 4 GB)
- **Disco**: 20 GB libres (para Ollama y datos)
- **GPU**: Opcional (acelera Ollama si tienes NVIDIA)

---

## 🚀 Instalación Rápida

### 1. Clonar o Descargar el Proyecto

```powershell
cd n8n-deploy
```

### 2. Configurar Variables de Entorno

El archivo `.env` ya está creado con valores por defecto. **Para producción**, edítalo y cambia:

```env
POSTGRES_PASSWORD=tu_password_segura_postgres
REDIS_PASSWORD=tu_password_segura_redis
N8N_ENCRYPTION_KEY=tu_clave_de_encriptacion_segura_minimo_32_chars
```

> 💡 **Generar clave de encriptación aleatoria:**
> ```powershell
> [Convert]::ToBase64String((1..32 | ForEach-Object { Get-Random -Maximum 256 }))
> ```

### 3. Crear Estructura de Carpetas

```powershell
.\scripts\setup.ps1
```

En Linux:

```bash
bash ./scripts/setup.sh
```

O manualmente:

```powershell
New-Item -ItemType Directory -Force -Path logs\n8n-main, logs\n8n-workers, backups\postgres, backups\n8n-exports, config\flows, config\credentials
New-Item -ItemType File -Force -Path logs\.gitkeep, backups\.gitkeep, config\flows\.gitkeep, config\credentials\.gitkeep
```

### 4. Levantar los Servicios

```powershell
docker-compose up -d
```

En Linux:

```bash
docker compose up -d
```

### 5. Verificar Estado

```powershell
docker-compose ps
```

En Linux:

```bash
docker compose ps
```

Deberías ver todos los servicios en estado `healthy`:

```
NAME            STATUS         PORTS
n8n-main        Up (healthy)   0.0.0.0:5678->5678/tcp
n8n-ollama      Up (healthy)   0.0.0.0:11434->11434/tcp
n8n-postgres    Up (healthy)   
n8n-redis       Up (healthy)
```

### 6. Acceder a n8n

Abre tu navegador en: **http://localhost:5678**

Primera vez:
1. Crea tu cuenta de administrador
2. Configura tu email y nombre
3. ¡Listo para crear flujos! 🎉

---

## 🎯 Uso con Ollama

### 1. Descargar Modelos de IA

Ollama no trae modelos preinstalados. Descarga los que necesites:

```powershell
# Llama 3.2 (ligero, 3B parámetros) - RECOMENDADO PARA EMPEZAR
docker exec n8n-ollama ollama pull llama3.2

# Llama 3.1 8B (equilibrado, mejor calidad)
docker exec n8n-ollama ollama pull llama3.1:8b

# Mistral (rápido y eficiente)
docker exec n8n-ollama ollama pull mistral

# CodeLlama (especializado en código)
docker exec n8n-ollama ollama pull codellama

# Ver modelos descargados
docker exec n8n-ollama ollama list
```

### 2. Configurar Ollama en n8n

**Dentro de n8n:**

1. Ve a **Settings** → **Credentials**
2. Crea nueva credencial tipo **Ollama API**
3. Configura:
   - **Base URL**: `http://ollama:11434`
   - (No requiere autenticación)

### 3. Usar Ollama en Flujos

Importa los flujos de ejemplo en `config/flows/`:
- `01-ollama-healthcheck.json` - Verifica que Ollama funciona
- `02-chat-ollama.json` - Chat básico con IA
- `03-webhook-ollama-api.json` - API REST con IA

O crea un flujo nuevo:

1. **Trigger** → Manual / Webhook
2. **AI** → Ollama Chat Model
3. Selecciona el modelo (ej: `llama3.2`)
4. Configura el prompt
5. **Output** → Set / HTTP Response

### 4. Ejemplo de Prompt Básico

Nodo **Ollama Chat**:
```javascript
{
  "model": "llama3.2",
  "messages": [
    {
      "role": "system",
      "content": "Eres un asistente útil que responde de forma concisa."
    },
    {
      "role": "user",
      "content": "{{ $json.question }}"
    }
  ],
  "options": {
    "temperature": 0.7
  }
}
```

---

## ⚡ Activar Workers (Escalado Horizontal)

Los **workers** permiten que n8n procese múltiples ejecuciones en paralelo, delegando el trabajo a contenedores separados.

### 1. Activar Queue Mode

Edita `.env`:

```env
EXECUTIONS_MODE=queue
```

### 2. Descomentar Worker en docker-compose.yml

Abre `docker-compose.yml` y descomenta la sección `n8n-worker` (líneas 180-230).

### 3. Reiniciar Servicios

```powershell
docker-compose down
docker-compose up -d
```

### 4. Escalar Workers

Para tener múltiples workers procesando en paralelo:

```powershell
docker-compose up -d --scale n8n-worker=3
```

Ahora tendrás 3 workers trabajando simultáneamente.

### 5. Verificar

```powershell
docker-compose ps
```

Deberías ver:
```
n8n-worker-1
n8n-worker-2
n8n-worker-3
```

---

## 💾 Backup y Restauración

### Backup Manual

```powershell
# Backup completo (PostgreSQL + n8n data)
.\scripts\backup.ps1
```

Esto creará:
- `backups/postgres/backup_YYYYMMDD_HHMMSS.sql`
- `backups/n8n-exports/n8n_backup_YYYYMMDD_HHMMSS.tar.gz`

### Backup desde n8n (UI)

1. Ve a **Settings** → **Workflows**
2. Selecciona todos los workflows
3. **Download** → Se descarga un JSON
4. Guárdalo en `backups/n8n-exports/`

### Restaurar Backup

```powershell
.\scripts\restore.ps1 -BackupFile "backups\postgres\backup_20251031_120000.sql"
```

### Backup Automatizado (Tarea Programada)

```powershell
# Crear tarea que ejecuta backup diario a las 2 AM
$action = New-ScheduledTaskAction -Execute "PowerShell.exe" -Argument "-File C:\Users\santi\Documents\Trabajo\mansfeld\n8n-deploy\scripts\backup.ps1"
$trigger = New-ScheduledTaskTrigger -Daily -At 2am
Register-ScheduledTask -Action $action -Trigger $trigger -TaskName "n8n-Backup" -Description "Backup diario de n8n"
```

---

## 🔍 Solución de Problemas

### n8n no inicia

```powershell
# Ver logs
docker-compose logs n8n

# Problemas comunes:
# - PostgreSQL no está listo → espera 30s y verifica
docker-compose logs postgres

# - Encryption key inválida → mínimo 10 caracteres
# - Puerto 5678 ocupado → cambia N8N_PORT en .env
```

### Ollama no descarga modelos

```powershell
# Verificar espacio en disco (Ollama necesita varios GB)
docker exec n8n-ollama df -h

# Ver logs de Ollama
docker-compose logs ollama

# Reintentar descarga
docker exec n8n-ollama ollama pull llama3.2
```

### Error de conexión a Ollama en n8n

- **URL correcta**: `http://ollama:11434` (nombre del servicio Docker)
- **NO uses**: `http://localhost:11434` (no funciona entre contenedores)

### Workers no procesan ejecuciones

```powershell
# 1. Verifica que EXECUTIONS_MODE=queue en .env
# 2. Verifica que n8n-main y workers usen la MISMA N8N_ENCRYPTION_KEY
# 3. Revisa logs
docker-compose logs n8n-worker
```

### Resetear Todo

```powershell
# Detener y eliminar contenedores, volúmenes y networks
docker-compose down -v

# Eliminar logs y backups locales (CUIDADO: datos se pierden)
Remove-Item -Recurse -Force logs\*, data\*

# Volver a levantar desde cero
docker-compose up -d
```

---

## 📁 Estructura del Proyecto

```
n8n-deploy/
├── docker-compose.yml              # Configuración de servicios
├── .env                            # Variables de entorno (SENSIBLE)
├── .env.example                    # Template de configuración
├── .gitignore                      # Archivos ignorados por git
├── README.md                       # Este archivo
│
├── config/                         # Configuraciones
│   ├── flows/                      # Flujos de n8n (JSON)
│   │   ├── 01-ollama-healthcheck.json
│   │   ├── 02-chat-ollama.json
│   │   ├── 03-webhook-ollama-api.json
│   │   └── README.md
│   └── credentials/                # Credenciales exportadas (SENSIBLE)
│
├── scripts/                        # Scripts de automatización
│   ├── setup.ps1                   # Crear estructura de carpetas
│   ├── backup.ps1                  # Backup automatizado
│   ├── restore.ps1                 # Restaurar desde backup
│   └── pull-ollama-models.ps1      # Descargar modelos de IA
│
├── logs/                           # Logs de servicios (gitignored)
│   ├── n8n-main/
│   └── n8n-workers/
│
├── backups/                        # Backups (gitignored)
│   ├── postgres/
│   └── n8n-exports/
│
└── data/                           # Datos persistentes (gitignored)
    ├── postgres/                   # Volumen PostgreSQL
    ├── n8n/                        # Volumen n8n
    ├── redis/                      # Volumen Redis
    └── ollama/                     # Modelos de Ollama
```

---

## 📚 Recursos Adicionales

### Documentación Oficial
- [n8n Docs](https://docs.n8n.io/)
- [Ollama Models](https://ollama.com/library)
- [n8n Community](https://community.n8n.io/)

### Tutoriales Útiles
- [n8n + Ollama: Local AI Workflows](https://docs.n8n.io/integrations/builtin/cluster-nodes/root-nodes/n8n-nodes-langchain.chatollama/)
- [Queue Mode Setup](https://docs.n8n.io/hosting/scaling/queue-mode/)
- [Production Best Practices](https://docs.n8n.io/hosting/installation/docker/)

### Modelos de Ollama Recomendados

| Modelo | Tamaño | Uso | Velocidad |
|--------|--------|-----|-----------|
| llama3.2 | 2 GB | General, chat | ⚡⚡⚡ |
| llama3.1:8b | 4.7 GB | Mejor calidad | ⚡⚡ |
| mistral | 4.1 GB | Equilibrado | ⚡⚡⚡ |
| codellama | 3.8 GB | Código | ⚡⚡ |
| gemma2:2b | 1.6 GB | Ligero | ⚡⚡⚡ |

---

## 🤝 Contribuir

Si encuentras errores o tienes mejoras:

1. Crea un issue describiendo el problema
2. Haz un fork del repositorio
3. Crea una rama con tu feature (`git checkout -b feature/mejora`)
4. Commit tus cambios (`git commit -m 'Add: nueva feature'`)
5. Push a la rama (`git push origin feature/mejora`)
6. Abre un Pull Request

---

## 📝 Licencia

Este proyecto es de código abierto bajo licencia MIT.

---

## 🆘 Soporte

¿Necesitas ayuda?

- 📖 Lee la [documentación de n8n](https://docs.n8n.io/)
- 💬 Únete a la [comunidad de n8n](https://community.n8n.io/)
- 🐛 Reporta bugs en [GitHub Issues](https://github.com/smansfeldg/n8n-deploy/issues)

---

**¡Feliz automatización con n8n + Ollama! 🚀🤖**
