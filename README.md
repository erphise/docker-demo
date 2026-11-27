# Docker_Demo — Demostración en directo (THD Expo · ASIX RA2)

> **Idea en una frase:** empaquetamos una web en una imagen Docker, la arrancamos en un segundo, la clonamos y, con un único archivo, levantamos una aplicación de dos servicios que escala a tres réplicas delante del público.

---

## 1. Objetivo de la demostración

Demostrar con hechos observables las tres promesas de Docker que defendemos en la presentación:

| Promesa | Qué lo demuestra en directo |
|---|---|
| **Empaquetar** (portabilidad y reproducibilidad) | `docker build` crea una imagen a partir de un Dockerfile de 5 instrucciones. |
| **Ejecutar al instante** (rapidez y aislamiento) | `docker run` arranca la web en ~1 s; una segunda copia idéntica responde con otro ID de contenedor. |
| **Escalar y automatizar** (eficiencia, DevOps) | `docker compose up` levanta web + backend en una red privada; `--scale backend=3` crea tres réplicas y el navegador muestra cómo responden por turnos. |

## 2. Qué verá el público

1. Un Dockerfile corto en pantalla (5 instrucciones comentadas).
2. La terminal construyendo la imagen en pocos segundos.
3. El navegador abriendo `http://localhost:8080` → página "Esta web se ejecuta dentro de un contenedor" con el **ID del contenedor**.
4. `http://localhost:8081` → la misma web, **otro ID**: dos servidores idénticos en un segundo.
5. `docker compose up -d` y `http://localhost:8090` → aparece el **microservicio backend** (punto verde).
6. `docker compose up -d --scale backend=3` → el contador "Réplicas detectadas" sube a **3** y el ID del backend cambia de color en cada refresco.
7. `docker compose down` → todo desaparece en segundos, sin dejar restos.

## 3. Requisitos previos

| Elemento | Detalle |
|---|---|
| Equipo | Portátil con 8 GB de RAM (recomendado), virtualización activada en la BIOS/UEFI. |
| Windows 10/11 | **Docker Desktop** con backend **WSL 2** (opción por defecto). Docker Desktop ejecuta el motor Docker dentro de una máquina virtual Linux ligera. |
| Linux | Docker Engine + plugin `docker compose` (paquetes oficiales de Docker). |
| macOS | Docker Desktop. |
| Licencia | Docker Desktop es gratuito para uso educativo, personal y pymes (< 250 empleados **y** < 10 M$ de facturación). |
| Puertos libres | **8080, 8081 y 8090**. |
| Internet | **Solo la víspera** (para descargar `nginx:stable-alpine`). Durante la feria NO es necesario. |
| Navegador | Cualquiera (Chrome, Edge, Firefox). La página no usa recursos externos. |

## 4. Estructura de carpetas

```
Docker_Demo/
├── README.md                ← esta guía
├── compose.yaml             ← Acto 2: aplicación completa (web + backend)
├── web/
│   ├── Dockerfile           ← receta de la imagen thd-expo-web:1.0
│   ├── nginx.conf           ← configuración del servidor web (/info y /api/)
│   └── html/
│       └── index.html       ← la aplicación (página web autocontenida)
├── backend/
│   └── default.conf         ← microservicio backend (responde JSON con su ID)
├── scripts/
│   ├── 1_preparar.ps1 / .sh ← descarga, construye y guarda copia offline
│   ├── 2_comprobar.ps1 / .sh← ensayo automático completo con limpieza
│   └── 3_limpiar.ps1 / .sh  ← borra SOLO lo creado por la demo
├── offline/                 ← aquí se guarda thd-expo-imagenes.tar (plan B sin Internet)
└── plan_b_capturas/         ← capturas reales del ensayo (navegador y terminal)
```

## 5. Preparación (la víspera y 30 minutos antes)

