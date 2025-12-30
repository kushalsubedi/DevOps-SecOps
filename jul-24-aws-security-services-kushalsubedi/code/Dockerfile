FROM python:3.9-slim

# Set working directory
WORKDIR /app

RUN apt-get update && apt-get install -y \
    iputils-ping \
    sqlite3 \
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m -u 1000 appuser

COPY requirements.txt .

RUN pip install  -r requirements.txt

COPY *.py ./

RUN if [ -f main.py ]; then cp main.py app.py; fi

RUN echo "This is a default file.\nTry accessing: /etc/passwd" > default.txt

RUN echo "database_password=super_secret_123\napi_key=sk-1234567890abcdef" > config.txt

RUN chown -R appuser:appuser /app

EXPOSE 5000


ENV FLASK_APP=main.py
ENV FLASK_ENV=production
ENV PYTHONUNBUFFERED=1

LABEL maintainer="Security Testing"
LABEL description="Intentionally vulnerable Flask app for WAF testing"
LABEL version="1.0"
LABEL security.warning="Contains intentional vulnerabilities - use only for testing"

USER root

CMD ["python", "main.py"]