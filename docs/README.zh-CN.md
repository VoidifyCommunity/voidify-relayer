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

## 快速开始

1. 创建环境文件：

   ```sh
   cp .env.example .env
   ```

2. 编辑 `.env`，设置 `DOMAIN`、`VOIDIFY_PROGRAM_ID`，并通过以下任一种方式配置密钥。使用 Base58 私钥：

   ```dotenv
   DOMAIN=relayer.example.com
   VOIDIFY_PROGRAM_ID=your_voidify_program_id
   VOIDIFY_KEYPAIR_BASE58=your_base58_private_key
   ```

   或者使用密钥对 JSON 文件：

   ```dotenv
   DOMAIN=relayer.example.com
   VOIDIFY_PROGRAM_ID=your_voidify_program_id
   RELAYER_KEYPAIR_FILE=/absolute/path/to/relayer-keypair.json
   ```

3. 确保 `RELAYER_PORT` 与 Relayer 服务暴露的端口保持一致。

4. 确保 `DOMAIN` 已解析到当前服务器，并且外部可以访问 `80` 和 `443` 端口。

5. 构建 Docker 镜像：

   ```sh
   docker compose build
   ```

6. 启动服务：

   ```sh
   docker compose up -d
   ```

7. 停止服务：

   ```sh
   docker compose down
   ```

8. 查看日志（按 <kbd>Ctrl</kbd>+<kbd>C</kbd> 退出）：

   ```sh
   docker compose logs -f
   ```

## 更新

更新前请保留 `.env` 文件和密钥对文件。不要删除 `caddy-data`，其中保存了 Caddy 的证书状态。

1. 停止当前部署：

   ```sh
   docker compose down
   ```

2. 拉取最新代码，或使用最新发布版本中的文件替换现有项目文件。

3. 删除旧的自动生成配置，以便新版本重新创建：

   ```sh
   rm -f relayer-data/relayer.json
   ```

4. 对照 `.env.example` 检查 `.env`，如果环境变量发生变化，请同步更新。

5. 重新构建并启动服务：

   ```sh
   docker compose build
   docker compose up -d
   ```

6. 查看日志，确认服务已成功启动：

   ```sh
   docker compose logs -f
   ```

## 详细说明

容器首次启动时会将自动生成的 Relayer 配置写入 `./relayer-data/relayer.json`，以后每次启动都会根据 `.env` 更新该配置。

`RELAYER_KEYPAIR_FILE` 是宿主机上的密钥对 JSON 文件路径。Docker Compose 会以只读方式将其挂载到 Relayer 容器中。如果同时设置了 `VOIDIFY_KEYPAIR_BASE58` 和 `RELAYER_KEYPAIR_FILE`，则优先使用 `VOIDIFY_KEYPAIR_BASE58`，入口脚本会忽略挂载的密钥对文件。

Caddy 负责终止 HTTPS 连接并自动续期证书。证书状态保存在 `./caddy-data`，运行时配置和缓存文件保存在 `./caddy-config`。
