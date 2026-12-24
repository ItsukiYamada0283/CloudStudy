# 5-4　変更計画の記号から、データへの影響を読む

> **選択例　保管先を費用集計で見分けたい**
>
> **分類用のタグを変える。** 実物の名前を変えると作り直しとデータ移行が必要です。名前そのものが契約上の必須条件なら移行を計画します。

> **この章の問い**　「3件作成」と出たとき、バケットは何個できる予定でしょうか。

## 初回の計画を読む

以下は付属テストで得られた初回の計画から、確認したい行を抜粋したものです。AWS の応答をテスト用に置き換えています。実際に AWS に変更を加えた記録ではありません。

```text
  # aws_s3_bucket.handouts will be created
      + bucket_prefix               = "cloudstudy-handouts-"
      + force_destroy               = false
      + id                          = (known after apply)

  # aws_s3_bucket_public_access_block.handouts will be created
      + block_public_acls       = true
      + block_public_policy     = true
      + bucket                  = (known after apply)
      + ignore_public_acls      = true
      + restrict_public_buckets = true

  # aws_s3_bucket_versioning.handouts will be created
      + bucket = (known after apply)
          + status     = "Enabled"

Plan: 3 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + bucket_name = (known after apply)
```

`#` の右にあるアドレスを [main.tf](example/main.tf) と照合します。最初がバケット本体、次が公開ブロック、最後が版管理です。**一つのバケットと二つの設定で、Terraform の管理対象は計三つ**です。出力値の増加はこの件数には含まれません。

`(known after apply)` は「適用後に判明する値」です。今回のバケット名は自動で決まるため、バケットの `id`、二つの設定の `bucket`、出力の `bucket_name` がいずれも未確定です。参照関係をコードでたどれば、これらが同じ値になる意図を確認できます。未確定は「空文字にする」「何でもよい」という意味ではありません。

## 更新と置換で何が変わるか

以下は別の変更依頼を想定した**説明用の差分**です。画面の全行を再現したものではありません。

| 記号 | 意味 | 確かめたいこと |
|---|---|---|
| `+` | 作成 | 新しい料金、作成する対象の重複 |
| `~` | 既存の対象を更新 | 変更前後の値、停止や権限への影響 |
| `-` | 削除 | 保存データや依存先、復元手段 |
| `-/+` | 古い対象を削除してから新しい対象を作る置換 | 停止時間、名前や識別子の変化、データの消失 |
| `+/-` | 新しい対象を作ってから古い対象を削除する置換 | 並行稼働の費用、名前の重複、移行と切り替え |

削除と作成はどちらも件数に現れるため、集計だけを見ると、一件の置換と無関係な一件ずつの削除・作成を区別できません。

### 依頼 A　プロジェクトの分類名を直したい

```text
  ~ tags = {
      ~ "Project" = "CloudStudy" -> "EmployeeTraining"
    }
```

この行ではタグの値が左から右に変わります。依頼と一致しますが、タグで費用を集計したり、操作権限を決めたりする仕組みがあると影響が広がります。バケットが同じでも、関連する運用ルールの確認は必要です。

### 依頼 B　バケット名の先頭を短くしたい

```text
-/+ resource "aws_s3_bucket" "handouts" {
      ~ bucket_prefix = "cloudstudy-handouts-" -> "training-" # forces replacement
    }
```

`forces replacement` は、その変更に作り直しが必要であることを示します。S3 のバケット名をその場で変更することはできません。新しい保管先を作っても、PDF や過去の版は自動的に引き継がれません。アプリが以前の名前を使い続ければ、配布も止まります。

この例の保管先に研修資料が残っているなら、**この計画のまま承認するのは避けます**。何のために名前を直すかを確認し、分類が目的ならタグで足りるかを考えます。移行が必要なら、別の保管先の用意、版を含む移行範囲、更新中のデータの扱い、権限と件数の照合、アプリの切り替え、切り戻しの期限を決めます。

### 依頼 C　コード内の呼び名だけ整理したい

S3 の名前を変えず、Terraform 内で `handouts` を `materials` と呼びたい場合もあります。参照とラベルを書き換えるだけでは、古いアドレスが消えて新しいアドレスが登場するため、削除と作成が提案され得ます。

次は、バケット本体のアドレスの変更を伝える **`moved` ブロック**の例です。付属の構成には含まれません。

```hcl
moved {
  from = aws_s3_bucket.handouts
  to   = aws_s3_bucket.materials
}
```

新しいラベルと参照に合わせてこの対応を宣言すると、Terraform は以前の管理対象を新アドレスで引き継いで差分を計算できます。バケット名や中身を移す操作ではありません。保護設定側のラベルも変えるなら、各アドレスの対応も別途必要です。

## 理解度チェック

**問い**　依頼は「コード内の名前を読みやすくするだけ」でした。計画に古いバケットの削除と、新しい空のバケットの作成が出ています。何を調べますか。

<details>
<summary>答えと理由</summary>

実物の名前を決める引数まで変更していないか、旧アドレスから新アドレスへの対応が示されているか、正しい State を参照しているかを確認します。既存資料を保持する依頼に対し削除が出る理由を説明できるまで、承認を保留します。

</details>

## 参考資料

- [HashiCorp — Resource behavior](https://developer.hashicorp.com/terraform/language/resources/behavior)
- [HashiCorp — Refactor modules](https://developer.hashicorp.com/terraform/language/modules/develop/refactoring)
- [Amazon S3 — バケットの命名規則](https://docs.aws.amazon.com/ja_jp/AmazonS3/latest/userguide/bucketnamingrules.html)

---

[全体目次](../README.md)　·　[この部の目次](README.md)　·　[用語集](../GLOSSARY.md)

[← 5-3　公開の防止、版の保存、削除の違い](03-guardrails.md)　｜　[→ 5-5　テスト結果と利用者の体験をつなげる](05-testing.md)
