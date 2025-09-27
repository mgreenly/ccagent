ARG CACHEBUST=1

FROM node:20-slim

# Install useful CLI tools, Ruby, and Python
RUN apt-get update && apt-get install -y \
    # Text processing & search
    git-lfs \
    fzf \
    jq \
    silversearcher-ag \
    fd-find \
    # File operations  
    rsync \
    tree \
    coreutils \
    diffutils \
    patch \
    # System monitoring
    htop \
    lsof \
    # Network tools
    curl \
    wget \
    net-tools \
    iputils-ping \
    # Development tools
    make \
    strace \
    libc6-dev \
    binutils \
    # Archive/compression
    tar \
    gzip \
    zip \
    unzip \
    # Programming languages
    ruby-full \
    python3 \
    python3-pip \
    python3-venv \
    # Certificate tools
    ca-certificates \
    gnupg \
    && rm -rf /var/lib/apt/lists/*

# Install Go 1.23.5
RUN wget https://go.dev/dl/go1.23.5.linux-amd64.tar.gz && \
    tar -C /usr/local -xzf go1.23.5.linux-amd64.tar.gz && \
    rm go1.23.5.linux-amd64.tar.gz

# Add Go to PATH
ENV PATH="/usr/local/go/bin:${PATH}"

# Install kubectl v1.31.0
RUN curl -LO "https://dl.k8s.io/release/v1.31.0/bin/linux/amd64/kubectl" && \
    curl -LO "https://dl.k8s.io/release/v1.31.0/bin/linux/amd64/kubectl.sha256" && \
    echo "$(cat kubectl.sha256)  kubectl" | sha256sum --check && \
    chmod +x kubectl && \
    mv kubectl /usr/local/bin/ && \
    rm kubectl.sha256

# Install eksctl
RUN curl -sLO "https://github.com/eksctl-io/eksctl/releases/latest/download/eksctl_Linux_amd64.tar.gz" && \
    tar -xzf eksctl_Linux_amd64.tar.gz -C /tmp && \
    chmod +x /tmp/eksctl && \
    mv /tmp/eksctl /usr/local/bin/ && \
    rm eksctl_Linux_amd64.tar.gz

# Install AWS CLI v2
RUN curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip" && \
    unzip awscliv2.zip && \
    ./aws/install && \
    rm -rf aws awscliv2.zip

# Install Helm v3
RUN curl -fsSL -o get_helm.sh https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 && \
    chmod 700 get_helm.sh && \
    ./get_helm.sh && \
    rm get_helm.sh

# Install Terraform
RUN apt-get update && \
    apt-get install -y gnupg software-properties-common lsb-release && \
    wget -O- https://apt.releases.hashicorp.com/gpg | gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg && \
    echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | tee /etc/apt/sources.list.d/hashicorp.list && \
    apt-get update && \
    apt-get install -y terraform && \
    rm -rf /var/lib/apt/lists/*

# Create symlinks for fd (package installs as fdfind)
RUN ln -s /usr/bin/fdfind /usr/bin/fd

# Install Claude Code globally (latest version)
RUN echo "$CACHEBUST" > /dev/null && \
  npm install -g @anthropic-ai/claude-code@latest && \
  npm cache clean --force

# Create a user home directory with proper permissions
# Using 1777 (sticky bit) to prevent users from deleting each other's files
RUN mkdir -p /home/user && chmod 1777 /home/user

# Set working directory
WORKDIR /workspace

# Add ENV for model with default value
ENV MODEL="sonnet"

# Use the claude command from PATH with model parameter
ENTRYPOINT ["sh", "-c", "claude --model \"${MODEL}\" \"$@\"", "claude"]
