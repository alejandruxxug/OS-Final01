# PROMPTS.md

**Herramienta de IA utilizada:** Claude Code (Anthropic) — modelo `claude-opus-4-7`.

**Nota para el profesor:** Claude Code es la CLI oficial de Anthropic. La conversación ocurre dentro de la terminal del estudiante y no genera un enlace público para compartir el hilo. Por ese motivo, todos los prompts del usuario y las respuestas del asistente se registran textualmente en este archivo como evidencia del proceso.

**Repositorio:** corresponde al **Punto 1** del examen final de Sistemas Operativos (2026-1) — despliegue de la aplicación FastAPI `lambda_final` en AWS Lambda mediante contenedor Docker y Amazon ECR.

---

## Turno 1

### Prompt del usuario
> /init
>
> Please analyze this codebase and create a CLAUDE.md file, which will be given to future instances of Claude Code to operate in this repository.
>
> What to add:
> 1. Commands that will be commonly used, such as how to build, lint, and run tests. Include the necessary commands to develop in this codebase, such as how to run a single test.
> 2. High-level code architecture and structure so that future instances can be productive more quickly. Focus on the "big picture" architecture that requires reading multiple files to understand.
>
> (Instrucciones internas del comando `/init` para crear `CLAUDE.md` con los criterios de Anthropic).

### Acciones del asistente
- Listado del directorio de trabajo (`ls -la`).
- Inspección de `lambda_final.zip` y extracción de su contenido.
- Lectura de `lambda_final/app.py` y `lambda_final/requirements.txt`.
- Lectura de `Final.pdf` (enunciado del examen) para identificar que este repositorio corresponde al Punto 1.

### Respuesta del asistente
Se creó el archivo `CLAUDE.md` con el contexto del Punto 1, la nota de que el handler de Lambda debe ser `app.mangum_handler`, el requisito de construir la imagen para `linux/amd64`, la necesidad de crear previamente el repositorio en ECR, el comando local con `uvicorn app:fastapi`, y los entregables que pide el PDF (capturas con hora visible y nombre de usuario IAM en las pantallas de AWS).

---

## Turno 2

### Prompt del usuario
> Okay now i want you to register each prompt and response you do in a PROMPTS.MD And tell the teacher the AI tool that we are using... (Claude Code) and dont do the aws commands for me i will do this for the purposes of this exam. Register all messages on prompts.md

### Respuesta del asistente
Se crea este archivo `PROMPTS.md` declarando que la herramienta de IA utilizada es **Claude Code**, y se registra el historial completo de prompts y respuestas. Se confirma que el asistente **no ejecutará comandos de AWS** (ECR / Lambda / IAM): esos pasos los realiza el estudiante manualmente para los fines del examen. El asistente se limita a generar y mantener los artefactos del repositorio (Dockerfile, script de bash, documentación) y a actualizar `PROMPTS.md` con cada nuevo turno.

---

## Turno 3

### Prompt del usuario
> Now, enter plan mode and plan out the deployment based on the pdf. Create the dockerfile, the deployment script, the lambda terminal deployment, tell me if the lambda function url can be set up from the CLI or not and lastly tell me the name of the screenshots so that you can create a README.MD and paste them there. The readme will be used to show everything done as a summary for the teacher easy grading on this 1st exercise

### Acciones del asistente
1. Entró a **plan mode**.
2. Diseñó el plan completo (con todos los archivos a crear, los riesgos, los nombres de capturas y la división de responsabilidades Claude vs. estudiante) y lo escribió en el archivo de plan.
3. Salió de plan mode con `ExitPlanMode` para aprobación del usuario.
4. Tras la aprobación, generó los artefactos:
   - `Dockerfile` (basado en `public.ecr.aws/lambda/python:3.11`, handler `app.mangum_handler`).
   - `deploy.sh` (build → tag `latest` → push a ECR, con `linux/amd64` y `--provenance=false`).
   - `README.md` (resumen para el profesor con capturas pre-cableadas en `screenshots/0X-...png`).

### Respuesta del asistente (plan presentado y aprobado)

#### Context
El examen pide empaquetar la app FastAPI `lambda_final/` en un contenedor Docker compatible con AWS Lambda, publicar la imagen en Amazon ECR, crear una función Lambda a partir de ella y exponerla con una Function URL. Las acciones contra AWS (login en ECR, push, creación de la función, Function URL) las ejecuta el estudiante manualmente — Claude solo genera los artefactos del repositorio y la documentación.

