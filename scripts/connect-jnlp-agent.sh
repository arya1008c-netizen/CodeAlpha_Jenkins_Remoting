#!/usr/bin/env bash
set -euo pipefail

# Standalone script to connect a bare-metal/VM Linux machine as a Jenkins Remoting node
JENKINS_URL="${1:?Usage: $0 <JENKINS_URL> <AGENT_NAME> <SECRET>}"
AGENT_NAME="${2:?Usage: $0 <JENKINS_URL> <AGENT_NAME> <SECRET>}"
SECRET="${3:?Usage: $0 <JENKINS_URL> <AGENT_NAME> <SECRET>}"
WORKDIR="${WORKDIR:-$HOME/jenkins-agent}"

mkdir -p "$WORKDIR"
echo "Downloading agent.jar from $JENKINS_URL..."
curl -fsSL "$JENKINS_URL/jnlpJars/agent.jar" -o "$WORKDIR/agent.jar"

echo "Connecting '$AGENT_NAME' via Jenkins Remoting (WebSocket)..."
exec java -jar "$WORKDIR/agent.jar" \
  -url "$JENKINS_URL" \
  -secret "$SECRET" \
  -name "$AGENT_NAME" \
  -workDir "$WORKDIR" \
  -webSocket
