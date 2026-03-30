# Items API + n8n — Despliegue con systemd y ngrok

API REST creada con **FastAPI** y **SQLite** que permite leer y escribir ítems, expuesta públicamente con **ngrok** y complementada con **n8n** como servicio adicional de automatización vía **Docker**.

---

## Tecnologías utilizadas

| Tecnología | Uso |
|------------|-----|
| **Python 3.12** | Lenguaje principal |
| **FastAPI** | Framework para la API REST |
| **SQLite** | Base de datos |
| **Pydantic** | Validación de datos (BaseModel) |
| **Uvicorn** | Servidor ASGI |
| **ngrok** | Túnel público para exponer la API |
| **n8n** | Plataforma de automatización de flujos |
| **Docker** | Contenedorización de n8n |
| **systemd** | Gestión de servicios en Linux |
| **WSL** | Entorno Linux sobre Windows |

---

## Estructura del proyecto

```
items-api/
├── main.py                  # Aplicación FastAPI (endpoints POST y GET)
├── database.py              # Conexión y creación de la BD SQLite
├── schemas.py               # Modelos Pydantic (request/response)
├── requirements.txt         # Dependencias Python
├── setup.sh                 # Script de instalación automática
├── items-api.service        # Servicio systemd para la API
├── ngrok-items-api.service  # Servicio systemd para ngrok
├── evidencias/              # Capturas de pantalla como evidencia
└── n8n/
    ├── docker-compose.yml   # Docker Compose para n8n
    ├── n8n.service          # Servicio systemd para n8n
    ├── ngrok-n8n.service    # Servicio systemd para ngrok → n8n
    └── items-api-workflow.json  # Workflow de ejemplo para n8n
```

---

## Parte 1 — API REST (FastAPI + SQLite)

### Base de datos

Se utiliza **SQLite** con una sola tabla `items`:

| Columna      | Tipo    | Descripción                       |
|--------------|---------|-----------------------------------|
| `id`         | INTEGER | Clave primaria autoincremental    |
| `name`       | TEXT    | Nombre del ítem                   |
| `price`      | REAL    | Precio (debe ser mayor que 0)     |
| `created_at` | TEXT    | Fecha de creación (auto-generada) |

### Endpoints

| Método | Ruta     | Descripción                             |
|--------|----------|-----------------------------------------|
| POST   | `/items` | Agrega uno o más ítems a la tabla       |
| GET    | `/items` | Lee los ítems (con paginación opcional) |

### Modelos Pydantic (BaseModel)

Cada endpoint cuenta con su propia clase de validación que hereda de `BaseModel`:

- **Request**: `ItemCreate` (valida nombre y precio), `ItemCreateRequest` (envuelve una lista de ítems)
- **Response**: `ItemResponse` (un ítem), `ItemListResponse` (lista de ítems), `ItemCreateResponse` (confirmación de inserción)

### Evidencia — Respuesta GET /items vía ngrok

![GET /items response](evidencias/api-items-response.png)

### Evidencia — Documentación Swagger (auto-generada)

![Swagger UI](evidencias/swagger-docs.png)

### Evidencia — Endpoint POST /items en Swagger

![POST endpoint](evidencias/swagger-post-endpoint.png)

---

## Parte 2 — Archivo .service (systemd)

El archivo `items-api.service` permite que la API se inicie automáticamente al arrancar el sistema operativo:

```ini
[Unit]
Description=Items API - FastAPI + SQLite
After=network.target

[Service]
Type=simple
ExecStart=/path/to/venv/bin/uvicorn main:app --host 0.0.0.0 --port 8000
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

Se instala con:

```bash
sudo cp items-api.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now items-api.service
```

---

## Parte 3 — ngrok (túnel público)

**ngrok** crea túneles seguros desde Internet hacia servicios locales. Permite exponer `localhost:8000` a través de una URL pública como `https://xxxx.ngrok-free.dev`.

### Instalación

```bash
# Descargar
curl -sSL https://ngrok-agent.s3.amazonaws.com/ngrok-v3-stable-linux-amd64.tgz \
  | sudo tar xz -C /usr/local/bin

# Registrarse en https://dashboard.ngrok.com/signup y configurar el token
ngrok config add-authtoken <TU_TOKEN>
```

### Uso

```bash
# Manual
ngrok http 8000

# Como servicio systemd
sudo systemctl enable --now ngrok-items-api.service
```

El archivo `ngrok-items-api.service` crea un servicio que levanta el túnel automáticamente junto con la API.

---

## Parte 4 — Servicio adicional: n8n (Workflow Automation)

**n8n** es una plataforma open-source de automatización de flujos de trabajo (similar a Zapier), desplegada con **Docker Compose**.

### Instalación

```bash
cd n8n/
docker compose up -d
```

Acceso local: http://localhost:5678

### Workflow de demostración

Se incluye un workflow (`n8n/items-api-workflow.json`) que conecta n8n con la Items API:

1. **Trigger** — Se ejecuta manualmente o cada 5 minutos
2. **GET Items** — Consulta los ítems de la API
3. **Analizar Inventario** — Calcula estadísticas (total, promedio, más caro, más barato)
4. **Decisión** — Si hay menos de 5 ítems, necesita restock
5. **Restock** — Agrega un ítem nuevo automáticamente vía POST
6. **Reporte** — Si el stock es suficiente, genera un resumen

### Evidencia — Flujo de n8n

![Workflow n8n](evidencias/flujo-n8n.png)

---

## Cómo ejecutar el proyecto

```bash
# 1. Clonar el repositorio
git clone https://github.com/<USUARIO>/items-api.git
cd items-api

# 2. Crear entorno virtual e instalar dependencias
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt

# 3. Iniciar la API
uvicorn main:app --host 0.0.0.0 --port 8000

# 4. (Opcional) Exponer con ngrok
ngrok http 8000

# 5. (Opcional) Levantar n8n con Docker
cd n8n && docker compose up -d
```
