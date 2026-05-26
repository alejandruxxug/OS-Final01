FROM public.ecr.aws/lambda/python:3.11

COPY lambda_final/requirements.txt ${LAMBDA_TASK_ROOT}/
RUN pip install --no-cache-dir -r ${LAMBDA_TASK_ROOT}/requirements.txt

COPY lambda_final/app.py ${LAMBDA_TASK_ROOT}/

CMD ["app.mangum_handler"]
