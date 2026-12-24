ARG PIXI_VERSION=0.85.0

FROM ghcr.io/prefix-dev/pixi:${PIXI_VERSION}

ARG USERNAME=ubuntu
ARG USER_UID=1000
ARG USER_GID=$USER_UID

RUN if ! id -u $USER_UID >/dev/null 2>&1; then \
        groupadd --gid $USER_GID $USERNAME && \
        useradd -s /bin/bash --uid $USER_UID --gid $USER_GID -m $USERNAME; \
    fi

RUN apt-get update && \
    apt-get install -y sudo && \
    echo "$USERNAME ALL=(root) NOPASSWD:ALL" > /etc/sudoers.d/$USERNAME && \
    chmod 0440 /etc/sudoers.d/$USERNAME && \
    rm -rf /var/lib/apt/lists/*

# Copy environment initialization script
COPY entrypoint.sh /usr/local/bin/pablo_entrypoint.sh

# Install system dependencies, including Mesa drivers required for RViz2 rendering
RUN apt-get update && \
    apt-get install -y \
        sudo \
        libglx-mesa0 \
        libegl-mesa0 \
        libgl1-mesa-dri && \
    echo "$USERNAME ALL=(root) NOPASSWD:ALL" > /etc/sudoers.d/$USERNAME && \
    chmod 0440 /etc/sudoers.d/$USERNAME && \
    rm -rf /var/lib/apt/lists/*

# Configure UTF-8 locale required by RViz2 and other Qt applications
ENV LANG=C.UTF-8
ENV LC_ALL=C.UTF-8

USER $USERNAME

# Expose globally installed Pixi tools
ENV PATH="/home/${USERNAME}/.pixi/bin:${PATH}"

# Install Pixi ROS dependency management tool
RUN pixi global install pixi-ros

WORKDIR /app

# Initialize the environment in interactive shells
RUN echo 'source /app/.config/dev/.bash_aliases' >> ~/.bashrc && \
    echo 'source /usr/local/bin/pablo_entrypoint.sh' >> ~/.bashrc

ENTRYPOINT []
CMD ["/bin/bash"]
