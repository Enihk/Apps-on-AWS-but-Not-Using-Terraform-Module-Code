# Dashboard & Counting Service — AWS Infrastructure (No Module Using)


## Traffic Flow
```
User → Internet → Dashboard (port 8080) → Counting (port 8080, internal only)
```
- Users **cannot** reach the Counting service directly — only the Dashboard can.
- Dashboard SSHs into the Counting instance using a key-pair.

---

## Key Components

| Resource | Details |
|---|---|
| VPC | `172.16.0.0/16`, region `ap-southeast-1` |
| Dashboard EC2 | Public subnet, public IP, port 8080 + 22 open to `0.0.0.0/0` |
| Counting EC2 | Private subnet, no public IP, port 8080 + 22 open to Dashboard SG only |
| NAT Gateway | Allows Counting instance to pull packages from internet at boot |
| Key Pair | Auto-generated; private key injected into Dashboard's boot script |

---

## Scripts

- **`counting.sh`** — Downloads and runs `counting-service` binary as a systemd service on port 8080.
- **`dashboard.sh`** — Writes the SSH private key to disk, then runs `dashboard-service` binary pointing at `http://<counting_private_ip>:8080`.

---

## Quick Start

```bash
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply

# Get dashboard URL
terraform output dashboard_public_ip
# Visit: http://<ip>:8080
```

---

## Outputs

| Output | Description |
|---|---|
| `dashboard_public_ip` | Access the dashboard in browser |
| `counting_private_ip` | Internal IP of counting service |
| `private_key_openssh` | SSH key (sensitive — use `-raw` flag) |