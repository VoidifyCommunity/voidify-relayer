# Развертывание Voidify Relayer через Docker

[English](../README.md) | [中文](README.zh-CN.md) | [Русский](README.ru.md) | [日本語](README.ja.md)

## Установка Docker на Ubuntu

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

## Запуск Relayer

1. Создайте файл окружения:

   ```sh
   cp .env.example .env
   ```

2. Измените `.env` и укажите:

   ```dotenv
   DOMAIN=relayer.example.com
   VOIDIFY_KEYPAIR_BASE58=your_base58_private_key
   ```

   Или используйте JSON-файл ключевой пары:

   ```dotenv
   DOMAIN=relayer.example.com
   RELAYER_KEYPAIR_FILE=/absolute/path/to/relayer-keypair.json
   ```

3. Соберите и запустите:

   ```sh
   docker compose build
   docker compose up -d
   ```

4. Просмотрите журналы:

   ```sh
   docker compose logs -f
   ```

5. Остановите:

   ```sh
   docker compose down
   ```
