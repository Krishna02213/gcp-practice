# GCP Practice: Cloud Run with a Load Balancer, SQL, Redis and a Bucket

A small test app on Google Cloud, reachable at `https://krishnasenportfolio.win`.

- **Infrastructure** is built with **Terraform** (setup written as code, not clicked in the console).
- **App updates** are deployed by **GitHub Actions** (CI/CD).
- The app has no real features. Its `/test` page exists to prove that every connection works.

## How it works

**When a visitor opens the site:**

```
Browser → Cloudflare DNS → Load balancer (HTTPS) → Cloud Run (the app)
                                                      ├→ Cloud SQL (rows)
                                                      ├→ Redis (counter)
                                                      └→ Bucket (files)
```

**When the app code changes:**

```
git push → GitHub Actions → build image → Artifact Registry → Cloud Run (new version live)
```

## GCP services and their AWS equivalents

| GCP | AWS | Used for |
|---|---|---|
| Cloud Run | ECS / Fargate | Runs the app container |
| Cloud Load Balancing | ALB | Public entry point with HTTPS |
| Cloud SQL | RDS | PostgreSQL database |
| Memorystore | ElastiCache | Redis |
| Cloud Storage | S3 | Files |
| Artifact Registry | ECR | Docker images |
| Secret Manager | Secrets Manager | Database password |

## What we built, step by step

### Part 1: Getting ready

**1. Gave Terraform access to GCP**
- Ran `gcloud auth application-default login`.
- Terraform uses its own sign-in, separate from the normal `gcloud` one.

**2. Created the project folders and GitHub repo**
- `terraform/` holds the infrastructure code, with one folder per service.
- `app/` holds the app code.
- `.github/workflows/` holds the deploy pipeline.

**3. Created a bucket for Terraform's state file**
- A state file is Terraform's record of what it has built.
- Each service folder has its own state file in this bucket.
- This bucket was made by hand, because Terraform needs it before it can start.

**4. Turned on the GCP APIs** (`apis/`)
- A GCP service can't be used until its API is enabled.

### Part 2: Infrastructure

**5. Private network** (`vpc/`)
- A VPC is a private network inside Google Cloud.
- The subnet is in Mumbai (`asia-south1`).
- A private link (peering) lets Cloud SQL and Redis use private IPs only, so the internet can't reach them.

**6. Database** (`sql/`, `secrets/`)
- PostgreSQL 16 on Cloud SQL, with a private IP only.
- The password is random and kept in Secret Manager, so it never appears in the code.

**7. Redis** (`redis/`)
- Very fast in-memory storage, often used for counters, caching and sessions.
- Also private IP only.

**8. File bucket** (`bucket/`)
- Stores the files the app uploads. Public access is blocked.

**9. Image registry and Cloud Run's identity** (`artifact-registry/`, `iam/`)
- Artifact Registry stores the app's Docker images.
- A service account is the identity Cloud Run runs as.
- It can only read the database password and use the app bucket. This is called **least privilege**.

### Part 3: The app

**10. Wrote the test app and pushed the first image by hand**
- `/` says the app is running.
- `/health` returns `ok`.
- `/test` writes to SQL, Redis and the bucket, then reports the results.
- Cloud Run needs an image before it can be created, so only the first one was pushed by hand.
- The image is built for `linux/amd64`, which Cloud Run needs. Macs with Apple chips build for ARM by default.

**11. Deployed to Cloud Run** (`cloudrun/`)
- Cloud Run runs the container, with no servers to manage.
- It connects to the VPC to reach SQL and Redis.
- It scales from 0 to 3 copies, and drops to zero when idle.

### Part 4: Load balancer and domain

**12. Created the load balancer** (`load-balancer/`)
- It is the main gate of the site, with a fixed public IP.
- Google provides a free SSL certificate that renews automatically.
- `http://` requests are redirected to `https://`.

