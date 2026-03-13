# Kani TTS / GM Voice Studio API
FROM python:3.12-slim

WORKDIR /app

# Build tools for kani-tts-2 deps (cdifflib, texterrors, pynini, etc.)
# poppler-utils for pdf2image (PDF page thumbnails in Co-DM document intake)
# ffmpeg for torchaudio/torchcodec when loading audio (voice clone)
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    poppler-utils \
    ffmpeg \
    && rm -rf /var/lib/apt/lists/*

# Install deps in two steps to avoid pip resolution-too-deep
COPY requirements-core.txt requirements-server.txt requirements-rag.txt ./
RUN pip install --no-cache-dir -r requirements-core.txt && \
    pip install --no-cache-dir -r requirements-server.txt && \
    pip install --no-cache-dir -r requirements-rag.txt

COPY . .

# Ensure PyMuPDF (fitz) is installed for PDF handling in server.py (in case layer was cached before it was in requirements-server.txt)
RUN pip install --no-cache-dir "pymupdf>=1.24.0"

EXPOSE 7862
ENV PORT=7862
CMD ["python", "server.py"]
