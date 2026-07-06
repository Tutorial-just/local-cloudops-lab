# Vladimir Local CloudOps Lab

A practical local CloudOps lab demonstrating **Infrastructure as Code**, **configuration management**, **containerized Linux infrastructure**, **CI validation**, **idempotence**, and **configuration drift remediation**.

The project clearly separates infrastructure provisioning from system configuration:

- **Terraform** provisions the infrastructure.
- **Ansible** configures and maintains the Linux nodes.
- **Docker Engine** provides isolated local environments.
- **GitHub Actions** automatically validates Terraform and Ansible changes.

---

## Overview

The lab provisions two Ubuntu-based managed nodes connected to a dedicated Docker network.

Terraform creates the infrastructure, while Ansible transforms the nodes into operational Nginx web servers.

```text
Windows 10
└── WSL 2
    └── Ubuntu 24.04
        │
        ├── Terraform
        │   ├── Builds the managed-node image
        │   ├── Creates the Docker network
        │   ├── Provisions web-01
        │   └── Provisions web-02
        │
        ├── Docker Engine
        │   ├── local-cloudops-lab-web-01
        │   └── local-cloudops-lab-web-02
        │
        └── Ansible
            ├── Installs Nginx
            ├── Deploys personalized content
            ├── Validates Nginx configuration
            ├── Verifies HTTP availability
            └── Remediates configuration drift
```

---

## Technologies

- Terraform
- Ansible
- Docker Engine
- Ubuntu 24.04
- Nginx
- Git
- GitHub Actions
- WSL 2
- Jinja2

---

## Project Objectives

This project demonstrates several CloudOps and DevOps concepts:

- Infrastructure as Code
- Automated infrastructure provisioning
- Configuration management
- Linux administration
- Container networking
- Automated service deployment
- Idempotent configuration
- Configuration drift detection
- Automated remediation
- CI validation
- Infrastructure lifecycle management

---

## Architecture

Terraform provisions:

- one dedicated Docker bridge network;
- one custom Ubuntu-based managed-node image;
- two Linux web nodes;
- local HTTP port mappings.

```text
                     Terraform
                         │
                         ▼
          local-cloudops-lab-network
                         │
              ┌──────────┴──────────┐
              │                     │
              ▼                     ▼
          web-01                  web-02
        Ubuntu 24.04            Ubuntu 24.04
        Port 8081               Port 8082
              │                     │
              └──────────┬──────────┘
                         │
                         ▼
                      Ansible
                         │
              ├── Install Nginx
              ├── Deploy templates
              ├── Validate config
              ├── Start process
              └── Verify HTTP 200
```

---

## Repository Structure

```text
local-cloudops-lab/
├── .github/
│   └── workflows/
│       └── ci.yml
│
├── ansible/
│   ├── inventory/
│   │   └── hosts.ini
│   ├── playbooks/
│   │   └── configure-web.yml
│   ├── templates/
│   │   └── index.html.j2
│   └── ansible.cfg
│
├── docker/
│   └── managed-node/
│       └── Dockerfile
│
├── terraform/
│   ├── main.tf
│   ├── outputs.tf
│   ├── variables.tf
│   ├── versions.tf
│   └── .terraform.lock.hcl
│
├── .gitignore
└── README.md
```

---

## Infrastructure Provisioning with Terraform

Terraform is responsible for creating and maintaining the local infrastructure.

### Initialize Terraform

```bash
cd terraform
terraform init
```

### Format the configuration

```bash
terraform fmt
```

### Validate the configuration

```bash
terraform validate
```

### Preview infrastructure changes

```bash
terraform plan
```

### Apply the infrastructure

```bash
terraform apply
```

Terraform provisions:

- a dedicated Docker network;
- a custom Ubuntu managed-node image;
- `web-01`;
- `web-02`.

---

## Configuration Management with Ansible

Once Terraform has provisioned the infrastructure, Ansible configures the Linux nodes.

The playbook performs the following operations:

- updates the APT package cache;
- installs Nginx;
- deploys a personalized Jinja2 template;
- validates the Nginx configuration;
- starts Nginx when required;
- checks HTTP service availability.

Run the playbook:

```bash
cd ansible
ansible-playbook playbooks/configure-web.yml
```

---

## Managed Nodes

The Ansible inventory contains two managed nodes:

