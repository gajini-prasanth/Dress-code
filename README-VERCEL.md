# DressGuard AI deployment on Vercel

## Deployment shape

Vercel serves the Flutter Web client from `dressguard-mobile`. The existing Spring Boot API and FastAPI/YOLO service remain separate services. Vercel is not a suitable host for the long-running Spring Boot process or a GPU-based YOLO worker.

## 1. Deploy the Flutter Web app

1. Import `gajini-prasanth/Dress-code` in Vercel.
2. Keep the project Root Directory at the repository root.
3. Set the Build Command to the value in `vercel.json`, or leave it to the config file.
4. Set Output Directory to `dressguard-mobile/build/web`.
5. Add the environment variables below and deploy.

Required Vercel environment variables:

- `API_BASE_URL`: public HTTPS base URL of the deployed Spring Boot API, e.g. `https://api.example.com`.
- `AI_SERVICE_URL`: public HTTPS base URL of the deployed FastAPI service, e.g. `https://ai.example.com`.

These are build-time Dart defines. Do not put database credentials, JWT signing keys, or other secrets in Flutter Web variables. Every variable embedded in a browser build is public.

## 2. Deploy the Spring Boot API separately

Use a container-capable host that supports a persistent Java process. Build from `dressguard-backend` using:

```bash
mvn -B clean package -DskipTests
java -jar target/dressguard-backend-1.0.0.jar
```

Configure environment variables on that host:

- `PORT` (the host-provided port)
- `DB_HOST`
- `DB_PORT` (usually 3306)
- `DB_NAME` = `dressguard_ai`
- `DB_USER`
- `DB_PASSWORD`
- `JWT_SECRET` (random Base64-encoded secret of at least 32 bytes)
- `AI_SERVICE_URL` (FastAPI public HTTPS URL)
- `UPLOAD_DIR` (persistent volume path)
- `SPRING_JPA_HIBERNATE_DDL_AUTO` = `validate` after importing the schema

The MySQL server must be reachable from the API host. XAMPP running on your laptop at `localhost` is not reachable from Vercel or another cloud host. Keep the existing `dressguard_ai` database name and import `database/schema.sql` into the remote MySQL instance if this is a cloud deployment. Do not expose MySQL port 3306 to the public internet. Prefer a private network or tightly allowlisted TLS connection.

## 3. Deploy the Python AI service separately

Use a container/GPU-capable service for production AI inference. Set:

- `PORT` to the port provided by the host
- `WEIGHTS_PATH` to the mounted model file path
- `RESULTS_DIR` to persistent object storage or a mounted persistent volume

The current AI service saves annotated images to local disk. A serverless filesystem is ephemeral, so configure persistent/object storage before relying on evidence URLs.

## 4. CORS and JWT

Allow only the deployed Flutter Web origin in the backend CORS configuration. Use HTTPS for all public services. Rotate the JWT secret before production and change the seeded demo passwords. Disable public signup or restrict it to an administrator-controlled workflow.

## 5. Local smoke tests

From `dressguard-mobile`:

```bash
flutter pub get
flutter analyze
flutter test
flutter build web --release --dart-define=API_BASE_URL=http://localhost:8080 --dart-define=AI_SERVICE_URL=http://localhost:8000
```

From `dressguard-backend`:

```bash
mvn -B clean verify
```

From `dressguard-ai`:

```bash
python -m pip install -r requirements.txt
python -m compileall app
```
