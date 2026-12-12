#!/usr/bin/env bash
set -euo pipefail

: "${JENKINS_URL:?JENKINS_URL is required (e.g. http://jenkins-controller:8080)}"
: "${JENKINS_AGENT_NAME:?JENKINS_AGENT_NAME is required}"
: "${JENKINS_AGENT_WORKDIR:=/home/jenkins/agent}"

if [[ -z "${JENKINS_SECRET:-}" ]]; then
  echo "ERROR: JENKINS_SECRET is empty for agent '${JENKINS_AGENT_NAME}'."
  echo "Retrieve the node secret from Jenkins UI -> Manage Jenkins -> Nodes -> ${JENKINS_AGENT_NAME}, set it in .env, and restart this container."
  exit 1
fi

ARGS=(
  -url "${JENKINS_URL}"
  -name "${JENKINS_AGENT_NAME}"
  -secret "${JENKINS_SECRET}"
  -workDir "${JENKINS_AGENT_WORKDIR}"
)

if [[ "${JENKINS_WEB_SOCKET:-true}" == "true" ]]; then
  ARGS+=(-webSocket)
fi

echo "Starting Jenkins Remoting inbound agent '${JENKINS_AGENT_NAME}' connecting to ${JENKINS_URL}..."
exec jenkins-agent "${ARGS[@]}"
