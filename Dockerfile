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
RUN apt install -y libc6 libgcc-s1 libgssapi-krb5-2 libicu74 liblttng-ust1 libssl3t64 libstdc++6 libunwind8 zlib1g
RUN chmod +x ./dotnet-install.sh
RUN ./dotnet-install.sh --channel 8.0 --install-dir /usr/local/share/dotnet
RUN ./dotnet-install.sh --channel 9.0 --install-dir /usr/local/share/dotnet
ENV DOTNET_ROOT=/usr/local/share/dotnet
ENV PATH=$PATH:$DOTNET_ROOT
RUN dotnet tool install --tool-path /usr/local/bin dotnet-ef --version "9.*"

# Install azure cli
RUN apt update && apt install -y ca-certificates \
    curl \
    apt-transport-https \
    lsb-release gnupg unzip

RUN curl -sL https://aka.ms/InstallAzureCLIDeb | bash

# install kubectl
RUN arch=$(dpkg --print-architecture) && \
    version=$(curl -fsSL https://dl.k8s.io/release/stable.txt) && \
    url="https://dl.k8s.io/release/$version/bin/linux/$arch/kubectl" && \
    curl -fsSLO "$url" && curl -fsSLO "$url.sha256" && \
    echo "$(cat kubectl.sha256)  kubectl" | sha256sum --check && \
    install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl

# Install kubelogin separately so az aks install-cli cannot replace kubectl.
RUN arch=$(dpkg --print-architecture) && \
    package="kubelogin-linux-$arch.zip" && \
    url="https://github.com/Azure/kubelogin/releases/latest/download/$package" && \
    curl -fsSLO "$url" && curl -fsSLO "$url.sha256" && \
    sha256sum --check "$package.sha256" && \
    unzip -j "$package" "bin/linux_$arch/kubelogin" -d /usr/local/bin && \
    chmod 0755 /usr/local/bin/kubelogin && rm "$package" "$package.sha256"

# Install k9s
RUN package="k9s_linux_$(dpkg --print-architecture).deb" && \
    curl -fsSL "https://github.com/derailed/k9s/releases/latest/download/$package" -o "$package" && \
    dpkg -i "$package" && rm "$package"

# Install docker
# Update the package index and install the required dependencies
RUN apt update && apt install -y \
    apt-transport-https \
    ca-certificates \
    curl \
    gnupg \
    lsb-release

# Install Docker using the official installation script
RUN curl -fsSL https://get.docker.com -o get-docker.sh && sh get-docker.sh

# Install nodejs. This is needed for github copilot
RUN curl -fsSL https://deb.nodesource.com/setup_22.x | bash - &&\
    apt-get install -y nodejs

# Install coding agents system-wide so the ubuntu-home volume cannot hide them.
RUN npm install --global @openai/codex @anthropic-ai/claude-code && \
    codex --version && \
    claude --version

# Install Go
RUN curl -fsSL https://go.dev/dl/go1.25.1.linux-$(dpkg --print-architecture).tar.gz -o go.tar.gz && \
    tar -C /usr/local -xzf go.tar.gz && \
    rm go.tar.gz
ENV PATH=$PATH:/usr/local/go/bin
# Catch incompatible downloads during the build on either CPU architecture.
RUN go version && kubectl version --client && kubelogin --version && k9s version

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
RUN apt install -y build-essential ninja-build gettext cmake curl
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

ARG HOST_UID=1000
ARG HOST_GID=1000
RUN groupmod -g "$HOST_GID" ubuntu && \
    usermod -u "$HOST_UID" -g "$HOST_GID" ubuntu && \
    chown -R ubuntu:ubuntu /home/ubuntu

# Run the development environment as the regular user.
USER ubuntu
ENV HOME=/home/ubuntu
ENV PATH=/home/ubuntu/.local/bin:$PATH
WORKDIR /home/ubuntu
# Seed new named volumes with directories owned by the development user.
RUN mkdir -p .config .kube .ssh && chmod 700 .ssh


# Copy and set entrypoint script
COPY --chmod=0755 entrypoint.sh /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
