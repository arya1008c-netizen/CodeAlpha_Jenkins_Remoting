FROM jenkins/inbound-agent:latest-jdk17

USER root
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    git \
    gcc \
    gcc-aarch64-linux-gnu \
    qemu-user-static \
    && rm -rf /var/lib/apt/lists/*

COPY entrypoint.sh /usr/local/bin/agent-entrypoint.sh
RUN chmod +x /usr/local/bin/agent-entrypoint.sh

USER jenkins
WORKDIR /home/jenkins/agent
ENTRYPOINT ["/usr/local/bin/agent-entrypoint.sh"]