```text
web01
└── local-cloudops-lab-web-01
    └── http://localhost:8081

web02
└── local-cloudops-lab-web-02
    └── http://localhost:8082
```

Ansible communicates with the containers through the Docker connection plugin.

---

## Idempotence

The project demonstrates Ansible idempotence.

The first execution configures the nodes:

```bash
ansible-playbook playbooks/configure-web.yml
```

Running the same playbook again should avoid unnecessary changes when the expected configuration is already present.

Expected behavior:

```text
web01 : changed=0 failed=0
web02 : changed=0 failed=0
```

This demonstrates that the automation converges toward a defined desired state.

---

## Configuration Drift Scenario

The lab includes a practical configuration drift scenario.

### Scenario

1. Terraform provisions the infrastructure.
2. Ansible configures both web nodes.
3. A managed file is manually modified on `web02`.
4. The actual state no longer matches the declared state.
5. Ansible detects the difference.
6. Ansible automatically restores the expected configuration.

The node becomes non-compliant:

```text
web01 ✅ Expected state
web02 ⚠️ Configuration drift
```

---

## Drift Detection

Ansible can inspect the drift without applying changes:

```bash
ansible-playbook playbooks/configure-web.yml \
  --check \
  --diff \
  --limit web02
```

This allows the difference between the current and expected configuration to be reviewed before remediation.

---

## Automated Remediation

To restore the desired configuration:

```bash
ansible-playbook playbooks/configure-web.yml \
  --diff \
  --limit web02
```

Expected result:

```text
Before:
web02 ⚠️ Modified manually

After:
web02 ✅ Desired state restored
```

This demonstrates automated configuration drift remediation.

---

## Local Endpoints

After Terraform provisioning and Ansible configuration:

### Web node 01

```text
http://localhost:8081
```

### Web node 02

```text
http://localhost:8082
```

Each server displays a personalized page showing its Ansible inventory identity.

---

## HTTP Validation

The services can be tested locally:

```bash
curl -I http://localhost:8081
```

```bash
curl -I http://localhost:8082
```

Expected result:

```text
HTTP/1.1 200 OK
Server: nginx
```

---

## CI with GitHub Actions

The repository includes an automated GitHub Actions pipeline.

The workflow runs on:

- pushes to `main`;
- pull requests targeting `main`;
- manual execution.

### Terraform Validation

The CI pipeline performs:

```text
terraform fmt -check
terraform init -backend=false
terraform validate
```

### Ansible Validation

The CI pipeline performs:

```text
Install Ansible
Install community.docker
Run playbook syntax validation
```

The objective is to automatically detect configuration errors before changes are merged.

---

## CI Workflow

```text
Git Push
   │
   ▼
GitHub Actions
   │
   ├───────────────┐
   ▼               ▼
Terraform        Ansible
Validation       Validation
   │               │
   ├── fmt          ├── install dependencies
   ├── init         ├── install Docker collection
   └── validate     └── syntax-check
   │               │
   ▼               ▼
   ✅              ✅
   └───────┬───────┘
           ▼
     Pipeline Passed
```

---

## Security and Repository Hygiene

The project excludes local Terraform artifacts from Git:

```text
.terraform/
*.tfstate
*.tfstate.*
tfplan
*.tfplan
```

The Terraform dependency lock file remains versioned:

```text
.terraform.lock.hcl
```

This helps maintain consistent provider selections across environments.

---

## Key Learning Outcomes

Through this project, I practiced:

- provisioning infrastructure with Terraform;
- managing Docker networks and containers;
- building custom Linux images;
- configuring Linux systems with Ansible;
- deploying Nginx automatically;
- using Jinja2 templates;
- validating services through HTTP checks;
- understanding idempotence;
- simulating configuration drift;
- detecting configuration inconsistencies;
- automatically restoring desired state;
- implementing CI validation with GitHub Actions;
- managing infrastructure code with Git.

---

## Future Improvements

Planned improvements include:

- Prometheus monitoring;
- Grafana dashboards;
- automated health checks;
- reverse proxy integration;
- centralized logging;
- Ansible roles;
- infrastructure security checks;
- automated incident scenarios;
- additional managed Linux nodes;
- service failure simulations.

---

## Author

**Vladimir MELTSOV**

Student in Systems, Networks and Cloud Computing, building practical projects around infrastructure automation, Linux administration, networking, CloudOps and DevOps.
