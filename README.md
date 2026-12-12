# CodeAlpha_Jenkins_Remoting

**CodeAlpha DevOps Internship — Task 2: Jenkins Remoting Project**

A complete **Jenkins Remoting** architecture using **Jenkins Configuration as Code (JCasC)** and **Docker Compose** to connect remote build nodes over **Inbound WebSocket/JNLP** and **SSH**, distribute workloads across architectures, and enforce **node isolation**.

## Architecture

```mermaid
flowchart TB
    Controller["Jenkins Controller (0 Executors, JCasC, Remoting Security)"]

    subgraph SandboxNet["jenkins-sandbox-net (internal: true)"]
        AMD64["inbound-amd64-node (WebSocket / JNLP4)"]
    end

    subgraph ControlNet["jenkins-control-net"]
        ARM64["inbound-arm64-node (Multi-Arch + QEMU)"]
        SSH["ssh-secure-deploy-node (SSH Key Auth)"]
    end

    Controller <-- "WebSocket Remoting" --> AMD64
    Controller <-- "WebSocket Remoting" --> ARM64
    Controller <-- "SSH Remoting (Port 22)" --> SSH
```

## Project Structure

```text
CodeAlpha_Jenkins_Remoting/
├── docker-compose.yml                   # Controller + 3 isolated remote agents + networks
├── .env.example                         # Environment variables template
├── controller/
│   ├── Dockerfile                       # Custom Jenkins LTS controller with plugins & JCasC
│   ├── plugins.txt                      # JCasC, SSH Slaves, Role Strategy, Job Restrictions
│   └── casc.yaml                        # Declarative controller, security, and node definitions
├── agents/
│   ├── inbound-linux/                   # Inbound WebSocket/JNLP agent (amd64 sandbox)
│   ├── multiarch-agent/                 # Inbound agent with aarch64 cross-compiler & QEMU
│   └── ssh-agent/                       # SSH-based isolated deployment agent
├── pipelines/
│   ├── Jenkinsfile.distributed          # Parallel load distribution across remote nodes
│   ├── Jenkinsfile.isolated             # Sandbox build -> stash -> secure-deploy isolation
│   └── Jenkinsfile.multiarch            # Cross-compile & run ARM64 binary via QEMU
├── scripts/
│   ├── generate-ssh-keys.sh / .ps1      # Ed25519 SSH key generator for ssh-agent
│   └── connect-jnlp-agent.sh / .ps1     # Connect any external VM/laptop via agent.jar
└── docs/
    └── security-node-isolation.md       # Detailed node isolation & hardening guide
```

## Quick Start (Docker Compose Lab)

1. **Generate SSH keys for `ssh-secure-deploy-node`**:
   - Linux/macOS: `./scripts/generate-ssh-keys.sh`
   - Windows PowerShell: `.\scripts\generate-ssh-keys.ps1`
2. **Create `.env` from `.env.example`** and set `JENKINS_ADMIN_PASSWORD`, `JENKINS_SSH_PUBLIC_KEY`, and `JENKINS_SSH_PRIVATE_KEY`.
3. **Start the Jenkins Controller** first so JCasC provisions the inbound nodes:
   ```bash
   docker compose up -d --build jenkins-controller jenkins-ssh-agent
   ```
4. **Retrieve Inbound Agent Secrets**:
   - Open `http://localhost:8080` and log in.
   - Go to **Manage Jenkins > Nodes**, click `inbound-amd64-node` and `inbound-arm64-node`, copy each node's secret into `.env` (`INBOUND_AMD64_SECRET` and `INBOUND_ARM64_SECRET`).
5. **Start the Inbound Agents**:
   ```bash
   docker compose up -d --build jenkins-inbound-amd64 jenkins-inbound-arm64
   ```

## Connecting a Standalone Physical/VM Node (No Docker)

To connect another machine (Windows, Linux, or Raspberry Pi/ARM64) directly to Jenkins using `agent.jar`:

- **Linux/macOS**:
  ```bash
  ./scripts/connect-jnlp-agent.sh http://<controller-ip>:8080 inbound-arm64-node <SECRET>
  ```
- **Windows PowerShell**:
  ```powershell
  .\scripts\connect-jnlp-agent.ps1 -JenkinsUrl "http://<controller-ip>:8080" -AgentName "inbound-amd64-node" -Secret "<SECRET>"
  ```

## Security & Node Isolation

See [docs/security-node-isolation.md](docs/security-node-isolation.md) for details on:
- Zero executors on the controller (`numExecutors: 0`)
- `remotingSecurity.enabled: true` (Agent-to-Controller Access Control)
- Internal Docker network isolation (`jenkins-sandbox-net`)
- Dropped Linux capabilities (`cap_drop: ALL`, `no-new-privileges`)
- Pipeline-level `sandbox` vs. `secure-deploy` isolation
