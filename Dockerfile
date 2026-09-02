FROM ubuntu:noble

LABEL maintainer="Mirko Sekulic <misha.sekulic@gmail.com>"

SHELL ["/bin/bash", "-c"] 

# Set HOME variable as /root
ENV HOME=/root

# Packages used for adding other repositories and performing http requests
RUN apt update && apt install -y software-properties-common \
    curl \
    wget \
    jq

# Install dotnet 
RUN wget https://dot.net/v1/dotnet-install.sh -O dotnet-install.sh
RUN apt install -y libc6 libgcc1 libgcc-s1 libgssapi-krb5-2 libicu74 liblttng-ust1 libssl3t64 libstdc++6 libunwind8 zlib1g
RUN chmod +x ./dotnet-install.sh
RUN ./dotnet-install.sh --channel 8.0 --install-dir /usr/local/share/dotnet
RUN ./dotnet-install.sh --channel 9.0 --install-dir /usr/local/share/dotnet
ENV DOTNET_ROOT=/usr/local/share/dotnet
ENV PATH=$PATH:$DOTNET_ROOT
RUN dotnet tool install --tool-path /usr/local/bin dotnet-ef

# Install azure cli
RUN apt update && apt install -y ca-certificates \
    curl \
    apt-transport-https \
    lsb-release gnupg

RUN curl -sL https://aka.ms/InstallAzureCLIDeb | bash

# install kubectl
RUN curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
RUN curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl.sha256"
RUN echo "$(cat kubectl.sha256)  kubectl" | sha256sum --check
RUN install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl

# Install kubelogin
RUN az aks install-cli

# Instal k9s
RUN curl -s https://api.github.com/repos/derailed/k9s/releases/latest | jq '.assets[]|select(.name == "k9s_linux_arm64.deb")' | jq '.browser_download_url' | xargs curl -LO && dpkg -i k9s_linux_arm64.deb

# Install docker
# Update the package index and install the required dependencies
RUN apt update && apt install -y \
    apt-transport-https \
    ca-certificates \
    curl \
    gnupg \
    lsb-release

# Install Docker using the official installation script
RUN curl -fsSL https://get.docker.com -o get-docker.sh && sh get-docker.sh --version 24.0

# Install nodejs. This is needed for github copilot
RUN curl -fsSL https://deb.nodesource.com/setup_22.x | bash - &&\
    apt-get install -y nodejs

# Install coding agents system-wide so the ubuntu-home volume cannot hide them.
RUN npm install --global @openai/codex @anthropic-ai/claude-code && \
    codex --version && \
    claude --version

# Install Go
RUN curl -fsSL https://go.dev/dl/go1.25.1.linux-arm64.tar.gz -o go.tar.gz && \
    tar -C /usr/local -xzf go.tar.gz && \
    rm go.tar.gz
ENV PATH=$PATH:/usr/local/go/bin

# Packages used for local development
RUN apt update && apt install -y software-properties-common \
    git \
    gh \
    jq \
    iputils-ping \
    bat \
    dnsutils \
    pandoc \
    # pandoc pdf deps
    librsvg2-bin \
    texlive-latex-base \
    texlive-latex-recommended \
    tree \
    # needed for telesceope
    ripgrep \
    fd-find \
    fzf

# Install neovim
RUN apt install -y ninja-build gettext cmake unzip curl
WORKDIR /nvim
RUN curl -s https://api.github.com/repos/neovim/neovim/releases/latest | \
    # Extract the tarball URL from the JSON response
    jq '.tarball_url' | \
    # Download the tarball using curl
    xargs curl -LO && \
    # List the downloaded file
    ls | awk '{print $1}' | \
    # Extract the tarball, remove it, and rename the extracted folder to neovim
    xargs -I {} sh -c 'tar xzvf {} && rm {} && mv neovim-* neovim && \
    # Change to the neovim folder
    cd neovim && \
    # Build neovim with release configuration
    make CMAKE_BUILD_TYPE=Release && \
    # Install neovim
    make install && \
    # Delete the neovim folder
    rm -rf ../neovim'
WORKDIR /

# Create a regular development user with passwordless sudo access. Ubuntu Noble
# images commonly include this user already, so support both image variants.
RUN apt-get update && apt-get install -y sudo && \
    if id ubuntu >/dev/null 2>&1; then \
        usermod -aG sudo ubuntu; \
    else \
        useradd --create-home --shell /bin/bash ubuntu && \
        usermod -aG sudo ubuntu; \
    fi && \
    echo 'ubuntu ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/ubuntu && \
    chmod 0440 /etc/sudoers.d/ubuntu

# Run the development environment as the regular user.
USER ubuntu
ENV HOME=/home/ubuntu
ENV PATH=/home/ubuntu/.local/bin:$PATH
WORKDIR /home/ubuntu


# Copy and set entrypoint script
COPY --chmod=0755 entrypoint.sh /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
