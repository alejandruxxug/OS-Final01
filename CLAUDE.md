# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Context

This directory holds **Point 1** of the Sistemas Operativos final exam (Universidad EIA, 2026-1). The full assignment is in `Final.pdf`. Point 2 (EC2 + S3 FastAPI) lives in a separate repository per the exam rules — do not implement it here.

The task for this repo: package the FastAPI app in `lambda_final/` as a container image, push it to **Amazon ECR**, and run it on **AWS Lambda** behind a **Function URL**.

## Application

`lambda_final/app.py` is a minimal FastAPI app exposed to Lambda through Mangum:

- `Mangum(fastapi)` adapts ASGI → Lambda event/context. The Lambda handler must be `app.mangum_handler` (module `app`, attribute `mangum_handler`).
- Routes: `GET /` and `GET /api/hello?name=...`.
- When invoked via a Lambda Function URL, the Function URL path becomes the FastAPI path — so `/` and `/api/hello` are reached directly at the Function URL root.

`lambda_final/requirements.txt` pins `fastapi==0.103.2` and `mangum==0.17.0`. `uvicorn` is only needed for local runs, not inside the Lambda image.

## Building the Lambda container image

The Dockerfile must be based on `public.ecr.aws/lambda/python:<version>` (AWS Lambda Python base image), install requirements into `${LAMBDA_TASK_ROOT}`, copy `app.py` there, and set `CMD ["app.mangum_handler"]`. Lambda invokes whatever `CMD` resolves to — getting the dotted path wrong is the most common failure here.

The image must be built for **linux/amd64** (use `docker buildx build --platform linux/amd64 ...` on Apple Silicon) unless the Lambda function is explicitly configured for `arm64`.

## Deploy script (bash)

A single bash script should perform: build → tag `:latest` → `aws ecr get-login-password | docker login` → push to ECR. ECR repo URI format: `<acct>.dkr.ecr.<region>.amazonaws.com/<repo>`. The repo must exist first (`aws ecr create-repository`) — `docker push` will not create it.

## Local sanity check

From `lambda_final/`:

```
pip install -r requirements.txt
uvicorn app:fastapi --reload
```

Then hit `http://localhost:8000/api/hello?name=test`. Note the ASGI app is `fastapi` (the variable name in `app.py`), not `app`.

## Deliverables expected by the assignment

Each sub-point (a–f) requires a screenshot showing the system clock and, for AWS screens, the IAM user name. Screenshots are submitted alongside this repo; the repo itself must contain the Dockerfile, the bash deploy script, and the `lambda_final/` source.
