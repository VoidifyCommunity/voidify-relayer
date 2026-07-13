# Voidify Relayer Docker デプロイ

[English](../README.md) | [中文](README.zh-CN.md) | [Русский](README.ru.md) | [日本語](README.ja.md)

## Ubuntu に Docker をインストール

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

## クイックスタート

1. 環境設定ファイルを作成します。

   ```sh
   cp .env.example .env
   ```

2. `.env` を編集し、`DOMAIN` と `VOIDIFY_PROGRAM_ID` を設定します。さらに、次のいずれかの方法でキーを設定します。Base58 形式の秘密鍵を使用する場合：

   ```dotenv
   DOMAIN=relayer.example.com
   VOIDIFY_PROGRAM_ID=your_voidify_program_id
   VOIDIFY_KEYPAIR_BASE58=your_base58_private_key
   ```

   または、キーペア JSON ファイルを使用します。

   ```dotenv
   DOMAIN=relayer.example.com
   VOIDIFY_PROGRAM_ID=your_voidify_program_id
   RELAYER_KEYPAIR_FILE=/absolute/path/to/relayer-keypair.json
   ```

3. `RELAYER_PORT` が Relayer サービスの公開ポートと一致していることを確認します。

4. `DOMAIN` がこのサーバーを参照し、ポート `80` と `443` に外部からアクセスできることを確認します。

5. Docker イメージをビルドします。

   ```sh
   docker compose build
   ```

6. デプロイを起動します。

   ```sh
   docker compose up -d
   ```

7. デプロイを停止します。

   ```sh
   docker compose down
   ```

8. ログを確認します（終了するには <kbd>Ctrl</kbd>+<kbd>C</kbd> を押します）。

   ```sh
   docker compose logs -f
   ```

## 更新

更新前に `.env` ファイルとキーペアファイルを保管してください。Caddy の証明書状態が保存されているため、`caddy-data` は削除しないでください。

1. 現在のデプロイを停止します。

   ```sh
   docker compose down
   ```

2. 最新のコードを取得するか、既存のプロジェクトファイルを最新リリースのファイルに置き換えます。

3. 新しいバージョンが設定を再生成できるように、古い自動生成済み Relayer 設定を削除します。

   ```sh
   rm -f relayer-data/relayer.json
   ```

4. `.env` と `.env.example` を比較し、環境変数に変更があれば `.env` を更新します。

5. デプロイを再ビルドして起動します。

   ```sh
   docker compose build
   docker compose up -d
   ```

6. ログを確認し、サービスが正常に起動したことを確認します。

   ```sh
   docker compose logs -f
   ```

## 詳細

コンテナは初回起動時に、自動生成した Relayer 設定を `./relayer-data/relayer.json` に書き込みます。以降は起動するたびに `.env` の値で設定を更新します。

`RELAYER_KEYPAIR_FILE` は、ホスト上にあるキーペア JSON ファイルのパスです。Docker Compose はこのファイルを読み取り専用で Relayer コンテナにマウントします。`VOIDIFY_KEYPAIR_BASE58` と `RELAYER_KEYPAIR_FILE` の両方が設定されている場合は `VOIDIFY_KEYPAIR_BASE58` が優先され、エントリーポイントはマウントされたキーペアファイルを無視します。

Caddy は HTTPS 接続を終端し、証明書を自動更新します。証明書の状態は `./caddy-data` に、実行時の設定ファイルとキャッシュは `./caddy-config` に保存されます。
