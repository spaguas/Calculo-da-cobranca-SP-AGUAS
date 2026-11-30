FROM python:3.12-slim

LABEL maintainer="SP-ÁGUAS" \
      description="Simulador da cobrança pelo uso da água no Estado de São Paulo (SP-ÁGUAS)"

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    STREAMLIT_SERVER_PORT=8501 \
    STREAMLIT_SERVER_ADDRESS=0.0.0.0 \
    STREAMLIT_SERVER_HEADLESS=true \
    STREAMLIT_SERVER_BASE_URL_PATH=/calculadora-siscob \
    STREAMLIT_SERVER_ENABLE_CORS=true \
    STREAMLIT_SERVER_ENABLE_XSRF_PROTECTION=true \
    STREAMLIT_BROWSER_GATHER_USAGE_STATS=false \
    STREAMLIT_CLIENT_SHOW_ERROR_DETAILS=false \
    STREAMLIT_CLIENT_TOOLBAR_MODE=minimal \
    SP_AGUAS_LOTE_SISCOB=0 \
    SP_AGUAS_COMPARACAO_URBANA=1 \
    SP_AGUAS_PARCELAS_RURAIS=1 \
    SP_AGUAS_SOMENTE_RURAL=0

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --gid 1000 appuser \
    && useradd --uid 1000 --gid appuser --shell /bin/bash --create-home appuser

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY --chown=appuser:appuser .streamlit/ ./.streamlit/
COPY --chown=appuser:appuser app.py motor_calculo.py SP-Águas---Colorido.png ./

USER appuser

EXPOSE 8501

HEALTHCHECK --interval=30s --timeout=10s --start-period=15s --retries=3 \
    CMD curl --fail --silent "http://localhost:${STREAMLIT_SERVER_PORT:-8501}${STREAMLIT_SERVER_BASE_URL_PATH:-/calculadora-siscob}/_stcore/health" || exit 1

CMD ["streamlit", "run", "app.py"]
