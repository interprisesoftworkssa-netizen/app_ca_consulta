FROM python:3.10-slim
WORKDIR /fastapi
COPY requirements.txt /fastapi/
RUN pip install --no-cache-dir -r requirements.txt
COPY config_nomes_colunas.csv /fastapi/
COPY ./app /fastapi/
EXPOSE 80
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "80"]
