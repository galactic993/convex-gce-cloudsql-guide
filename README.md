# Convex + GCE + Cloud SQL セットアップガイド

このリポジトリは、Google Compute Engine (GCE) 上でConvexバックエンドを構築し、Cloud SQLに接続するための完全なガイドとサンプル設定ファイルを提供します。

## 🚀 概要

- **Convex**: リアルタイムデータベースとバックエンドプラットフォーム
- **Google Compute Engine**: スケーラブルな仮想マシン
- **Cloud SQL**: マネージドPostgreSQLデータベース
- **Cloud SQL Proxy**: セキュアなデータベース接続

## 📋 前提条件

- Google Cloud Platformアカウント
- gcloud CLIがインストール済み
- 適切なGCPプロジェクトが設定済み
- Docker/Docker Composeの基本的な知識

## 🏗️ アーキテクチャ

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│   Client    │────▶│    nginx    │────▶│   Convex    │
└─────────────┘     └─────────────┘     └─────────────┘
                           │                     │
                           ▼                     ▼
                    ┌─────────────┐     ┌─────────────┐
                    │  Dashboard  │     │ Cloud SQL   │
                    └─────────────┘     │   Proxy     │
                                        └─────────────┘
                                               │
                                               ▼
                                        ┌─────────────┐
                                        │  Cloud SQL  │
                                        │ PostgreSQL  │
                                        └─────────────┘
```

## 📁 ファイル構成

```
.
├── README.md
├── docker-compose.yml          # Docker Compose設定
├── .env.example               # 環境変数のテンプレート
├── nginx/
│   └── convex.conf           # nginx設定ファイル
├── scripts/
│   ├── setup-gce.sh          # GCEインスタンスセットアップスクリプト
│   ├── setup-cloudsql.sh     # Cloud SQLセットアップスクリプト
│   └── generate-admin-key.sh # Admin Key生成スクリプト
└── docs/
    ├── SETUP_GUIDE.md        # 詳細なセットアップガイド
    ├── TROUBLESHOOTING.md    # トラブルシューティング
    └── SECURITY.md           # セキュリティベストプラクティス
```

## 🚀 クイックスタート

### 1. リポジトリのクローン

```bash
git clone https://github.com/YOUR_USERNAME/convex-gce-cloudsql-guide.git
cd convex-gce-cloudsql-guide
```

### 2. 環境変数の設定

```bash
cp .env.example .env
# .envファイルを編集して必要な値を設定
```

### 3. Cloud SQLインスタンスの作成

```bash
./scripts/setup-cloudsql.sh
```

### 4. GCEインスタンスの作成とセットアップ

```bash
./scripts/setup-gce.sh
```

### 5. Convexの起動

```bash
docker-compose up -d
```

### 6. Admin Keyの生成

```bash
./scripts/generate-admin-key.sh
```

## 📚 ドキュメント

- [詳細なセットアップガイド](docs/SETUP_GUIDE.md)
- [トラブルシューティング](docs/TROUBLESHOOTING.md)
- [セキュリティベストプラクティス](docs/SECURITY.md)

## 💡 主な機能

- ✅ 100MBファイルアップロード対応
- ✅ WebSocketサポート
- ✅ 自動SSL証明書設定（Let's Encrypt）
- ✅ ヘルスチェック機能
- ✅ ロードバランサー対応
- ✅ 自動バックアップ設定

## 🔧 カスタマイズ

### メモリサイズの変更

開発環境（8GB）から本番環境（16GB）への変更：

```bash
gcloud compute instances set-machine-type INSTANCE_NAME \
  --machine-type=e2-standard-4 \
  --zone=asia-northeast1-a
```

### アップロード制限の変更

`nginx/convex.conf`の`client_max_body_size`を編集：

```nginx
client_max_body_size 200M;  # 200MBに変更
```

## 🐛 トラブルシューティング

### よくある問題

1. **Admin Key無効エラー**
   - Cloud SQL移行後は新しいAdmin Keyの生成が必要

2. **Cloud SQL接続エラー**
   - Cloud SQL Proxyが正しく起動しているか確認
   - ファイアウォールルールを確認

3. **メモリ不足**
   - インスタンスのマシンタイプをアップグレード

詳細は[トラブルシューティングガイド](docs/TROUBLESHOOTING.md)を参照してください。

## 🔒 セキュリティ

- 静的IPアドレスの使用を推奨
- SSL/TLS証明書の設定
- ファイアウォールルールの適切な設定
- 定期的なバックアップ

詳細は[セキュリティガイド](docs/SECURITY.md)を参照してください。

## 📝 ライセンス

このプロジェクトはMITライセンスの下で公開されています。

## 🤝 コントリビューション

プルリクエストや課題の報告を歓迎します！

## 📞 サポート

問題が発生した場合は、[Issues](https://github.com/YOUR_USERNAME/convex-gce-cloudsql-guide/issues)でお知らせください。