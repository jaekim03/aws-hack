# REST API

```bash
uvicorn cloud_permission_analyzer.api:app --reload
curl -X POST localhost:8000/seed
curl -X POST localhost:8000/ask -H "Content-Type: application/json" \
  -d '{"question":"Can Alice delete production data?"}'
```

| Method | Endpoint | Body |
|---|---|---|
| GET | `/health` | |
| POST | `/seed` | |
| POST | `/collect/aws` | |
| POST | `/ask` | `{"question": "..."}` |
| GET | `/risks/{admin,destructive,escalation,public,trust}` | |
| POST | `/risks/identity` | `{"identity_name": "alice"}` |
| POST | `/policy/explain` | `{"policy_name": "..."}` |
