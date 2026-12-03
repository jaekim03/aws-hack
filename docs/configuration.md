# Configuration / LLM providers

| `LLM_PROVIDER` | Behavior | Requires |
|---|---|---|
| `anthropic` (default) | Graph query runs first, then Claude explains the result | `ANTHROPIC_API_KEY`, `CLAUDE_MODEL` |
| `strands` | Strands agent on Bedrock calls the graph tools | AWS credentials with Bedrock access |
| unavailable | Deterministic Cypher routing | — |

If `python -m venv` fails on macOS, use `uv venv --python 3.12 && uv pip install -r requirements.txt`.