#### ¿Function URL desde la CLI?
**Sí, es posible.** Requiere dos comandos: `aws lambda create-function-url-config --auth-type NONE` y `aws lambda add-permission ... --function-url-auth-type NONE` (este último obligatorio cuando `auth-type=NONE`; sin la policy la URL responde 403).
**Recomendación:** crearla por la consola para que la captura del sub-ítem **e** muestre claramente "Function URL" y "Auth type". Los comandos CLI quedan documentados como alternativa en el README.

#### Artefactos creados
1. **`Dockerfile`** — base `public.ecr.aws/lambda/python:3.11`, instala `requirements.txt` en `${LAMBDA_TASK_ROOT}`, copia `app.py`, `CMD ["app.mangum_handler"]`.
2. **`deploy.sh`** — variables `AWS_REGION`, `AWS_ACCOUNT_ID`, `ECR_REPO`, `IMAGE_TAG`. Pasos: asegurar repo ECR (idempotente), `docker buildx build --platform linux/amd64 --provenance=false`, tag a URI ECR, login + push.
3. **Comandos Lambda** (documentados en el README, no ejecutados): creación del rol IAM y `aws lambda create-function --package-type Image --code ImageUri=...`.
4. **`README.md`** — resumen estructurado por sub-ítem (a–f) con todas las capturas embebidas.

#### Nombres de capturas
Carpeta `screenshots/`, ya referenciadas dentro del README:

| # | Archivo | Sub-ítem |
|---|---|---|
| 01 | `screenshots/01-dockerfile.png` | a — Dockerfile en el editor (hora visible). |
| 02 | `screenshots/02-deploy-script-execution.png` | c-i — ejecución completa de `./deploy.sh` (hora visible). |
| 03 | `screenshots/03-ecr-image-published.png` | c-ii — imagen `latest` en ECR (usuario IAM visible). |
| 04 | `screenshots/04-lambda-function-created.png` | d — Lambda creada desde la imagen (usuario IAM visible). |
| 05 | `screenshots/05-lambda-function-url-config.png` | e — Function URL configurada (usuario IAM visible). |
| 06 | `screenshots/06-curl-root-endpoint.png` | f — `curl /` con respuesta JSON (hora visible). |
| 07 | `screenshots/07-curl-hello-endpoint.png` | f — `curl /api/hello?name=Mendez` (hora visible). |

#### División de trabajo
- **Claude:** crea `Dockerfile`, `deploy.sh`, `README.md` y mantiene `PROMPTS.md`.
- **Estudiante:** edita `AWS_ACCOUNT_ID` en `deploy.sh`, ejecuta el script, hace los pasos en la consola AWS (Lambda + Function URL), prueba con `curl`, toma las 7 capturas, las nombra exactamente como la tabla anterior y las coloca en `screenshots/`.

#### Riesgos identificados
1. Handler distinto a `app.mangum_handler` → `Unable to import module 'app'`.
2. Build sin `--platform linux/amd64` en Apple Silicon → Lambda rechaza la imagen.
3. Olvidar `add-permission` si la Function URL se crea por CLI → 403.
4. Buildx con provenance/attestations por defecto puede generar un OCI index que Lambda no soporta → `--provenance=false`.

---

## Turno 4

### Prompt del usuario
> Also register the plan and the previous prompts on PROMPTS.MD

### Respuesta del asistente
Se reescribe `PROMPTS.md` para incorporar, además del historial previo de los Turnos 1 y 2, el **plan completo aprobado en el Turno 3** (incluyendo la respuesta sobre si la Function URL se puede configurar desde la CLI, la lista de artefactos creados, la tabla de nombres de capturas y la división de trabajo Claude/estudiante) y este propio Turno 4 confirmando el registro.

---

## Turno 5

### Prompt del usuario
> Curl the app and show it working... this is the function url https://ob432gj5i7xzx72aerl7ccgzpa0uvlfr.lambda-url.us-east-1.on.aws/

### Acciones del asistente
Ejecutó dos `curl` en paralelo:
- `curl https://ob432gj5i7xzx72aerl7ccgzpa0uvlfr.lambda-url.us-east-1.on.aws/` → **HTTP 200** en 3.98s (cold-start del contenedor).
- `curl "https://ob432gj5i7xzx72aerl7ccgzpa0uvlfr.lambda-url.us-east-1.on.aws/api/hello?name=Alejandro"` → **HTTP 200** en 0.36s (warm).

