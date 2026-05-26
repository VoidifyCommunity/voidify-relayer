# Voidify Relayer Docker 部署

[English](../README.md) | [中文](README.zh-CN.md) | [Русский](README.ru.md) | [日本語](README.ja.md)

## 在 Ubuntu 上安装 Docker

```sh
sudo apt update
sudo apt install -y ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
sudo tee /etc/apt/sources.list.d/docker.sources > /dev/null <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo docker run hello-world
```

## 启动 Relayer

1. 创建环境文件：

   ```sh
   cp .env.example .env
   ```

2. 编辑 `.env` 并设置：

   ```dotenv
   DOMAIN=relayer.example.com
   VOIDIFY_KEYPAIR_BASE58=your_base58_private_key
   ```

   或者使用密钥对 JSON 文件：

   ```dotenv
   DOMAIN=relayer.example.com
   RELAYER_KEYPAIR_FILE=/absolute/path/to/relayer-keypair.json
   ```

3. 构建并启动：

   ```sh
   docker compose build
   docker compose up -d
   ```

4. 查看日志：

   ```sh
   docker compose logs -f
   ```

5. 停止：

   ```sh
   docker compose down
   ```