Abrir **PowerShell** en la carpeta `Docker_Demo` (o terminal en Linux/macOS):

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\1_preparar.ps1
powershell -ExecutionPolicy Bypass -File .\scripts\2_comprobar.ps1
```

```bash
bash scripts/1_preparar.sh
bash scripts/2_comprobar.sh
```

Resultado esperado del segundo script: dos líneas `OK` y el mensaje **TODO CORRECTO: la demo está lista.**

Antes de salir a exponer:

- Docker Desktop abierto y en estado *Engine running*.
- Terminal con letra grande (Ctrl + rueda del ratón) y fondo oscuro.
- Navegador con **tres pestañas preparadas** (sin cargar aún): `localhost:8080`, `localhost:8081`, `localhost:8090`.
- Editor (VS Code o Bloc de notas) con `web/Dockerfile` y `compose.yaml` abiertos.
- Este README abierto en un segundo monitor o impreso (sección 6).

## 6. Guion técnico de la demo en directo (≈ 2 min 45 s)

> Todos los comandos se ejecutan desde la carpeta `Docker_Demo`. Son idénticos en PowerShell, Bash y Zsh.

### Acto 1 — Empaquetar y ejecutar (≈ 1 min 20 s)

**Paso 1 · Enseñar la receta (15 s).** Mostrar `web/Dockerfile` en el editor.

> Decir: *"Esto es todo lo que necesita nuestra web para funcionar en cualquier sitio: partimos de un servidor web oficial, copiamos nuestra configuración y nuestra página. Cinco instrucciones."*

**Paso 2 · Construir la imagen (15 s).**

```
docker build -t thd-expo-web:1.0 ./web
```

Resultado esperado: pasos `[1/3] FROM … nginx:stable-alpine`, `[2/3] COPY nginx.conf …`, `[3/3] COPY html/ …` y `naming to docker.io/library/thd-expo-web:1.0 done`. Con la base ya descargada tarda 1–5 s.

> Decir: *"Acabamos de crear una imagen: un paquete inmutable con la aplicación y todo lo que necesita."*

**Paso 3 · Ejecutar un contenedor (20 s).**

```
docker run -d --name web1 -p 8080:80 thd-expo-web:1.0
```

Resultado esperado: un identificador largo (64 caracteres hexadecimales). Abrir la pestaña `localhost:8080`.

> Decir: *"`-p 8080:80` conecta el puerto 8080 de mi portátil con el puerto 80 del contenedor. Ese código grande es el ID del contenedor que nos atiende. A la derecha pone 'sin backend': de momento la web está sola."*

**Paso 4 · Clonar en un segundo (30 s).**

```
docker run -d --name web2 -p 8081:80 thd-expo-web:1.0
docker ps
```

Resultado esperado: `docker ps` lista `web1` (0.0.0.0:8080->80/tcp) y `web2` (0.0.0.0:8081->80/tcp), ambos `Up`. Abrir `localhost:8081`: misma web, **ID distinto**.

> Decir: *"Misma imagen, segundo servidor idéntico, en un segundo y sin instalar nada. Esto es lo que hace un departamento IT cuando necesita más capacidad o un entorno de pruebas igual que producción."*

### Acto 2 — Una aplicación completa en un archivo (≈ 1 min 25 s)

**Paso 5 · Enseñar compose.yaml (15 s).** Mostrar el archivo en el editor: dos servicios, `web` publica el 8090 y `backend` **no publica puertos**.

**Paso 6 · Levantar la aplicación (25 s).**

```
docker compose up -d
```

Resultado esperado: `Network thd-expo_default Created`, `Container thd-expo-backend-1 Started`, `Container thd-expo-web-1 Started`. Abrir `localhost:8090`: la tarjeta del backend muestra un **punto verde** y su ID.

> Decir: *"Compose ha creado una red privada y dos contenedores. El backend es invisible desde fuera: solo la web puede hablar con él. Seguridad por diseño."*

**Paso 7 · Escalar (30 s).**

```
docker compose up -d --scale backend=3
docker compose ps
```

Resultado esperado: se crean `thd-expo-backend-2` y `-3`; `docker compose ps` muestra 3 backends y 1 web. En el navegador, **"Réplicas detectadas: 3"** y el ID cambia de color cada 1,5 s.

> Decir: *"Si mañana tenemos el triple de clientes, una línea. Docker reparte las peticiones entre las tres réplicas mediante su DNS interno."*

**Paso 8 · Cerrar (15 s).**

```
docker compose down
docker rm -f web1 web2
```

Resultado esperado: todos los contenedores `Removed` y `Network thd-expo_default Removed`.

> Decir: *"Y cuando ya no lo necesitamos, se libera todo: nada queda instalado en el equipo. Pagamos solo por lo que usamos."*

### Paso extra (solo si sobra tiempo o preguntan "¿se pierden los datos?")

```
docker volume create datos-demo
docker run --rm -v datos-demo:/datos nginx:stable-alpine sh -c "echo 'Pedido 001 - cliente ACME' > /datos/pedidos.txt"
docker run --rm -v datos-demo:/datos nginx:stable-alpine cat /datos/pedidos.txt
```

Resultado esperado: la última orden imprime `Pedido 001 - cliente ACME`, aunque el contenedor que escribió el dato ya no existe (`--rm` lo borró). Los datos viven en el **volumen**, no en el contenedor.

## 7. Errores frecuentes y solución

| Síntoma | Causa probable | Solución inmediata |
|---|---|---|
| `failed to connect to the docker API` / `error during connect` | Docker Desktop no está arrancado | Abrir Docker Desktop y esperar a *Engine running* (30–60 s). |
| `port is already allocated` / `bind: address already in use` | Puerto ocupado (otra app o un ensayo anterior) | `.\scripts\3_limpiar.ps1`; si persiste, cambiar el puerto: `-p 8082:80` (y en `compose.yaml`, `"8091:80"`). |
| `Conflict. The container name "/web1" is already in use` | Quedó un contenedor del ensayo | `docker rm -f web1 web2` y repetir. |
| `pull access denied` / `failed to resolve reference` / tarda mucho en `FROM` | Sin Internet y sin la imagen base en caché | Cargar la copia offline: `docker load -i offline/thd-expo-imagenes.tar`. |
| La página no carga | Contenedor parado o puerto equivocado | `docker ps` (¿aparece `Up`?) y `docker logs web1`. |
| Tarjeta backend en rojo en `:8090` | El backend aún arranca o se paró | Esperar 2 s; `docker compose ps`; `docker compose up -d`. |
| `Réplicas detectadas` se queda en 1 tras escalar | Pocas peticiones aún | Esperar 5–10 s: el reparto es por DNS y tarda unos refrescos en verse. |
| Error de bind mount en `backend/default.conf` | Carpeta fuera de las rutas compartidas de Docker Desktop | Mover `Docker_Demo` a `C:\Users\<usuario>\` y repetir. |
| PowerShell bloquea los scripts | Política de ejecución | Usar siempre `powershell -ExecutionPolicy Bypass -File …` (no cambia la configuración del equipo). |

## 8. Limpieza final

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\3_limpiar.ps1                 # contenedores, red y volumen de la demo
powershell -ExecutionPolicy Bypass -File .\scripts\3_limpiar.ps1 -BorrarImagenes # además la imagen thd-expo-web:1.0
```

