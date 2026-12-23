FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    REQUIRE_BOT_ISOLATION=1

RUN apt-get update \
    && apt-get install -y --no-install-recommends passwd ca-certificates bubblewrap \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY requirements.txt ./requirements.txt
RUN pip install --no-cache-dir -r requirements.txt

# انسخ القوالب صراحةً وتحقق من وجود صفحة الهبوط أثناء البناء.
COPY templates/ /app/templates/
RUN test -s /app/templates/landing.html

COPY . .
RUN mkdir -p /app/bots /app/.pip-cache /app/.cloudflared-bin /app/.bore-bin \
    && chmod 0711 /app/bots \
    && chmod 0700 /app/.pip-cache /app/.cloudflared-bin /app/.bore-bin \
    && test -s /app/templates/landing.html

EXPOSE 8080
CMD ["sh", "-c", "exec gunicorn app:app --bind 0.0.0.0:${PORT:-8080} --workers 1 --threads 8 --timeout 0 --keep-alive 75"]
