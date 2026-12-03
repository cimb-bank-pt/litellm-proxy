# litellm-proxy (aix-infra-litellm)

Central model gateway (pack ADR 2). Official LiteLLM image (`v1.108.4`) + `config.yaml`.
Manifest: `AIPC/cloudrun-athena-dev/aix-infra-litellm/service.yaml` (internal ingress).

Agents reach models only through this gateway. Agent accounts have no Vertex AI
role; only the gateway account (`sa-athena-litellm-dev`) calls Vertex AI.

## Models

| Name (what keys may call) | Real model | Region |
| --- | --- | --- |
| `gemini-3.5-flash-sg` | `vertex_ai/gemini-3.5-flash` | asia-southeast1 |
| `text-embedding-005-sg` | `vertex_ai/text-embedding-005` | asia-southeast1 |

No Gemini model runs in asia-southeast2 (checked 25 Nov 2026).

## Guardrail (not on yet)

Model Armor is off for now (team decision, 30 Nov 2026: the pipeline first).
To turn it on: set `enable_model_armor = true` in the foundation Terraform
(template `athena-model-armor` in asia-southeast1, `roles/modelarmor.user` for
the gateway account), then add this block to `config.yaml`:

```yaml
guardrails:
  - guardrail_name: model-armor
    litellm_params:
      guardrail: model_armor
      mode: [pre_call, post_call]
      default_on: true
      template_id: "athena-model-armor"
      project_id: "devx-cimb-ct-poc"
      location: "asia-southeast1"
```

## Keys

| Key | Holder | Made by |
| --- | --- | --- |
| Master key (`LITELLM_MASTER_KEY`, secret `litellm-master-key`) | Gateway admin only | `iac/gcp-secrets.sh` |
| `<agent>-<env>` (secret `litellm-key-<agent>-<env>`) | The agent | Agent Terraform → key job |
| Eval judge key (secret `litellm-key-ct-eval-judge`) | Control Tower eval runner | Key job |
| Viewer key (secret `litellm-ct-viewer-key`, role `proxy_admin_viewer`) | Control Tower sanity job | Key job |

`DATABASE_URL` (secret, Cloud SQL `athena-litellm-pg`) turns on virtual keys,
budgets and spend logs.

## Local run

```bash
docker build -t aix-infra-litellm .
docker run -p 4000:4000 -e LITELLM_MASTER_KEY=sk-local \
  -v ~/.config/gcloud:/root/.config/gcloud:ro aix-infra-litellm
curl -s localhost:4000/health/liveliness
```

Without `DATABASE_URL` the proxy has no virtual keys or spend logs.
