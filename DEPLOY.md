# Free Deployment Guide (Ollama + TinyLlama)

This repo is configured to run the Ollama-powered chatbot (`app_ollama.py`)
with the lightweight **TinyLlama (1.1B)** model, so it fits inside free
container tiers. Everything needed (Dockerfile, `start.sh`, vector store data)
is already in the repo.

## Option A: Hugging Face Spaces (recommended, easiest)

Free tier: 16 GB RAM, 2 vCPU, persistent until inactive for a while (cold start
on wake).

1. Create a new Space at https://huggingface.co/new-space
   - SDK: **Docker**
   - Hardware: **Free (CPU basic)**
2. Push this repo's contents to the Space's git remote (Spaces are git repos):
   ```bash
   git remote add space https://huggingface.co/spaces/<your-username>/<space-name>
   git push space main
   ```
3. The Space will build the `Dockerfile`, start Ollama, pull `tinyllama`,
   build the Chroma vector stores on first boot, then launch Streamlit.
4. First boot is slow (model pull + embedding build, a few minutes). Subsequent
   restarts are faster only if you persist `chroma_db/` — Spaces' free tier
   does not guarantee persistent disk, so a rebuild on every cold start should
   be expected.

Streamlit on Spaces needs the **`app_port`** env var set to `8501` (Spaces
auto-detects the `EXPOSE 8501` in the Dockerfile, no extra config needed).

## Option B: Oracle Cloud Always Free (more power, more setup)

Free tier: ARM Ampere VM, up to 24 GB RAM / 4 OCPU, always-on (no cold start).

1. Create an "Always Free" Ampere A1 compute instance (Ubuntu).
2. SSH in, install Docker:
   ```bash
   curl -fsSL https://get.docker.com | sh
   ```
3. Clone this repo and build:
   ```bash
   git clone <this-repo-url>
   cd rag_chatbot_deployment
   docker build -t rag-chatbot .
   docker run -d -p 8501:8501 --name rag-chatbot rag-chatbot
   ```
4. Open the instance's public IP on port `8501` (open the port in the Oracle
   Cloud security list / firewall first).

This option is preferable if TinyLlama responses still feel low quality and
you want to try a larger model (e.g. `llama3.2:3b` or `llama3.1:8b`) — just
override `OLLAMA_QA_MODEL` in `docker run -e OLLAMA_QA_MODEL=llama3.2:3b ...`.

## Configuration

| Env var | Default | Purpose |
|---|---|---|
| `OLLAMA_QA_MODEL` | `tinyllama` | Model pulled and used by the chatbot |
| `OLLAMA_BASE_URL` | `http://localhost:11434` | Ollama server address |
| `PORT` | `8501` | Streamlit port |

## Notes / Limitations

- TinyLlama (1.1B) is much weaker than `llama3.2:3b`. Expect shorter, less
  precise answers — the RAG context still grounds it, but synthesis quality
  drops.
- CPU-only inference: expect a few seconds per response, more on first
  request (model warm-up).
- Free containers may sleep when idle; the first request after a sleep
  period will be slow while Ollama and the vector stores reload.
