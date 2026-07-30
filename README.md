# Weather Service Project — EC2 behind an ALB

A small AWS web service, provisioned with Terraform. An EC2 instance runs a 
HTTP service that returns the current weather for any given location from
[wttr.in](https://wttr.in). Traffic reaches the instance only through an
Application Load Balancer.

```
Internet ──HTTP:80──▶ Application Load Balancer ──HTTP:80──▶ EC2 (Amazon Linux 2023)
                      (public subnets, all AZs)              weather service → wttr.in/Helsinki
```

`curl http://<alb-dns-name>` returns the current
weather sourced from `wttr.in/Helsinki`.

## Architecture

| Resource | Purpose |
|---|---|
| `aws_lb` | Internet-facing entry point, spread across the default VPC's public subnets |
| `aws_lb_target_group` + `aws_lb_listener` | Forwards HTTP :80 to the instance; health check on `/` |
| `aws_instance` | Amazon Linux 2023, runs the weather service on :80 |
| `aws_security_group.alb` | Allows HTTP :80 from the internet |
| `aws_security_group.ec2` | Allows HTTP :80 **only from the ALB security group** |
| `aws_iam_role` + `instance profile` | `AmazonSSMManagedInstanceCore`, for SSM Session Manager access (no SSH) |

Design choices:
- **Default VPC / subnets** are used (via data sources) to keep the stack minimal
  — no custom VPC and no NAT gateway (not included on the free tier)
- **No SSH.** Instance access is via **SSM Session Manager**, so the instance
  needs no inbound rule other than the ALB one.
- **AMI is set via the `ami_id` variable** — pin an Amazon Linux 2023 AMI for
  `var.region` (AMI ids are region-specific). The `user_data` script assumes
  Amazon Linux 2023 (`dnf`, `nginx`).
- IMDSv2 required, encrypted gp3 root volume.

### How the EC2 instance retrieves the data

The instance's `user_data` script (`user_data.sh.tftpl`) installs nginx and cron,
writes a small nginx config, and drops a refresh script that fetches
`https://wttr.in/Helsinki` into the web root (`/usr/share/nginx/html/index.html`).
The script runs once at boot and a cron job re-runs it every 10 minutes to keep the
weather current. nginx serves the file on port 80, so the ALB health check on `/`
just reads a static file and does not depend on wttr.in per request.

## Prerequisites

- An AWS account with credentials configured with `aws configure`.
- A named AWS CLI profile called `assignment` — the provider (`aws_profile` default)
  and the S3 backend (`backend.tf`) both use it: `aws configure --profile assignment`.
- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.3.
- To use the SSM bonus: the AWS CLI and the
  [Session Manager plugin](https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager-working-with-install-plugin.html).
- **Remote state (optional):** `backend.tf` configures an S3 backend. The state
  bucket must already exist — `terraform init` does **not** create it. Create it
  first (e.g. `aws s3 mb s3://<your-bucket> --region us-west-2 --profile assignment`) and set the name
  in `backend.tf`.  
  To use local state instead, just delete `backend.tf`.

## AWS region

Default: **`us-west-2`**.  
Override with `-var="region=..."` if needed.

## AMI

Set the `ami_id` variable to an Amazon Linux 2023 AMI in your region. Get the
current one for us-west-2 with:

```bash
aws ssm get-parameter \
  --name /aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64 \
  --region us-west-2 --query Parameter.Value --output text --profile assignment
```

Put the returned `ami-...` id in the `ami_id` default in `variables.tf` (or pass
`-var="ami_id=ami-..."`). AMI ids are region-specific.

## Terraform commands

The config includes a guardrail: it only runs if the selected workspace is named
`<aws_profile>-<region>` (default: `assignment-us-west-2`). This prevents applying
to the wrong account or region.

```bash
terraform init
terraform workspace new assignment-us-west-2   # first time (later: terraform workspace select assignment-us-west-2)
terraform plan
terraform apply                                # confirm with "yes"
```

After `apply`, Terraform prints the ALB DNS name. Give the target ~1–2 minutes to
become healthy, then:

```bash
curl http://<alb-dns-name>
```

Connect to the instance with SSM:

```bash
aws ssm start-session --target <instance-id> --region us-west-2 --profile assignment
```

Tear everything down:

```bash
terraform destroy   # confirm with "yes"
```

## Cost

- One `t3.micro` instance and one ALB. The ALB accrues a small hourly cost, so
  **destroy the stack after the demo**.
- No NAT gateway, no extra paid services.

## Variables

| Name | Default | Description |
|---|---|---|
| `region` | `us-west-2` | AWS region |
| `project_name` | `weather-service` | Name prefix for resources and tags |
| `instance_type` | `t3.micro` | EC2 instance type |
| `weather_location` | `Helsinki` | Location queried on wttr.in |
