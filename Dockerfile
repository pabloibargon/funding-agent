FROM python:3.12-slim-bookworm AS base
COPY --from=ghcr.io/astral-sh/uv:0.11.7 /uv /usr/local/bin/uv
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1 \
    PYTHONPATH=/opt/crawlstr/src:/opt/funding-agent/src \
    STREAMLIT_BROWSER_GATHER_USAGE_STATS=false
WORKDIR /opt/funding-agent
COPY crawlstr/pyproject.toml /opt/crawlstr/
COPY funding-agent/pyproject.toml funding-agent/uv.lock ./
RUN useradd --create-home --uid 10001 funding && mkdir workflows /home/funding/.cache && \
    chown funding:funding workflows /home/funding/.cache
ENTRYPOINT ["python", "/opt/start.py"]

FROM base AS crawler
ENV PLAYWRIGHT_BROWSERS_PATH=/opt/browsers PATH="/opt/funding-agent/.venv/bin:$PATH"
RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --frozen --no-dev --no-install-local && \
    apt-get update && apt-get install -y --no-install-recommends libatomic1 libgomp1 && \
    python -m playwright install --with-deps --only-shell chromium && \
    rm -rf /var/lib/apt/lists/*
COPY crawlstr/src /opt/crawlstr/src
COPY funding-agent/src ./src
COPY docker/start.py /opt/start.py
USER funding
CMD ["crawl"]

FROM base AS app
# The UI and the questionnaire only need the model clients.
RUN --mount=type=cache,target=/root/.cache/uv \
    uv export --frozen --no-dev --no-emit-local --prune torch --prune gliner2 -o /tmp/ui.txt && \
    uv pip install --system -r /tmp/ui.txt
COPY crawlstr/src /opt/crawlstr/src
COPY funding-agent/src ./src
COPY docker/start.py /opt/start.py
USER funding
EXPOSE 8501
CMD ["app"]
