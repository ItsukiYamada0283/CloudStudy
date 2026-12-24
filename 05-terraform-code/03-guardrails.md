# 5-3　公開の防止、版の保存、削除の違い

> **選択例　担当者が誤って PDF を上書きする**
>
> **過去の版を残す設定を選ぶ。** 一般公開を防ぐ設定だけでは正規の担当者の上書きは防げません。旧版の永久削除にも備えるなら独立したバックアップも検討します。

> **この章の問い**　「非公開」「上書きしても戻せる」「削除できない」は、どれも同じ保護設定で実現できるでしょうか。

[main.tf](example/main.tf) に登場する `resource` は三つです。どれも `handouts` という名前ですが、管理するものが違います。

```text
aws_s3_bucket.handouts                 ← 保管先そのもの
    │
    ├─ id を渡す → aws_s3_bucket_public_access_block.handouts
    │                                      公開につながる設定を制限
    └─ id を渡す → aws_s3_bucket_versioning.handouts
                                           同じキーの過去の版を残す
```

二つの設定はどちらも `bucket = aws_s3_bucket.handouts.id` で対象を特定します。バケット作成後、二つの設定の間に決まった順番はありません。ファイルへの記載順だけを根拠に「版管理の時点で公開ブロックの設定が済んだ」とは言えません。

## 四つの公開ブロックを読む

```hcl
resource "aws_s3_bucket_public_access_block" "handouts" {
  bucket = aws_s3_bucket.handouts.id

  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = true
  restrict_public_buckets = true
}
```

S3 の **ACL（アクセス制御リスト）** はバケットや個々のオブジェクトに付けて権限を指定する仕組みです。**バケットポリシー** はバケットに付け、誰に何の操作を許可・拒否するかを記す規則です。新しい汎用バケットでは既定で ACL が無効で、パブリックアクセスのブロックもすべて有効です。例では意図をコードに残し、バケット単位の四つの設定を管理対象にしています。

| `true` にした設定 | 何が起きるか |
|---|---|
| `block_public_acls` | 公開 ACL を付ける書き込み要求を拒否する |
| `ignore_public_acls` | すでにある公開 ACL による許可をアクセス判定で無視する。ACL 自体を削除する機能ではない |
| `block_public_policy` | S3 が公開と判定する新しいバケットポリシーの設定を拒否する。既存の規則を書き直す機能ではない |
| `restrict_public_buckets` | 公開と判定されたポリシーを持つバケットへのアクセスを、原則として所有アカウント内の権限を持つ主体と AWS サービスに制限する。別アカウントへの個別の許可にも影響し得る |

どの項目も「研修 42 を予約した社員」という条件を調べません。同じアカウントのアプリが正当な権限で PDF を取得し、誤って別の社員に返す事故は残ります。[IAM とアプリの認可](../03-aws/02-iam.md) も設計する理由です。

## 過去の版を残す

```hcl
resource "aws_s3_bucket_versioning" "handouts" {
  bucket = aws_s3_bucket.handouts.id

  versioning_configuration {
    status = "Enabled"
  }
}
```

`Enabled` は有効です。同じキーに修正版を保存すると、新しい版が作られます。S3 では初めて版管理を有効にしたとき、設定が行き渡るまでに時間がかかることがあります。AWS はこの場合、書き込みや削除の前に **15分待つ**ことを推奨しています。Terraform が依存関係の順番を守っても、外部サービス内の反映時間までは消えません。

一度有効にしたバケットは版管理を一時停止（`Suspended`）できますが、一度も有効にしていない状態には戻せません。過去の版は一時停止しても自動で消えず、保存料もかかります。必要な復旧期間と、機密情報をいつまで保管してよいかを両方考えます。

## 削除の場面で、どこまで守られるか

最初のバケット定義には `force_destroy = false` とありました。これは Terraform の AWS プロバイダーによるバケット削除時の挙動に関する指定です。

| 起きたこと | この例での結果 |
|---|---|
| 通常の削除操作で、版を指定せず PDF を削除 | 版管理が有効なら削除マーカーが付き、過去の版が残り得る |
| 権限のある人が特定の版を永久削除 | その版は S3 の版管理だけでは復旧できない |
| Terraform が、過去の版や削除マーカーが残るバケットの削除を試みる | 中身を強制削除しないため、通常は空でないとしてバケットの削除が失敗する |
| Terraform が、完全に空のバケットの削除を試みる | 権限などの条件がそろえば削除できる |

バケットの削除が失敗した場合でも、先に別の保護設定が変更・削除されている可能性があります。「失敗したので変更はゼロ」と判断せず、実物を確認します。

## 理解度チェック

**問い**　過去の版を含めてすべて削除できる権限を予約アプリに付けても、`force_destroy = false` なら安心でしょうか。

<details>
<summary>答えと理由</summary>

いいえ。この設定はアプリによる API 操作を制限しません。資料の配布だけを行うアプリには、該当する資料の読み取りに絞った権限を与えます。復元や削除を担当する人の権限は別に管理します。

</details>

## 参考資料

- [Amazon S3 — パブリックアクセスのブロック](https://docs.aws.amazon.com/ja_jp/AmazonS3/latest/userguide/access-control-block-public-access.html)
- [Amazon S3 — バージョニングの有効化と反映時間](https://docs.aws.amazon.com/ja_jp/AmazonS3/latest/userguide/manage-versioning-examples.html)
- [AWS プロバイダー — 公開ブロック](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_public_access_block)
- [AWS プロバイダー — 版管理](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_versioning)

---

[全体目次](../README.md)　·　[この部の目次](README.md)　·　[用語集](../GLOSSARY.md)

[← 5-2　入力値が届く先と、バケット名の決まり方](02-values.md)　｜　[→ 5-4　変更計画の記号から、データへの影響を読む](04-plan-review.md)
