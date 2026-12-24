# 5-2　入力値が届く先と、バケット名の決まり方

> **選択例　本番データを開発者の誤操作から守る**
>
> **本番と開発でアカウントや権限、管理記録を分ける。** 名前やタグだけでは操作を防げません。単に費用を分類する目的ならタグだけでも役に立ちます。

> **この章の問い**　`dev` を `prod` に書き換えると、本番用の保管先が新しく作られるでしょうか。

設定を読むときは、値を渡す側と受け取る側を組で見ます。この例には二つの流れがあります。人が指定する環境名はタグへ、プロバイダーが決めるバケット名は保護設定と出力へ渡ります。

## 入力の条件を読む

[variables.tf](example/variables.tf) は、`environment` という入力変数を定義しています。**変数**とは、値に名前を付けて別の場所から参照できるようにしたものです。

```hcl
variable "environment" {
  description = "研修資料の利用環境を示すタグの値"
  type        = string
  default     = "dev"
  nullable    = false

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "environment には dev または prod を指定してください。"
  }
}
```

`description` は用途の説明です。`type` は許す値の種類で、`string` は文字列を表します。`default` は省略されたときの値です。`nullable = false` により、この変数を参照する側には `null`（値がないこと）は渡りません。今回は既定値があるため、明示的な `null` にも既定値が使われます。

`validation` は入力を検査します。`contains` は、一覧の中に指定された値があるかどうかを返す関数です。`var.environment` が `dev`（開発）か `prod`（本番）のときだけ条件が成り立ちます。

| 入力 | 条件の結果 | タグに渡る値 |
|---|---|---|
| 指定なし | 既定値で成立 | `dev` |
| `"prod"` | 成立 | `prod` |
| `"production"` | 不成立 | エラーメッセージが出る |
| `"Dev"` | 不成立 | 大文字と小文字は区別される |

この検査で分かるのは値の表記が許されているかです。実行者が本番担当者かどうかは分かりません。

## バケットの定義を読む

[main.tf](example/main.tf) の最初のブロックに、入力の受け取り場所があります。

```hcl
resource "aws_s3_bucket" "handouts" {
  bucket_prefix = "cloudstudy-handouts-"
  force_destroy = false

  tags = {
    Project     = "CloudStudy"
    Environment = var.environment
  }
}
```

`tags` はリソースを分類するための名前と値の組です。`Project` は固定、`Environment` だけが変数を参照しています。同じアカウント・同じ State で、ほかに変更がなければ、`dev` から `prod` に変えたときに想定されるのは**既存バケットのタグの更新**です。新しいバケットへのコピーや本番環境の分離は起きません。タグを利用した権限制御や自動処理が別途ある場合は、その影響も調べます。

`bucket_prefix` は名前の先頭部分を指定します。名前を一意にするための文字列が追加されるので、最初の計画時には完全な名前がまだ分かりません。`force_destroy = false` は、バケットを削除するときにプロバイダーが中身をまとめて消さないための設定です。削除については次章で詳しく見ます。

## 四つの名前を区別する

| 表記 | どこで使うか |
|---|---|
| `aws_s3_bucket.handouts` | Terraform がこのリソースを指すためのアドレス |
| `cloudstudy-handouts-xxxxx` | S3 のバケット名の一例。末尾の `xxxxx` は説明用 |
| `handouts/course-42/guide.pdf` | バケットに保存するオブジェクトのキーの例。コードには含めていない |
| `Environment = dev` | バケットの用途を人やツールが見分けるためのタグ |

Terraform の `handouts` とキーの先頭の `handouts/` は独立に付けた名前です。片方を変えても、もう片方は連動して変わりません。

## 名前を取り出す式を追う

[outputs.tf](example/outputs.tf) の `value` はバケットを参照します。

```hcl
output "bucket_name" {
  description = "研修資料の保管先としてアプリが参照するバケット名"
  value       = aws_s3_bucket.handouts.id
}
```

このリソースの `id` は実際のバケット名です。`bucket_name` は、その値を構成の外から取り出すために付けた出力名です。出力はアプリに自動登録されません。登録先と渡し方を別途決めます。バケット名を知っていること自体も、PDF を取得する権限にはなりません。

## 理解度チェック

**問い**　担当者は「開発用・本番用を両方残したい」と言っています。変数で両方の名前を許可するだけでは、なぜ足りないのでしょうか。

<details>
<summary>答えと理由</summary>

一つの入力変数はこの例では一度に一つの値を受け取り、一つのバケットのタグに使われます。二つを並存させるなら、別々の管理対象として定義する必要があります。例えば開発用と本番用のアカウント・State・実行権限を分け、それぞれが自身のバケットを管理する設計があります。

</details>

## 参考資料

- [HashiCorp — Input variables](https://developer.hashicorp.com/terraform/language/values/variables)
- [HashiCorp — Output values](https://developer.hashicorp.com/terraform/language/values/outputs)
- [AWS プロバイダー — aws_s3_bucket](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket)

---

[全体目次](../README.md)　·　[この部の目次](README.md)　·　[用語集](../GLOSSARY.md)

[← 5-1　研修サイトの要件をコードに対応させる](01-scope.md)　｜　[→ 5-3　公開の防止、版の保存、削除の違い](03-guardrails.md)