### Respuesta del asistente
Ambos endpoints respondieron correctamente:
```json
GET / → {"message":"API funcionando correctamente."}
GET /api/hello?name=Alejandro → {"message":"Hola, Alejandro! Bienvenido a FastAPI en Lambda."}
```
La diferencia 4s vs 0.4s confirma el comportamiento típico de Lambda con imagen de contenedor (cold-start largo, invocaciones posteriores instantáneas). El handler `app.mangum_handler` resuelve bien, la Function URL con `Auth=NONE` es accesible públicamente y el ruteo de FastAPI funciona detrás de Mangum.

---

## Turno 6

### Prompt del usuario
> Add the images to the readme, make sure everything is documented on PROMPTS.MD, finish the implementation and prepare a prompt to continue this exam on another claude code session for the 2nd exercise

### Acciones del asistente
1. Verificó la carpeta `screenshots/`: las 7 capturas existen, con dos nombres ligeramente distintos a los del plan original (`06-curl-endpoints.png` en lugar de `06-curl-root-endpoint.png`, y `07-full-curl-on-claude-code.png` en lugar de `07-curl-hello-endpoint.png`).
2. Actualizó `README.md`:
   - Sección **f** ahora referencia las dos capturas reales (curl desde terminal + curl ejecutado dentro de la sesión Claude Code) y embebe la Function URL real.
   - Tabla "Índice de capturas" actualizada con los nombres reales y descripciones.
3. Actualizó `PROMPTS.md` con los Turnos 5 y 6.
4. Creó `NEXT_SESSION_PROMPT.md` con el prompt completo para arrancar la sesión Claude Code del Punto 2 (EC2 + S3 + FastAPI).

### Estado final del repo Punto 1
- `Dockerfile`, `deploy.sh`, `README.md`, `PROMPTS.md`, `CLAUDE.md`, `lambda_final/`, `screenshots/` (7 capturas).
- Aplicación desplegada y verificada: `https://ob432gj5i7xzx72aerl7ccgzpa0uvlfr.lambda-url.us-east-1.on.aws/`.
- Listo para subir al repositorio independiente de GitHub del Punto 1.

---

## Turno 7

### Prompt del usuario
> Omg not the prompt in spanish... I just want to parametrize the claude code session. not tell it what to do hehe. Just include the prompts.md and make claude /init file

### Respuesta del asistente
Reescribió `NEXT_SESSION_PROMPT.md` en inglés y mucho más corto: solo bootstrap. El comando previo era demasiado: incluía el enunciado completo, decisiones de diseño y reglas — pero esa info ya está en `Final.pdf` y en este `PROMPTS.md` (que se copia como referencia a la carpeta del Punto 2). El bootstrap ahora solo le dice a la nueva sesión: lee el PDF, sigue las convenciones de `PROMPTS_punto1_reference.md`, y corre `/init`. Las siguientes instrucciones (entrar en plan mode, etc.) las da el usuario manualmente en la nueva sesión.

---

## Turno 8

### Prompt del usuario
> Add the screenshot instruction and the readme for easy grading of my teacher

### Respuesta del asistente
Expandió el bootstrap prompt en `NEXT_SESSION_PROMPT.md` con dos bloques explícitos: (1) convención de capturas — carpeta `screenshots/`, nombres kebab-case numerados por sub-ítem, reloj visible, usuario IAM visible en pantallas AWS, placeholders pre-cableados en el README; (2) estructura del README — auto-contenido para que el profesor califique sin abrir nada más (cabecera con datos del estudiante + IA, resumen, diagrama ASCII, tabla de archivos, tabla de endpoints, una sección por sub-ítem con su captura embebida, índice de capturas, notas técnicas). Mantuvo el resto del bootstrap intacto y conciso.

---

## Turno 9

### Prompt del usuario
> Tell the README the url of the function and i will keep it live until the teacher grades my exam :D

### Respuesta del asistente
Agregó una sección destacada **"API en vivo"** justo después de la cabecera del README, antes del Resumen. Incluye la Function URL como link directo, dos ejemplos de `curl` listos para copiar y dos enlaces navegables (raíz y `/api/hello?name=Profesor`) para que el profesor pueda verificar el despliegue en cualquier momento desde el navegador sin instalar nada. La URL también sigue documentada en el sub-ítem **f** como evidencia del proceso original.

---

_Este archivo se actualiza en cada interacción posterior con un nuevo bloque "## Turno N"._
