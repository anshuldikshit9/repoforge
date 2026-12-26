FROM python:3.13-slim
WORKDIR /app
COPY requirements-web.txt .
RUN pip install --no-cache-dir -r requirements-web.txt
COPY repoforge ./repoforge
COPY demo_repository ./demo_repository
RUN useradd --create-home codepilot && mkdir /app/data && chown -R codepilot:codepilot /app
USER codepilot
ENV PORT=7860
EXPOSE 7860
CMD ["sh", "-c", "uvicorn repoforge.web.app:app --host 0.0.0.0 --port ${PORT}"]