**13. Pointed the domain at the load balancer**
- Added an `A` record in Cloudflare with the load balancer's IP.
- It is set to **DNS only** (grey cloud), so Google can check the domain and issue the certificate.

### Part 5: Automatic deploys

**14. Let GitHub log in to GCP without keys** (`github-actions/`)
- This uses **Workload Identity Federation**.
- GitHub shows Google a short-lived signed token, and Google gives back temporary access.
- Only this repo is trusted, and no key is stored in GitHub.

**15. Wrote the pipeline** (`.github/workflows/deploy.yml`)
- It runs on a push to `main` that changes `app/` or the workflow file.
- It logs in, builds the image, pushes it, and deploys it to Cloud Run.

### Part 6: Security and testing

**16. Closed direct access to Cloud Run**
- The direct `run.app` URL now returns 404.
- Public visitors must come through the load balancer.

**17. Waited for the SSL certificate**
- This took about 70 minutes after the certificate was created.

**18. Tested everything through the domain**
- `/test` returned `"all_ok": true`.

## What `/test` saves

| Service | What is saved on each visit | What a real app would store |
|---|---|---|
| Cloud SQL | One row in the `visits` table | Users, orders, posts |
| Redis | Adds 1 to `visit_count` | Sessions, cached pages |
| Bucket | One small text file in `visits/` | Photos, PDFs, uploads |

Try it:

```
curl https://krishnasenportfolio.win/test
```

## Problems we hit and how we fixed them

| Problem | Fix |
|---|---|
| Terraform sign-in failed with "scope not consented" | Ran it again and ticked the Google Cloud permission box |
| Terraform said "No configuration files" | Ran it from the folder that holds the `.tf` files |
| Docker could not build the image | Started Docker Desktop first |
| An old `CNAME` record was using the root domain | Deleted it, then added the `A` record |
| The SSL certificate stayed on `PROVISIONING` | Checked the DNS and load balancer setup, then waited |

## Files

Each service has its own folder and its own state, so a change to one can't affect the others by accident.
The folders are listed in the order to apply them, because later ones read values from earlier ones.

| Folder | What it does | Reads values from |
|---|---|---|
| `terraform/apis/` | Enables the GCP APIs | - |
| `terraform/vpc/` | Private network | - |
| `terraform/artifact-registry/` | Docker image storage | - |
| `terraform/bucket/` | File bucket | - |
| `terraform/secrets/` | Database password in Secret Manager | - |
| `terraform/sql/` | PostgreSQL database | `vpc`, `secrets` |
| `terraform/redis/` | Redis | `vpc` |
| `terraform/iam/` | Cloud Run's identity and permissions | `secrets`, `bucket` |
| `terraform/cloudrun/` | The Cloud Run service | `vpc`, `artifact-registry`, `bucket`, `secrets`, `sql`, `redis`, `iam` |
| `terraform/load-balancer/` | Load balancer and SSL certificate | `cloudrun` |
| `terraform/github-actions/` | Keyless login for GitHub Actions | `artifact-registry`, `iam`, `cloudrun` |
| `app/` | App code and Dockerfile | |
| `.github/workflows/deploy.yml` | Build and deploy pipeline | |

Inside each Terraform folder:

| File | What it does |
|---|---|
| `main.tf` | The resources |
| `provider.tf` | Terraform setup and where this folder's state is stored |
| `variables.tf` | Settings such as project and region |
| `outputs.tf` | Values other folders can read |
| `remote.tf` | Reads other folders' outputs (only where needed) |

To change one service, for example Redis:

```
cd terraform/redis
terraform init
terraform plan
terraform apply
```

## Cleaning up

Cloud SQL, Redis and the load balancer cost money while they exist. To delete what Terraform built, run `terraform destroy` inside each folder in **reverse order**:

`github-actions` → `load-balancer` → `cloudrun` → `iam` → `redis` → `sql` → `secrets` → `bucket` → `artifact-registry` → `vpc` → `apis`

Then remove by hand:
- the Terraform state bucket
- the Cloudflare `A` record
