FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

RUN apt-get update && apt-get install -y \
    binutils libproj-dev gdal-bin libpq-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir --retries 10 -r requirements.txt

COPY . .

RUN DEBUG=True python manage.py collectstatic --noinput

# Create media directory
RUN mkdir -p /app/media

CMD ["gunicorn", "--bind", "0.0.0.0:8000", "--workers", "3", "--threads", "8", "--timeout", "120", "--worker-class", "gthread", "--max-requests", "1000", "--max-requests-jitter", "100", "fitness.wsgi:application"]
