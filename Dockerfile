FROM python:3.13-slim AS build
WORKDIR /app
RUN pip install --no-cache-dir uv==0.11.23
COPY pyproject.toml uv.lock README.md LICENSE ./
COPY src/ src/
RUN uv sync --locked --no-dev --no-editable --python /usr/local/bin/python

FROM python:3.13-slim
COPY --from=build /app/.venv /app/.venv
# Rasterio's GDAL library needs Expat, which the slim image omits.
RUN apt-get update && apt-get install -y --no-install-recommends libexpat1 \
    && rm -rf /var/lib/apt/lists/*
ENV EARTHLAPSE_CACHE=/data/cache EARTHLAPSE_OUT=/data/timelapses
RUN useradd --home-dir /data --create-home --uid 10001 earthlapse
USER earthlapse
EXPOSE 8765
ENTRYPOINT ["/app/.venv/bin/earthlapse", "web", "--host", "0.0.0.0", "--port", "8765", "--no-browser"]
CMD ["--allowed-host", "localhost"]
