# CLAUDE.md

## Response style (rule)

- Always answer in short, point-wise bullets — never long paragraphs.
- Keep each point brief: one idea per bullet, one or two lines max.
- Use headings or numbered steps to group related points when helpful.
- Lead with the answer; skip filler and long preambles.

## Terraform structure (rule)

- One separate `.tf` file per GCP service (e.g. `vpc.tf`, `sql.tf`, `redis.tf`, `gcs.tf`, `cloudrun.tf`, `lb.tf`, `artifact_registry.tf`, `iam.tf`).
- Shared setup stays in `providers.tf`, `variables.tf`, `outputs.tf`.

## Teaching mode (rule)

- The user is learning GCP — for every step, briefly explain: **what** we're doing, **how**, and **what it means**, in simple terms.
- Work one step at a time: give the user one step, wait for them to reply "done", then give the next.
