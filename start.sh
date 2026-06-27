#!/bin/sh
# Starts Ollama, pulls the configured model, builds vector stores if missing,
# then launches the Streamlit chat app. Used as the container entrypoint.
set -e

OLLAMA_QA_MODEL="${OLLAMA_QA_MODEL:-tinyllama}"
PORT="${PORT:-8501}"

echo "Starting Ollama server..."
ollama serve &
OLLAMA_PID=$!

echo "Waiting for Ollama to become reachable..."
until curl -sf http://localhost:11434/api/tags >/dev/null 2>&1; do
  sleep 1
done

echo "Pulling model: ${OLLAMA_QA_MODEL}"
ollama pull "${OLLAMA_QA_MODEL}"

if [ ! -d "chroma_db/docs" ] || [ ! -d "chroma_db/qa" ]; then
  echo "Vector stores not found, building them now..."
  python -m src.vector_store
fi

echo "Starting Streamlit app on port ${PORT}..."
exec streamlit run app_ollama.py --server.port "${PORT}" --server.address 0.0.0.0

# (OLLAMA_PID kept running in the background for the lifetime of the container)
