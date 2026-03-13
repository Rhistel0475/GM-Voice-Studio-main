# Requirements & one-shot Docker rebuild

## What the Dockerfile installs (in order)

| Step | File | Purpose |
|------|------|---------|
| 1 | **requirements-core.txt** | TTS: torch, soundfile, kani-tts-2 |
| 2 | **requirements-server.txt** | API: FastAPI, uvicorn, slowapi, gradio, pymupdf, anthropic, pdf2image, sqlalchemy, websockets, python-dotenv |
| 3 | **requirements-rag.txt** | Co-DM RAG: langchain, langchain-community, langchain-openai, langchain-pinecone, openai, pinecone, pypdf, pymupdf4llm, pymupdf-layout |
| (extra) | Dockerfile `RUN pip install pymupdf` | Ensures PyMuPDF (fitz) present even if layer was cached |

**System packages (apt):** `build-essential` (for kani-tts-2 native deps), `poppler-utils` (for pdf2image).

**Not in Docker image:** requirements-optional.txt (boto3, celery, psycopg2-binary) and requirements-dev.txt (pytest). Add to Dockerfile or install at runtime if you need them.

---

## One rebuild

From project root:

```bash
docker build -t kani-tts --no-cache .
docker run -p 7862:7862 -v kani-voice_storage:/app/voice_storage --name kani-tts-app kani-tts
```

Use `--no-cache` once so all pip/apt layers run with current requirements; later rebuilds can omit it for speed.

---

## Requirements files (reference)

| File | Used by Docker? | Contents |
|------|-----------------|----------|
| requirements-core.txt | Yes (step 1) | torch, soundfile, kani-tts-2 |
| requirements-server.txt | Yes (step 2) | python-dotenv, fastapi, uvicorn, slowapi, websockets, gradio, pymupdf, anthropic, pdf2image, sqlalchemy |
| requirements-rag.txt | Yes (step 3) | langchain, langchain-community, langchain-openai, langchain-pinecone, openai, pinecone, pypdf, pymupdf4llm, pymupdf-layout |
| requirements-optional.txt | No | boto3, celery[redis], psycopg2-binary |
| requirements-dev.txt | No | pytest |
| requirements.txt | No | Install-order instructions only |
