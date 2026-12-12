# Security & Node Isolation Architecture

This project implements defense-in-depth for Jenkins Remoting across the controller, network layer, container runtime, and pipeline definitions.

## 1. Zero Executors on Controller

In `controller/casc.yaml`:
- `numExecutors: 0`
- `mode: EXCLUSIVE`

Builds never execute inside the Jenkins Controller process, preventing untrusted pipeline code from reading `$JENKINS_HOME/secrets/` or credentials directly from the controller filesystem.

## 2. Agent-to-Controller Access Control

`controller/casc.yaml` enables:

```yaml
remotingSecurity:
  enabled: true
```

This enforces Jenkins Remoting security rules so agents cannot invoke arbitrary controller-side file operations or read controller secrets over the remoting channel.

## 3. Trust-Zone & Network Isolation

`docker-compose.yml` separates agents into two Docker bridge networks:
- `jenkins-sandbox-net` (`internal: true`): Hosts `jenkins-inbound-amd64` (`sandbox` label). Because it is an internal network, untrusted builds have no outbound internet access and cannot reach deployment targets.
- `jenkins-control-net`: Hosts `jenkins-ssh-agent` (`secure-deploy` label) and `jenkins-inbound-arm64`.

## 4. Container Hardening on Agents

All remote agent containers in `docker-compose.yml` run as non-root `jenkins` users with:
- `security_opt: ["no-new-privileges:true"]`
- `cap_drop: ["ALL"]` on inbound agents

## 5. Pipeline-Level Node Isolation

`pipelines/Jenkinsfile.isolated` demonstrates splitting untrusted and privileged stages:
1. Build & test run on `agent { label 'sandbox' }` with no deployment credentials.
2. Artifacts pass via `stash` / `unstash`.
3. Deployment runs strictly on `agent { label 'secure-deploy' }`.
