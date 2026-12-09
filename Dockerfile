FROM python:3.12-slim
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    HOST=0.0.0.0 \
    PORT=8080 \
    DATA_DIR=/data
WORKDIR /app
COPY requirements.txt ./
RUN python3 -m pip install --no-cache-dir -r requirements.txt
RUN groupadd --gid 10001 reports \
    && useradd --uid 10001 --gid 10001 --no-create-home reports \
    && mkdir /data \
    && chown 10001:10001 /data
COPY app/ ./app/
USER 10001:10001
EXPOSE 8080
CMD ["python3", "app/server.py"]
