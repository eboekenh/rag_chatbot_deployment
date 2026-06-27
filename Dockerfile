FROM python:3.11-slim

# Ollama needs curl (health check) and ca-certificates (HTTPS pulls / embedding
# model downloads from Hugging Face Hub).
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl ca-certificates \
    && curl -fsSL https://ollama.com/install.sh | sh \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .
RUN chmod +x start.sh

ENV OLLAMA_QA_MODEL=tinyllama \
    OLLAMA_BASE_URL=http://localhost:11434 \
    PORT=8501

EXPOSE 8501

CMD ["./start.sh"]
