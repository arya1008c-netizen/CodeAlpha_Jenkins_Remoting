param(
  [Parameter(Mandatory = $true)][string]$JenkinsUrl,
  [Parameter(Mandatory = $true)][string]$AgentName,
  [Parameter(Mandatory = $true)][string]$Secret,
  [string]$WorkDir = "$HOME\jenkins-agent"
)

$ErrorActionPreference = "Stop"
New-Item -ItemType Directory -Force -Path $WorkDir | Out-Null

$agentJar = Join-Path $WorkDir "agent.jar"
Write-Host "Downloading agent.jar from $JenkinsUrl..."
Invoke-WebRequest -Uri "$JenkinsUrl/jnlpJars/agent.jar" -OutFile $agentJar

Write-Host "Connecting '$AgentName' via Jenkins Remoting (WebSocket)..."
& java -jar $agentJar `
  -url $JenkinsUrl `
  -secret $Secret `
  -name $AgentName `
  -workDir $WorkDir `
  -webSocket
