# Create a network
docker network create wiki-network

# Run Postgres on the network
docker run --name wiki-postgres \
  --network wiki-network \
  -e POSTGRES_USER=wikiuser \
  -e POSTGRES_PASSWORD=wikisecret \
  -e POSTGRES_DB=wikidb \
  -p 5432:5432 -d postgres:16

# Run your FastAPI app on the same network
docker run --rm -p 8000:8000 \
  --network wiki-network \
  -e DB_USER=wikiuser \
  -e DB_PASSWORD=wikisecret \
  -e DB_HOST=wiki-postgres \
  -e DB_PORT=5432 \
  -e DB_NAME=wikidb \
  wiki-fastapi:latest \
  uvicorn app.main:app --host 0.0.0.0 --port 8000
