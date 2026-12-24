# 5-1　研修サイトの要件をコードに対応させる

> **選択例　研修の資料だけが急増している**
>
> **保管先の変更に範囲を絞る。** 予約処理まで移すと移行試験が増えます。アプリ自体の処理能力も足りないなら、そちらは別の判断です。

> **この章の問い**　「受講者にだけ PDF を届ける」という要望のどこまでが、このコードで実現できるでしょうか。

ここからは [実際の Terraform 構成](example/) を読みます。題材は [3-5 で扱った S3 を使う研修資料の保管先](../03-aws/05-s3.md) です。この章と後続の章は、コードを開いて読めば完結します。AWS アカウントの用意やコマンドの実行は不要です。実際に AWS に適用すれば、設定変更や費用が生じ得ます。

## アプリの仕事と保管先の仕事

研修番号 42 の案内を例に、必要な情報がどこにあるかを見てみましょう。

```text
社員 → 予約アプリ → 予約データベース
         │             「この社員の予約は確定済みか」
         │
         └─ 受講できる場合だけアプリの権限で取得
             ↓
            S3 バケット
              └─ handouts/course-42/guide.pdf
```

データベースには社員と予約の関係、S3 には PDF があります。この構成で S3 にアクセスするのはアプリです。S3 が直接受け取るのは、アプリの権限によるファイルの取得要求です。利用者が研修 42 の受講者かは、アプリがデータベースの情報を基に判断します。

この教材の Terraform が定義するのは、図のうち **S3 の保管先とその保護設定** です。仕事を分けると次のようになります。

| 依頼 | コードの対応箇所 | そのほかに必要なこと |
|---|---|---|
| 東京に資料を保管したい | `provider "aws"` と `aws_s3_bucket` | PDF の登録、データを置ける地域の確認 |
| 誤って一般公開しにくくしたい | `aws_s3_bucket_public_access_block` | アプリの読み取り権限の限定、社員の認証・認可 |
| 差し替え前の版を残したい | `aws_s3_bucket_versioning` | 保管期限と復元手順、復元できるかの確認 |
| アプリから保管先を特定したい | `output "bucket_name"` | 出力値をアプリ設定に渡す処理 |
| 費用を分類したい | バケットの `tags` | 費用配分タグの有効化など、請求側の設定 |

予約アプリ、ネットワーク、データベース、IAM ロール、PDF 本体はこのコードに含めていません。バケットが作成されても、空の保管先から始まります。

## どのファイルから読むか

| ファイル | 読むポイント |
|---|---|
| [versions.tf](example/versions.tf) | バージョンの条件、接続先 |
| [variables.tf](example/variables.tf) | 環境の名前として何を受け付けるか |
| [main.tf](example/main.tf) | バケットと二つの保護設定 |
| [outputs.tf](example/outputs.tf) | 保管先の名前の取り出し方 |
| [.terraform.lock.hcl](example/.terraform.lock.hcl) | 今回選択されたプロバイダーの版。自動生成される記録 |
| [tests/handouts.tftest.hcl](example/tests/handouts.tftest.hcl) | テストで確かめる条件 |

設定を四つの `.tf` ファイルに分けたのは読みやすくするためです。[4-2](../04-terraform/02-language.md) のとおり、同じディレクトリの設定はまとめて解釈されます。テストは専用のファイルに書かれています。

## 環境の前提を読む

[versions.tf](example/versions.tf) の全体です。

```hcl
terraform {
  required_version = ">= 1.10.0, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-northeast-1"
}
```

- `required_version` は**本体**の許容範囲です。1.10.0 以上で、かつ 2.0.0 未満を意味します。区切りごとに数値として比べるので、1.10 は 1.9 より後の版です。
- `required_providers` は**プロバイダー**の指定です。`aws` はここで使う名前、`hashicorp/aws` は取得元の識別子です。`~> 6.0` は 6.0.0 以上 7.0.0 未満の通常リリースを許します。`~> 6.0.0` なら 6.1.0 未満となり、範囲が異なります。
- `provider "aws"` はそのプロバイダーの設定です。`ap-northeast-1` は東京リージョンの識別子です。処理の対象となる AWS アカウントは、利用する認証情報や引き受けるロールに依存します。この例はアカウントを固定していません。

ここでの構成は読解用に小さくしています。State の共有先は設定していません。複数人で運用する際に必要な権限管理や対象環境の分離については [4-4](../04-terraform/04-team-workflow.md) を参照してください。

## 理解度チェック

**問い**　東京リージョンが指定されていて、ファイルに AWS のパスワードがありません。テスト専用の安全な AWS アカウントが選ばれるでしょうか。

<details>
<summary>答えと理由</summary>

いいえ。リージョンとアカウントは別の指定です。環境に設定済みの認証情報が使われることがあります。後述のテストが実物を操作しないのは、テスト内で AWS プロバイダーを代替しているためです。

</details>

## 参考資料

- [HashiCorp — Version constraints](https://developer.hashicorp.com/terraform/language/expressions/version-constraints)
- [Terraform Registry — AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS — コスト配分タグ](https://docs.aws.amazon.com/ja_jp/awsaccountbilling/latest/aboutv2/cost-alloc-tags.html)

---

[全体目次](../README.md)　·　[この部の目次](README.md)　·　[用語集](../GLOSSARY.md)

[← 4-4　チームで変更を安全に扱う](../04-terraform/04-team-workflow.md)　｜　[→ 5-2　入力値が届く先と、バケット名の決まり方](02-values.md)
