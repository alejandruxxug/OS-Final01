#!/usr/bin/env bash
#
# deploy.sh — Construye la imagen Docker de `lambda_final`, la etiqueta como
# `latest` y la publica en Amazon ECR. Pensado para el Punto 1 del Final de
# Sistemas Operativos (Universidad EIA, 2026-1).
#
# Uso:
#   1. Editar AWS_ACCOUNT_ID (y AWS_REGION si aplica) abajo.
#   2. Tener `aws configure` listo con credenciales con permisos ECR.
#   3. chmod +x deploy.sh && ./deploy.sh
#
set -euo pipefail

# === Config (editar antes de ejecutar) ============================
AWS_REGION="us-east-1"
AWS_ACCOUNT_ID="431715654323"
ECR_REPO="lambda-final"
IMAGE_TAG="latest"
# ==================================================================

ECR_REGISTRY="${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"
ECR_URI="${ECR_REGISTRY}/${ECR_REPO}"

echo "==> (1/4) Asegurando que el repositorio ECR '${ECR_REPO}' exista..."
aws ecr describe-repositories \
    --repository-names "${ECR_REPO}" \
    --region "${AWS_REGION}" >/dev/null 2>&1 \
  || aws ecr create-repository \
       --repository-name "${ECR_REPO}" \
       --region "${AWS_REGION}" >/dev/null

echo "==> (2/4) Construyendo imagen Docker para linux/amd64..."
docker buildx build \
    --platform linux/amd64 \
    --provenance=false \
    -t "${ECR_REPO}:${IMAGE_TAG}" \
    --load \
    .

echo "==> (3/4) Etiquetando imagen como ${ECR_URI}:${IMAGE_TAG}..."
docker tag "${ECR_REPO}:${IMAGE_TAG}" "${ECR_URI}:${IMAGE_TAG}"

echo "==> (4/4) Login en ECR y push de la imagen..."
aws ecr get-login-password --region "${AWS_REGION}" \
  | docker login --username AWS --password-stdin "${ECR_REGISTRY}"

docker push "${ECR_URI}:${IMAGE_TAG}"

echo ""
echo "==> Listo. Imagen publicada:"
echo "    ${ECR_URI}:${IMAGE_TAG}"
