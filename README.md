# Linux 0.11 学习

参考 [CSDN 在Ubuntu22.04上搭建Linux0.11内核实验环境详细教程](https://blog.csdn.net/weixin_54132956/article/details/133965188) 和 [Github HIT-OSLab](https://github.com/hoverwinter/HIT-OSLab) 搭建 docker 镜像

## 镜像下载和使用

```bash
docker pull micah2025/linux-0.11:0.2

# 启动镜像（后台模式）， 并设置 ssh 和 xrdp 对外端口
docker run -d --name linux-0.11 -p 20022:22 -p 3389:3389 micah2025/linux-0.11:0.2
```

## 镜像使用

1. 远程连接：用户名: docker 密码: docker，端口为 docker run 指定 3389（可修改）
2. ssh 连接：用户名: docker 密码: docker，端口为 docker run 指定 20022（可修改）
3. 编译，启动系统

```bash
# 远程连接后，打开终端，编译
cd /home/docker/HIT-OSLab/Resources/oslab/linux-0.11
make all

# 启动系统
cd ..
./run
```
