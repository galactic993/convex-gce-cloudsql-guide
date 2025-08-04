# 詳細セットアップガイド

このガイドでは、GCE上でConvexをCloud SQLと連携させて構築する詳細な手順を説明します。

## 目次

1. [事前準備](#事前準備)
2. [Cloud SQLのセットアップ](#cloud-sqlのセットアップ)
3. [GCEインスタンスの作成](#gceインスタンスの作成)
4. [インスタンスの初期設定](#インスタンスの初期設定)
5. [Convexのデプロイ](#convexのデプロイ)
6. [SSL/HTTPSの設定](#sslhttpsの設定)
7. [本番環境への移行](#本番環境への移行)

## 事前準備

### 必要なツールのインストール

```bash
# gcloud CLIのインストール（まだの場合）
curl https://sdk.cloud.google.com | bash
exec -l $SHELL
gcloud init
```

### GCPプロジェクトの設定

```bash
# プロジェクトIDを設定
gcloud config set project YOUR_PROJECT_ID

# 必要なAPIを有効化
gcloud services enable compute.googleapis.com
gcloud services enable sqladmin.googleapis.com
```

## Cloud SQLのセットアップ

### 1. Cloud SQLインスタンスの作成

```bash
# スクリプトを使用
./scripts/setup-cloudsql.sh YOUR_PROJECT_ID

# または手動で実行
gcloud sql instances create convex-postgres \
  --database-version=POSTGRES_15 \
  --cpu=2 \
  --memory=4GB \
  --zone=asia-northeast1-a \
  --network=default \
  --no-assign-ip
```

### 2. プライベートIPの設定

Cloud SQLインスタンスはプライベートIPのみを使用します。これにより：
- セキュリティが向上
- レイテンシが低減
- 通信コストが削減

### 3. データベースとユーザーの作成

```bash
# データベースを作成
gcloud sql databases create convex_self_hosted --instance=convex-postgres

# ユーザーを作成（パスワードは安全に保管）
gcloud sql users create convex_user \
  --instance=convex-postgres \
  --password='YOUR_SECURE_PASSWORD'
```

## GCEインスタンスの作成

### 1. インスタンスの作成

開発環境と本番環境で異なるスペックを使用：

```bash
# 開発環境（8GB RAM）
./scripts/setup-gce.sh convex-backend-dev asia-northeast1-a e2-standard-2 development

# 本番環境（16GB RAM）
./scripts/setup-gce.sh convex-backend-prod asia-northeast1-a e2-standard-4 production
```

### 2. 静的IPの割り当て（推奨）

```bash
# 静的IPを予約
gcloud compute addresses create convex-static-ip --region=asia-northeast1

# インスタンスに割り当て
gcloud compute instances add-access-config convex-backend \
  --access-config-name="external-nat" \
  --address=convex-static-ip \
  --zone=asia-northeast1-a
```

## インスタンスの初期設定

### 1. SSHでログイン

```bash
gcloud compute ssh convex-backend --zone=asia-northeast1-a
```

### 2. 初期化スクリプトの実行

```bash
curl -sSL https://raw.githubusercontent.com/YOUR_USERNAME/convex-gce-cloudsql-guide/main/scripts/init-instance.sh | bash
```

### 3. 環境変数の設定

```bash
cd ~/convex/convex-gce-cloudsql-guide
cp .env.example .env
nano .env
```

必要な値を設定：
- `CLOUD_SQL_CONNECTION_NAME`: Cloud SQLの接続名
- `POSTGRES_URL`: PostgreSQLの接続URL（パスワードはURLエンコード）
- `CONVEX_CLOUD_ORIGIN`: APIのURL
- `CONVEX_SITE_ORIGIN`: サイトのURL

## Convexのデプロイ

### 1. Dockerコンテナの起動

```bash
sudo docker-compose up -d
```

### 2. ログの確認

```bash
# すべてのログを確認
sudo docker-compose logs -f

# 特定のサービスのログ
sudo docker-compose logs backend -f
```

### 3. Admin Keyの生成

```bash
./scripts/generate-admin-key.sh
```

生成されたAdmin Keyをプロジェクトの`.env.local`に追加：

```bash
CONVEX_SELF_HOSTED_URL='http://YOUR_IP:3210'
CONVEX_SELF_HOSTED_ADMIN_KEY='生成されたキー'
```

## SSL/HTTPSの設定

### 1. ドメインの設定

DNSでドメインをインスタンスのIPに向ける：
- `api.your-domain.com` → インスタンスIP
- `dashboard.your-domain.com` → インスタンスIP

### 2. Let's Encryptでの証明書取得

```bash
# Certbotのインストール
sudo apt-get install -y certbot python3-certbot-nginx

# 証明書の取得
sudo certbot --nginx -d api.your-domain.com -d dashboard.your-domain.com

# 自動更新の確認
sudo certbot renew --dry-run
```

### 3. nginx設定の更新

証明書取得後、自動的にnginx設定が更新されます。

## 本番環境への移行

### 1. インスタンスのアップグレード

```bash
# インスタンスを停止
gcloud compute instances stop convex-backend --zone=asia-northeast1-a

# マシンタイプを変更
gcloud compute instances set-machine-type convex-backend \
  --machine-type=e2-standard-4 \
  --zone=asia-northeast1-a

# インスタンスを起動
gcloud compute instances start convex-backend --zone=asia-northeast1-a
```

### 2. Cloud SQLのアップグレード

```bash
# より高性能なマシンタイプに変更
gcloud sql instances patch convex-postgres --tier=db-n1-standard-2
```

### 3. バックアップの設定

```bash
# 自動バックアップを有効化
gcloud sql instances patch convex-postgres \
  --backup-start-time=03:00 \
  --retained-backups-count=7 \
  --retained-transaction-log-days=7
```

### 4. モニタリングの設定

Google Cloud Monitoringでアラートを設定：
- CPU使用率
- メモリ使用率
- ディスク使用率
- HTTPレスポンスタイム

## データ移行

既存のConvexインスタンスからデータを移行する場合：

### 1. 既存環境からエクスポート

```bash
npx convex export --path backup.zip
```

### 2. 新環境へインポート

```bash
npx convex import --replace-all backup.zip
```

## ベストプラクティス

### セキュリティ

1. **ファイアウォールルール**を最小限に
2. **SSH鍵**の適切な管理
3. **定期的なセキュリティアップデート**

### パフォーマンス

1. **Cloud SQLとGCEを同じゾーンに配置**
2. **適切なインスタンスサイズの選択**
3. **定期的なパフォーマンスモニタリング**

### 可用性

1. **定期的なバックアップ**
2. **ヘルスチェックの設定**
3. **ロードバランサーの検討**（複数インスタンスの場合）

## 次のステップ

- [トラブルシューティングガイド](TROUBLESHOOTING.md)
- [セキュリティベストプラクティス](SECURITY.md)
- [Convex公式ドキュメント](https://docs.convex.dev/)