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

## Быстрый старт

1. Создайте файл окружения:

   ```sh
   cp .env.example .env
   ```

2. Измените `.env`, укажите `DOMAIN` и `VOIDIFY_PROGRAM_ID`, а также настройте ключ одним из следующих способов. Для приватного ключа в формате Base58:

   ```dotenv
   DOMAIN=relayer.example.com
   VOIDIFY_PROGRAM_ID=your_voidify_program_id
   VOIDIFY_KEYPAIR_BASE58=your_base58_private_key
   ```

   Или используйте JSON-файл ключевой пары:

   ```dotenv
   DOMAIN=relayer.example.com
   VOIDIFY_PROGRAM_ID=your_voidify_program_id
   RELAYER_KEYPAIR_FILE=/absolute/path/to/relayer-keypair.json
   ```

3. Убедитесь, что `RELAYER_PORT` совпадает с портом, открытым сервисом Relayer.

4. Убедитесь, что `DOMAIN` указывает на этот сервер, а порты `80` и `443` доступны извне.

5. Соберите Docker-образы:

   ```sh
   docker compose build
   ```

6. Запустите развертывание:

   ```sh
   docker compose up -d
   ```

7. Остановите развертывание:

   ```sh
   docker compose down
   ```

8. Просмотрите журналы (для выхода нажмите <kbd>Ctrl</kbd>+<kbd>C</kbd>):

   ```sh
   docker compose logs -f
   ```

## Обновление

Перед обновлением сохраните файл `.env` и файл ключевой пары. Не удаляйте каталог `caddy-data`: в нем хранится состояние сертификатов Caddy.

1. Остановите текущее развертывание:

   ```sh
   docker compose down
   ```

2. Получите последнюю версию кода либо замените существующие файлы проекта файлами из последнего выпуска.

3. Удалите старую автоматически созданную конфигурацию Relayer, чтобы новая версия могла создать ее заново:

   ```sh
   rm -f relayer-data/relayer.json
   ```

4. Сравните `.env` с `.env.example` и обновите его, если набор переменных изменился.

5. Пересоберите и запустите развертывание:

   ```sh
   docker compose build
   docker compose up -d
   ```

6. Проверьте журналы и убедитесь, что сервисы успешно запущены:

   ```sh
   docker compose logs -f
   ```

## Подробности

При первом запуске контейнер записывает автоматически созданную конфигурацию Relayer в `./relayer-data/relayer.json`. При каждом последующем запуске конфигурация обновляется значениями из `.env`.

`RELAYER_KEYPAIR_FILE` — путь к JSON-файлу ключевой пары на хосте. Docker Compose монтирует его в контейнер Relayer в режиме только для чтения. Если одновременно заданы `VOIDIFY_KEYPAIR_BASE58` и `RELAYER_KEYPAIR_FILE`, приоритет имеет `VOIDIFY_KEYPAIR_BASE58`, а точка входа игнорирует смонтированный файл ключевой пары.

Caddy завершает HTTPS-соединения и автоматически обновляет сертификаты. Состояние сертификатов хранится в `./caddy-data`, а файлы конфигурации времени выполнения и кэш — в `./caddy-config`.