```bash
bash scripts/3_limpiar.sh
bash scripts/3_limpiar.sh --imagenes
```

Los scripts **solo** eliminan `web1`, `web2`, el proyecto Compose `thd-expo`, el volumen `datos-demo` y, opcionalmente, `thd-expo-web:1.0`. No usan `docker system prune` ni tocan otros recursos del equipo.

## 9. Plan B (si falla la ejecución en directo)

| Nivel | Situación | Qué hacer |
|---|---|---|
| **B1** | No hay Internet | Nada: la imagen ya está en caché. Si se borró: `docker load -i offline/thd-expo-imagenes.tar`. |
| **B2** | Un comando falla | Aplicar la tabla de la sección 7 (máx. 20 s). Si no se resuelve, pasar a B3 sin disculparse en exceso. |
| **B3** | Docker no arranca / el portátil falla | Mostrar las diapositivas de **Plan B** al final de la presentación (capturas de `plan_b_capturas/`) narrando el mismo guion. |
| **B4** | Proyector o equipo inutilizable | Vídeo de la demo grabado durante el ensayo (ver abajo) desde un móvil o un segundo portátil. |

**Grabar el vídeo de respaldo (recomendado):** en Windows, `Win + Alt + R` (Xbox Game Bar) o la Herramienta Recortes → *Grabar*; en macOS, `Cmd + Shift + 5`. Grabar el guion completo de la sección 6 (≈ 3 min) y guardarlo como `Docker_Demo_respaldo.mp4` en un USB y en el móvil.

**Sobre las capturas incluidas:** se generaron durante la verificación técnica de esta demo (Linux, Docker Engine 29). Muestran `nginx 1.24.0` porque ese entorno no tenía acceso a Docker Hub y se usó una imagen base equivalente; con `nginx:stable-alpine` veréis la versión estable actual. **Lo ideal es sustituirlas por capturas propias del ensayo general.**

## 10. Estado de verificación

| Elemento | Verificado | Cómo |
|---|---|---|
| Dockerfile y `docker build` | ✅ | Construcción real con Docker Engine 29.x / BuildKit (~1 s). |
| `docker run`, puertos 8080/8081, `/info` | ✅ | Peticiones HTTP reales; respuesta JSON con el ID del contenedor. |
| `compose.yaml` (`docker compose config`) | ✅ | Validado y ejecutado con Docker Compose v5.x. |
| Escalado a 3 réplicas y reparto de carga | ✅ | 30 peticiones repartidas entre los 3 backends (12/14/4). |
| Backend sin puertos publicados | ✅ | `docker port` vacío para el backend. |
| Volumen persistente (paso extra) | ✅ | Dato leído desde un contenedor nuevo tras borrar el anterior. |
| `docker save` / `docker load` (plan offline) | ✅ | Imagen borrada y restaurada desde el `.tar` (~41 MB en la prueba). |
| Scripts `.sh` | ✅ | Ejecutados de principio a fin. |
| Scripts `.ps1` | ⚠️ No ejecutados | No había Windows en el entorno de prueba. Revisados línea a línea; ejecutad `2_comprobar.ps1` en vuestro portátil. |
| Imagen exacta `nginx:stable-alpine` de Docker Hub | ⚠️ No descargada | Docker Hub no era accesible desde el entorno de prueba; se usó una imagen base Ubuntu + nginx con la misma estructura de rutas. Las directivas de nginx empleadas existen en todas las versiones estables actuales. `1_preparar` + `2_comprobar` lo confirmarán en vuestro equipo. |
