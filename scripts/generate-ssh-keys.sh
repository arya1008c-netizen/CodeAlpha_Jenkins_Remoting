#!/usr/bin/env bash
set -euo pipefail

mkdir -p keys
KEY_PATH="keys/jenkins_agent_ed25519"

if [[ -f "$KEY_PATH" ]]; then
  echo "Keypair already exists at $KEY_PATH"
else
  ssh-keygen -t ed25519 -N "" -f "$KEY_PATH" -C "jenkins-remoting-ssh-agent"
  echo "Generated SSH keypair at $KEY_PATH"
fi

echo ""
echo "Public key (set as JENKINS_SSH_PUBLIC_KEY in .env):"
cat "${KEY_PATH}.pub"
echo ""
echo "Private key (set as JENKINS_SSH_PRIVATE_KEY in .env):"
cat "${KEY_PATH}"
