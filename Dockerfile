FROM python:3.12-slim

WORKDIR /app
ENV PYTHONUNBUFFERED=1

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

EXPOSE 8501
CMD ["sh", "-c", "python scripts/seed.py && streamlit run cloud_permission_analyzer/streamlit_app.py --server.address=0.0.0.0 --server.port=8501 --server.headless=true"]
