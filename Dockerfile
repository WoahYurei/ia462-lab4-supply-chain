# IA 462 Lab 4 - digest-pinned base image
FROM python:3.11-slim@sha256:7032841967d07aa3353905945dc186901c89b6b319c61425f4439f677a4a8a34

LABEL maintainer="student@emich.edu"
LABEL description="IA 462 Lab 4 - Supply-Chain-Hardened App"

# Patch vulnerable operating system package
RUN apt-get update && \
    apt-get install -y --no-install-recommends libzstd1=1.5.7+dfsg-1+deb13u1 && \
    rm -rf /var/lib/apt/lists/*

RUN groupadd --system appgroup && \
    useradd --system --gid appgroup --home /app --shell /usr/sbin/nologin appuser

WORKDIR /app
COPY --chown=appuser:appgroup requirements.lock ./requirements.txt
RUN pip install --no-cache-dir --require-hashes -r requirements.txt

# Remove unnecessary build tooling and vulnerable vendored packages
RUN pip uninstall -y setuptools

COPY --chown=appuser:appgroup app/ ./app/

USER appuser
EXPOSE 5000
CMD ["python3", "app/app.py"]