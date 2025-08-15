# 使用官方Ubuntu 22.04镜像作为基础
FROM ubuntu:22.04

# 设置非交互模式，避免安装过程中出现交互提示
ENV DEBIAN_FRONTEND=noninteractive

# 关键修复：安装CA证书并更新证书库
RUN apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# apt 使用清华源
RUN cat <<EOF > /etc/apt/sources.list

deb https://mirrors.tuna.tsinghua.edu.cn/ubuntu/ jammy main restricted universe multiverse
deb https://mirrors.tuna.tsinghua.edu.cn/ubuntu/ jammy-updates main restricted universe multiverse
deb https://mirrors.tuna.tsinghua.edu.cn/ubuntu/ jammy-backports main restricted universe multiverse
deb http://security.ubuntu.com/ubuntu/ jammy-security main restricted universe multiverse

# deb-src https://mirrors.tuna.tsinghua.edu.cn/ubuntu/ jammy main restricted universe multiverse
# deb-src https://mirrors.tuna.tsinghua.edu.cn/ubuntu/ jammy-updates main restricted universe multiverse

EOF


# 更新系统并安装桌面环境和 xrdp
RUN apt update && \
    apt install -y --no-install-recommends \
    xrdp \
    xorgxrdp \
    xfce4 \
    xfce4-goodies \
    xfce4-terminal \
    xfce4-panel \
    xfce4-session \
    xfwm4 \
    thunar \
    thunar-volman \
    dbus-x11 \
    x11-xserver-utils \
    xserver-xorg-core \
    xserver-xorg-input-all \
    xserver-xorg-video-dummy \
    xfonts-base \
    xfonts-scalable \
    adwaita-icon-theme \
    gnome-icon-theme \
    hicolor-icon-theme \
    tango-icon-theme \
    gtk2-engines-pixbuf \
    sudo \
    curl \
    openssh-server \
    vim \
    net-tools \
    iputils-ping \
    wget \
    htop \
    git \
    unzip 


# 创建默认用户并设置密码
RUN useradd -m -s /bin/bash docker && \
    echo "docker:docker" | chpasswd && \
    adduser docker sudo

# 创建 SSHD 运行目录，并进行配置 
RUN mkdir /var/run/sshd && \
    echo "ClientAliveInterval 60" >> /etc/ssh/sshd_config

# 配置 xrdp 使用 XFCE
RUN mkdir -p /etc/X11 && \
    echo "allowed_users=anybody" > /etc/X11/Xwrapper.config && \
    sed -i 's/console/anybody/g' /etc/X11/Xwrapper.config && \
    echo "#!/bin/bash" > /etc/xrdp/startwm.sh && \
    echo "unset DBUS_SESSION_BUS_ADDRESS" >> /etc/xrdp/startwm.sh && \
    echo "unset XDG_RUNTIME_DIR" >> /etc/xrdp/startwm.sh && \
    echo "export DESKTOP_SESSION=xfce" >> /etc/xrdp/startwm.sh && \
    echo "export XDG_SESSION_DESKTOP=xfce" >> /etc/xrdp/startwm.sh && \
    echo "export XDG_DATA_DIRS=/usr/share/xfce4:/usr/local/share/:/usr/share/" >> /etc/xrdp/startwm.sh && \
    echo "export XDG_CONFIG_DIRS=/etc/xdg/xdg-xfce:/etc/xdg" >> /etc/xrdp/startwm.sh && \
    echo "exec startxfce4" >> /etc/xrdp/startwm.sh && \
    chmod +x /etc/xrdp/startwm.sh

# 配置 docker 用户的 XFCE 环境
RUN echo "#!/bin/bash" > /home/docker/.xsession && \
    echo "export DESKTOP_SESSION=xfce" >> /home/docker/.xsession && \
    echo "export XDG_SESSION_DESKTOP=xfce" >> /home/docker/.xsession && \
    echo "export XDG_DATA_DIRS=/usr/share/xfce4:/usr/local/share/:/usr/share/" >> /home/docker/.xsession && \
    echo "export XDG_CONFIG_DIRS=/etc/xdg/xdg-xfce:/etc/xdg" >> /home/docker/.xsession && \
    echo "exec startxfce4" >> /home/docker/.xsession && \
    chown docker:docker /home/docker/.xsession && \
    chmod +x /home/docker/.xsession

# 创建桌面目录并设置图标缓存
RUN mkdir -p /home/docker/Desktop /home/docker/.config/xfce4 && \
    chown -R docker:docker /home/docker/Desktop /home/docker/.config && \
    gtk-update-icon-cache -f /usr/share/icons/hicolor/ && \
    gtk-update-icon-cache -f /usr/share/icons/Adwaita/ && \
    gtk-update-icon-cache -f /usr/share/icons/gnome/ || true


# 安装编译必要的工具和依赖
RUN dpkg --add-architecture i386 && \
    apt-get update && \
    apt install -y --no-install-recommends \
    make \
    bin86 \
    libc6-dev-i386 \
    gcc-multilib \
    build-essential \
    libsm6:i386 \
    libice6:i386 \
    libx11-6:i386 \
    libxpm4:i386 \
    libxext6:i386 \
    libxau6:i386 \
    libxdmcp6:i386 


COPY HIT-OSLab-master.zip /tmp/HIT-OSLab-master.zip
RUN cd /home/docker && \
    unzip /tmp/HIT-OSLab-master.zip && \
    mv HIT-OSLab-master HIT-OSLab && \
    cd HIT-OSLab/Resources/ && \
    # 解压 GCC 3.4 并安装
    tar zxvf gcc-3.4-ubuntu.tar.gz && \
    cd gcc-3.4 && \
    ./inst.sh amd64 && \
    cd .. && \
    # 解压 hit-oslab-linux-20110823.tar.gz 并编译 Linux 0.11
    tar zxvf hit-oslab-linux-20110823.tar.gz && \
    cd oslab && \
    cd linux-0.11/ && \
    make all && \
    chown -R docker:docker /home/docker/HIT-OSLab && \
    rm /tmp/HIT-OSLab-master.zip


# 清理缓存，减小镜像体积
RUN apt-get clean && \
    rm -rf /var/lib/apt/lists/*


# # 设置工作目录
# WORKDIR /home/docker/HIT-OSLab

EXPOSE 22
EXPOSE 3389

# 开启 ssh 服务和 xrdp 服务
CMD [ \
    "/bin/bash", "-c", \
    "service dbus start && \
    /usr/sbin/sshd && \
    /usr/sbin/xrdp-sesman && \
    /usr/sbin/xrdp -n" \
    ]
