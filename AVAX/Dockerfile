# Build for AMD64 architecture (required for Phala tappd)
FROM --platform=linux/amd64 ubuntu:22.04

# Install dependencies
RUN apt-get update && apt-get install -y \
    curl \
    wget \
    jq \
    ca-certificates \
    gnupg \
    lsb-release \
    git \
    build-essential \
    netcat-openbsd \
    python3 \
    python3-pip \
    && rm -rf /var/lib/apt/lists/*

# Install AvalancheGo - Use latest stable version
ARG AVALANCHE_VERSION=v1.13.5
WORKDIR /opt
RUN wget https://github.com/ava-labs/avalanchego/releases/download/${AVALANCHE_VERSION}/avalanchego-linux-amd64-${AVALANCHE_VERSION}.tar.gz && \
    tar -xvf avalanchego-linux-amd64-${AVALANCHE_VERSION}.tar.gz && \
    rm avalanchego-linux-amd64-${AVALANCHE_VERSION}.tar.gz && \
    mv avalanchego-${AVALANCHE_VERSION} avalanchego

# Install Avalanche CLI (installs to /usr/local/bin, already in PATH)
RUN curl -sSfL https://raw.githubusercontent.com/ava-labs/avalanche-cli/main/scripts/install.sh | sh -s -- -b /usr/local/bin && \
    avalanche --version || echo "Avalanche CLI installed"
# Note: CLI installs to /usr/local/bin which is already in default PATH
# The CLI stores keys/config in /root/.avalanche-cli/ automatically

# Create necessary directories
RUN mkdir -p /root/.avalanchego/configs/chains /root/.avalanchego/configs/subnets /root/.avalanchego/logs

# Copy configuration files
COPY config/ /root/.avalanchego/configs/

# Copy initialization script
COPY init-testnet.sh /usr/local/bin/init-testnet.sh
RUN chmod +x /usr/local/bin/init-testnet.sh

# Copy health check script
COPY healthcheck.sh /usr/local/bin/healthcheck.sh
RUN chmod +x /usr/local/bin/healthcheck.sh

# Copy entrypoint script
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

# Copy status server
COPY status-server.py /usr/local/bin/status-server.py
RUN chmod +x /usr/local/bin/status-server.py

# Expose RPC port and status page port
EXPOSE 9650 3000

# Set environment variables
ENV BLOCKCHAIN_ID=2CBvvuNWUUpC6QSEP4Hxw6imwXvu9dxu9ucgPfy3BaUeimqrnu
ENV VALIDATOR_OWNER=0xA8B60e1E068806F38974a96229Bb6312d182a0fE
ENV PHALA_API_KEY=phak_uqRh1GlGScs69rXsteKFCg8nv53yL-uQ5NjHhxC4xjE

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
    CMD /usr/local/bin/healthcheck.sh

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]

