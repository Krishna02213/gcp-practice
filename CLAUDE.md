# CLAUDE.md

## Response style (rule)

- Always answer in short, point-wise bullets — never long paragraphs.
- Keep each point brief: one idea per bullet, one or two lines max.
- Use headings or numbered steps to group related points when helpful.
- Lead with the answer; skip filler and long preambles.

## Terraform structure (rule)

- One separate folder per GCP service inside `terraform/` (e.g. `vpc/`, `sql/`, `redis/`, `bucket/`, `cloudrun/`, `load-balancer/`, `iam/`).
- Each folder has its own state: same GCS bucket, different `prefix` (`gcp-practice/<folder>`).
- Each folder has `main.tf`, `provider.tf`, `variables.tf`, `outputs.tf`, plus `remote.tf` if it reads other folders' outputs (`terraform_remote_state`).
- Run Terraform inside a service folder, never in `terraform/` itself.

## Teaching mode (rule)

- The user is learning GCP — for every step, briefly explain: **what** we're doing, **how**, and **what it means**, in simple terms.
- Work one step at a time: give the user one step, wait for them to reply "done", then give the next.
