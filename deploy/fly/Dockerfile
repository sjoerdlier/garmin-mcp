# Image for the hosted (Fly.io) deployment: streamable-http, tokens on a volume.
# Build context is the repository root (see fly.toml).
FROM python:3.12-slim

WORKDIR /app
COPY --from=ghcr.io/astral-sh/uv:latest /uv /usr/local/bin/uv

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    UV_SYSTEM_PYTHON=1

COPY pyproject.toml README.md ./
COPY src/ ./src/
RUN uv pip install .

COPY deploy/fly/entrypoint.sh /usr/local/bin/entrypoint.sh
# Strip CRLF in case the build context came from a Windows checkout.
RUN sed -i 's/\r$//' /usr/local/bin/entrypoint.sh && chmod 755 /usr/local/bin/entrypoint.sh

EXPOSE 8000
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
