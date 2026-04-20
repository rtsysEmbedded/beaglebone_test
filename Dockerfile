# Base image
FROM debian:bullseye

ENV DEBIAN_FRONTEND=noninteractive
ENV RUNS_IN_DOCKER=true
ENV HOME=/home/vscode

# -------------------------------
# 1️⃣ Install core packages
# -------------------------------
RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    curl \
    wget \
    unzip \
    rsync \
    sudo \
    build-essential \
    cmake \
    ninja-build \
    python3 \
    python3-pip \
    python3-setuptools \
    pkg-config \
    libeigen3-dev \
    libopencv-dev \
    protobuf-compiler \
    libprotobuf-dev \
    openssh-server \
    libnss3 \
    libx11-xcb1 \
    libxkbfile1 \
    libsecret-1-0 \
    && rm -rf /var/lib/apt/lists/*



# -------------------------------
# 3️⃣ Setup SSH (optional)
# -------------------------------
RUN mkdir /var/run/sshd \
 && ssh-keygen -A \
 && echo "PermitRootLogin yes" >> /etc/ssh/sshd_config \
 && echo "PasswordAuthentication yes" >> /etc/ssh/sshd_config

# -------------------------------
# 4️⃣ Create vscode user
# -------------------------------
#RUN useradd -ms /bin/bash vscode \
#    && echo "vscode ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

#USER vscode
WORKDIR /home/vscode

# -------------------------------
# 5️⃣ Clone PX4 repository
# -------------------------------
RUN git clone https://github.com/PX4/PX4-Autopilot.git --recursive

# -------------------------------
# 6️⃣ Run PX4 setup
# -------------------------------
ENV RUNS_IN_DOCKER=true
ENV INSTALL_SIM=false
ENV INSTALL_GAZEBO=false
RUN bash ./PX4-Autopilot/Tools/setup/ubuntu.sh || true


RUN apt-get install -y  \
    gcc-10-arm-linux-gnueabihf \
    g++-10-arm-linux-gnueabihf \
 && rm -rf /var/lib/apt/lists/*

RUN ln -sf /usr/bin/arm-linux-gnueabihf-gcc-10 /usr/bin/arm-linux-gnueabihf-gcc \
 && ln -sf /usr/bin/arm-linux-gnueabihf-g++-10 /usr/bin/arm-linux-gnueabihf-g++ \
 && ln -sf /usr/bin/arm-linux-gnueabihf-gcc-ar-10 /usr/bin/arm-linux-gnueabihf-gcc-ar \
 && ln -sf /usr/bin/arm-linux-gnueabihf-gcc-nm-10 /usr/bin/arm-linux-gnueabihf-gcc-nm \
 && ln -sf /usr/bin/arm-linux-gnueabihf-gcc-ranlib-10 /usr/bin/arm-linux-gnueabihf-gcc-ranlib

# 7️⃣ Install code-server
# -------------------------------
RUN curl -fsSL https://code-server.dev/install.sh | sh

# Optional: install Python packages needed for extensions or scripts
RUN pip3 install toml

# -------------------------------
# 8️⃣ Expose code-server port and SSH
# -------------------------------
EXPOSE 8080 22

# -------------------------------
# 9️⃣ Start code-server on container start
# -------------------------------
CMD ["code-server", "--bind-addr", "0.0.0.0:8080", "--auth", "none", "--disable-telemetry"]

