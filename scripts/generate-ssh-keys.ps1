$ErrorActionPreference = "Stop"

New-Item -ItemType Directory -Force -Path "keys" | Out-Null
$keyPath = "keys/jenkins_agent_ed25519"

if (Test-Path $keyPath) {
  Write-Host "Keypair already exists at $keyPath"
} else {
  ssh-keygen -t ed25519 -N '""' -f $keyPath -C "jenkins-remoting-ssh-agent"
  Write-Host "Generated SSH keypair at $keyPath"
}

Write-Host "`nPublic key (set as JENKINS_SSH_PUBLIC_KEY in .env):"
Get-Content "$keyPath.pub"
