# Cloud Permission Risk Analyzer

**Ask a plain-English question about AWS IAM, like *"Can Alice delete production data?"*, and get back the exact permission chain that allows it, plus a least-privilege fix.**

Built at an AWS hackathon (May 2026) · Python · Neo4j · Claude API · AWS Bedrock (Strands) · FastAPI · Streamlit

![Demo](docs/demo.gif) <!-- TODO: 10–15s GIF: ask the question → path appears → fix recommended -->

---

## The problem

IAM permissions are spread across users, groups, roles, inline and managed policies, and trust relationships. A single risky path, such as *user → group → role that can `iam:PassRole` → Lambda role with `s3:DeleteObject` on prod*, never shows up when you read any one policy. It only appears when you follow the whole chain.

## How it works

```mermaid
flowchart LR
    A[AWS IAM<br/>boto3, read-only] --> B[Normalizer]
    S[Seeded demo graph] --> B
    B --> G[(Neo4j<br/>permission graph)]
    Q[Natural-language question] --> L[LLM layer<br/>Claude / Strands on Bedrock]
    L -- approved read-only tools --> R[Cypher risk detectors]
    R --> G
    R --> L
    L --> O[Permission chain + explanation + fix]
```

1. **Model IAM as a graph.** Identities, policies, statements, actions and resources become nodes. `MEMBER_OF`, `CAN_ASSUME`, `CAN_PASS_ROLE` and similar links become edges.
2. **Detect risk with Cypher.** Five detectors cover admin access, destructive actions, privilege escalation, public exposure and risky trust relationships, with multi-hop traversal up to 5 hops.
3. **Explain with an LLM.** Claude (or a Strands agent on Bedrock) runs the graph queries through a fixed set of read-only tools, then writes the finding up as a short security review.

**Example output** for *"Can Alice delete production data?"*:

```text
alice → Developers → DeployRole → LambdaAdminRole → s3:DeleteObject → arn:aws:s3:::prod-bucket/*
```

> Fix: scope `sts:AssumeRole` on DeployRole, restrict `iam:PassRole` to specific roles, and remove `s3:DeleteObject` on production resources.

## Engineering highlights

- **Graph-native analysis.** Escalation paths are found by traversing the graph, not by matching individual policies against rules.
- **Guardrailed LLM.** The agent can only call allow-listed tools, and free-form Cypher is rejected unless it is read-only (`MATCH`/`RETURN`/…).
- **Graceful degradation.** If no LLM provider is available, the app falls back to deterministic Cypher routing, so the demo never breaks.
- **Pluggable providers.** The Claude API and the Strands/Bedrock agent are switched with one environment variable.
- **Real-account ready.** An optional collector ingests a live AWS account using read-only IAM permissions.

## My role

<!-- TODO: team project — state what YOU built, e.g. "Designed the graph model and wrote the Cypher risk detectors; built the Streamlit UI; fixed macOS compatibility." -->

## Quick start

Requires [Docker](https://docs.docker.com/get-docker/).

```bash
docker compose up
```

Open http://localhost:8501. For Claude-generated explanations, first create a `.env` from `.env.example` and set `ANTHROPIC_API_KEY`. Without a key, the app falls back to deterministic graph answers.

## Documentation

- [Configuration & LLM providers](docs/configuration.md)
- [REST API](docs/api.md)
- [Graph model](docs/graph-model.md)
- [Collecting from a real AWS account](docs/aws-collection.md)

## Project structure

```
cloud_permission_analyzer/
  risk_queries.py     # Cypher risk detectors
  strands_agent.py    # LLM routing + tool definitions
  aws_collector.py    # boto3 IAM ingestion
  graph_model.py      # node/edge schema
  api.py              # FastAPI
  streamlit_app.py    # UI
scripts/              # seed.py, collect_aws.py
```

## What I'd do next

<!-- TODO: optional, but recruiters like it. E.g. SCP/permission-boundary support, condition-key evaluation, tests + CI. -->

## Team

<!-- TODO: list teammates with GitHub links, e.g. [@RaehyungLee](https://github.com/RaehyungLee) -->

Questions or feedback: open an issue, or reach me at <!-- TODO: LinkedIn / email -->.

## License

<!-- TODO: add a LICENSE file (e.g. MIT) and link it: [MIT](LICENSE) -->
