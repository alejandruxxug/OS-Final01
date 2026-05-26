# Final OS 2026-1 — Punto 1: FastAPI en AWS Lambda (contenedor)

**Estudiante:** Alejandro Urrego Giraldo
**Asignatura:** Sistemas Operativos — Universidad EIA, 2026-1
**Herramienta de IA utilizada:** [Claude Code](https://claude.com/claude-code) (Anthropic, modelo `claude-opus-4-7`). El chat ocurre en la terminal y no genera un enlace público compartible, por lo que la transcripción completa de prompts y respuestas queda registrada en [`PROMPTS.md`](./PROMPTS.md) como evidencia del proceso.

---

## API en vivo

La función Lambda quedará desplegada hasta que el profesor termine de calificar. Se puede probar directamente:

**Function URL:** <https://ob432gj5i7xzx72aerl7ccgzpa0uvlfr.lambda-url.us-east-1.on.aws/>

```bash
# Endpoint raíz
curl https://ob432gj5i7xzx72aerl7ccgzpa0uvlfr.lambda-url.us-east-1.on.aws/

# Endpoint con parámetro
curl "https://ob432gj5i7xzx72aerl7ccgzpa0uvlfr.lambda-url.us-east-1.on.aws/api/hello?name=Profesor"
```

> También puede abrirse en el navegador: [/](https://ob432gj5i7xzx72aerl7ccgzpa0uvlfr.lambda-url.us-east-1.on.aws/) · [/api/hello?name=Profesor](https://ob432gj5i7xzx72aerl7ccgzpa0uvlfr.lambda-url.us-east-1.on.aws/api/hello?name=Profesor)

---

## Resumen del ejercicio

La aplicación FastAPI `lambda_final/` se empaqueta como **imagen de contenedor compatible con AWS Lambda** (base `public.ecr.aws/lambda/python:3.11`), se publica en **Amazon ECR** mediante un script bash automatizado, y se despliega como una función Lambda expuesta a internet a través de una **Lambda Function URL** con `Auth type: NONE`. La adaptación ASGI → Lambda la hace `Mangum`.

## Arquitectura

```
   Cliente (curl)
        │
        ▼
  ┌──────────────────────────┐
  │  Lambda Function URL     │  ←  Auth NONE, pública
  └──────────────┬───────────┘
                 ▼
  ┌──────────────────────────┐
  │  AWS Lambda (Container)  │  ←  Imagen Docker desde ECR
  │   public.ecr.aws/lambda/ │
  │        python:3.11        │
  └──────────────┬───────────┘
                 ▼
  ┌──────────────────────────┐
  │  Mangum (ASGI → Lambda)  │  ←  app.mangum_handler
  └──────────────┬───────────┘
                 ▼
  ┌──────────────────────────┐
  │  FastAPI                 │
  │  GET /                   │
  │  GET /api/hello?name=…   │
  └──────────────────────────┘
```

## Archivos del repositorio

| Archivo | Propósito |
|---|---|
| `lambda_final/app.py` | App FastAPI + adaptador Mangum (`mangum_handler`). |
| `lambda_final/requirements.txt` | Dependencias (`fastapi`, `mangum`, `uvicorn`). |
| `Dockerfile` | Imagen Lambda-compatible (sub-ítem **a**). |
| `deploy.sh` | Script bash: build → tag `latest` → push a ECR (sub-ítem **b**). |
| `README.md` | Este resumen para calificación. |
| `PROMPTS.md` | Transcripción del chat con Claude Code (evidencia de IA). |
| `screenshots/` | Capturas de pantalla de la ejecución y la consola AWS. |

---

## Endpoints expuestos

| Método | Ruta | Respuesta |
|---|---|---|
| `GET` | `/` | `{"message": "API funcionando correctamente."}` |
| `GET` | `/api/hello?name=<n>` | `{"message": "Hola, <n>! Bienvenido a FastAPI en Lambda."}` |

---

## Desarrollo por sub-ítem del enunciado

### a. Dockerfile compatible con AWS Lambda

Se utiliza la imagen base oficial de Lambda para Python, se instalan los requirements en `${LAMBDA_TASK_ROOT}` y se define el handler `app.mangum_handler` como `CMD`. El `ENTRYPOINT` del Runtime Interface Client viene en la base y no se sobreescribe.

```dockerfile
FROM public.ecr.aws/lambda/python:3.11

COPY lambda_final/requirements.txt ${LAMBDA_TASK_ROOT}/
RUN pip install --no-cache-dir -r ${LAMBDA_TASK_ROOT}/requirements.txt

COPY lambda_final/app.py ${LAMBDA_TASK_ROOT}/

CMD ["app.mangum_handler"]
```

![Dockerfile](screenshots/01-dockerfile.png)

### b. Script bash de despliegue

`deploy.sh` realiza, en orden:

1. **Asegurar** que el repositorio ECR exista (lo crea si no — operación idempotente).
2. **Construir** la imagen forzando `--platform linux/amd64` (necesario en Apple Silicon) y `--provenance=false` (evita manifest list que Lambda rechaza).
3. **Etiquetar** la imagen como `latest` apuntando al URI completo de ECR.
4. **Login** en ECR vía `aws ecr get-login-password` y **push**.

### c. Ejecución del script y verificación en ECR

Ejecución local:

```bash
chmod +x deploy.sh
./deploy.sh
```

![Ejecución de deploy.sh](screenshots/02-deploy-script-execution.png)

Imagen publicada correctamente en ECR (tag `latest`):

![Imagen en ECR](screenshots/03-ecr-image-published.png)

### d. Creación de la función Lambda desde la imagen

Desde la consola de AWS Lambda → **Create function** → **Container image** → seleccionar la imagen `lambda-final:latest` del registry → asignar rol con `AWSLambdaBasicExecutionRole` → crear.

![Lambda creada](screenshots/04-lambda-function-created.png)

> **Alternativa CLI** (no usada para esta entrega, documentada como referencia):
> ```bash
> aws lambda create-function \
>   --function-name lambda-final \
>   --package-type Image \
>   --code ImageUri=<acct>.dkr.ecr.us-east-1.amazonaws.com/lambda-final:latest \
>   --role arn:aws:iam::<acct>:role/lambda-final-role \
>   --timeout 30 --memory-size 512 \
>   --region us-east-1
> ```

### e. Lambda Function URL

Configurada desde la consola en **Configuration → Function URL → Create function URL**, con `Auth type = NONE` para permitir pruebas externas públicas.

![Function URL configurada](screenshots/05-lambda-function-url-config.png)

> **Alternativa CLI**:
> ```bash
> aws lambda create-function-url-config \
>   --function-name lambda-final \
>   --auth-type NONE
>
> aws lambda add-permission \
>   --function-name lambda-final \
>   --statement-id FunctionURLAllowPublicAccess \
>   --action lambda:InvokeFunctionUrl \
>   --principal "*" \
>   --function-url-auth-type NONE
> ```
> El `add-permission` es obligatorio: sin esa policy, la URL responde 403 aunque `Auth=NONE`. Al crearla por consola, AWS añade la policy automáticamente.

### f. Verificación con `curl`

Function URL desplegada:
`https://ob432gj5i7xzx72aerl7ccgzpa0uvlfr.lambda-url.us-east-1.on.aws/`

```bash
curl https://ob432gj5i7xzx72aerl7ccgzpa0uvlfr.lambda-url.us-east-1.on.aws/
# → {"message":"API funcionando correctamente."}

curl "https://ob432gj5i7xzx72aerl7ccgzpa0uvlfr.lambda-url.us-east-1.on.aws/api/hello?name=Alejandro"
# → {"message":"Hola, Alejandro! Bienvenido a FastAPI en Lambda."}
```

Ambos endpoints respondiendo `200 OK` desde la terminal:

![curl a ambos endpoints](screenshots/06-curl-endpoints.png)

Verificación adicional ejecutada dentro de la sesión de Claude Code (muestra cold-start ~4s en la primera llamada y ~0.4s en la segunda — comportamiento esperado de Lambda con imagen de contenedor):

![curl ejecutado desde Claude Code](screenshots/07-full-curl-on-claude-code.png)

---

## Índice de capturas

| # | Archivo | Sub-ítem | Contenido |
|---|---|---|---|
| 01 | `screenshots/01-dockerfile.png` | a | Dockerfile en el editor (hora visible). |
| 02 | `screenshots/02-deploy-script-execution.png` | c-i | Ejecución completa de `./deploy.sh` (hora visible). |
| 03 | `screenshots/03-ecr-image-published.png` | c-ii | Imagen `latest` en ECR (usuario IAM visible). |
| 04 | `screenshots/04-lambda-function-created.png` | d | Función Lambda creada desde la imagen (usuario IAM visible). |
| 05 | `screenshots/05-lambda-function-url-config.png` | e | Configuración de la Function URL (usuario IAM visible). |
| 06 | `screenshots/06-curl-endpoints.png` | f | `curl` a ambos endpoints (`/` y `/api/hello?name=Alejandro`) desde la terminal. |
| 07 | `screenshots/07-full-curl-on-claude-code.png` | f | Ejecución de `curl` dentro de la sesión de Claude Code, mostrando cold-start (~4s) y warm (~0.4s). |

---

## Notas técnicas

- **Handler**: el `CMD` del Dockerfile debe ser exactamente `app.mangum_handler` porque esa es la variable definida en `lambda_final/app.py`. Cualquier otro nombre produce `Unable to import module 'app'` al primer invoke.
- **Arquitectura de la imagen**: la build se hace forzando `linux/amd64` porque el equipo local es Apple Silicon (arm64); sin esto, Lambda rechaza la imagen al invocar.
- **Tamaño**: `uvicorn[standard]` queda dentro de la imagen aunque no se ejecute en Lambda. El enunciado no exige optimizar tamaño, así que se respeta el `requirements.txt` original.
