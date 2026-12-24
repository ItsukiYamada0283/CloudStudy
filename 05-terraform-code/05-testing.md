# 5-5　テスト結果と利用者の体験をつなげる

> **選択例　設定テストは合格したが一講座だけ資料が読めない**
>
> **登録した資料名と要求した名前を照合する。** 権限を広げても存在しない名前は直りません。全講座で同時に失敗した場合は共通の権限や接続先も優先して調べます。

> **この章の問い**　設定のテストはすべて成功しました。それでも社員が資料を読めないのはなぜでしょうか。

## 何を確かめたのか

[テストファイル](example/tests/handouts.tftest.hcl) は、構成に対して期待する条件を Terraform 自身のテスト機能で記述しています。冒頭に次の指定があります。

```hcl
mock_provider "aws" {}
```

**モック** は、実物とやり取りする部分をテスト用に置き換える仕組みです。ここではプロバイダーの設定項目や型の定義を使い、AWS にリソースを作成せずに値のつながりを確認します。各 `run` はテスト一件を表し、`command = plan` によって計画段階を検査します。

一件目の中から、公開ブロックを調べる部分を見ます。

```hcl
  assert {
    condition = alltrue([
      aws_s3_bucket_public_access_block.handouts.block_public_acls,
      aws_s3_bucket_public_access_block.handouts.ignore_public_acls,
      aws_s3_bucket_public_access_block.handouts.block_public_policy,
      aws_s3_bucket_public_access_block.handouts.restrict_public_buckets,
    ])
    error_message = "パブリックアクセスのブロックは4項目すべて有効にします。"
  }
```

`assert` は満たしてほしい条件を記します。`alltrue` は列挙した値がすべて `true` なら真を返す関数です。一つでも `false` なら、テストは失敗して `error_message` が示されます。同じテストでは、強制削除が無効であること、既定のタグの値、版管理の有効化も調べます。

## 失敗を期待するテストが成功する理由

最後のテストは、意図的に許可されない入力を与えます。

```hcl
run "reject_unknown_environment" {
  command = plan

  variables {
    environment = "production"
  }

  expect_failures = [var.environment]
}
```

`expect_failures` は、どの対象で検査に失敗することを期待するかを示します。ここでは [5-2 の入力検査](02-values.md) が `production` を拒否すれば、テストとしては成功です。誤った値が通ってしまった場合や、無関係なエラーで止まった場合を成功扱いにはしません。

## 付属コードの確認結果

Terraform 本体 1.12.2、AWS プロバイダー 6.75.0 の定義を使い、書式と構成を検証したうえで次の三件を確認しました。許容するバージョン範囲のすべてを試したわけではありません。

| テスト名 | 与えた条件 | 期待した結果 | 結果 |
|---|---|---|---|
| `handouts_defaults` | 入力なし | `dev`、強制削除なし、公開ブロック全項目が有効、版管理が有効 | 合格 |
| `production_tag` | `prod` | バケットのタグが `prod` | 合格 |
| `reject_unknown_environment` | `production` | 環境名の検査で拒否 | 合格 |

このテストは、例えば保護設定の `bucket` が実際にどのバケットを指すかまで検証していません。現在のコードでは両方が `aws_s3_bucket.handouts.id` を参照していることを本文と照らして確認できます。実際のアクセス権、ネットワーク、料金、データの復元可否はテストの範囲外です。

## 総合事例　予約済みの社員だけが PDF を読めない

新しい研修の公開後、次の報告が届きました。

- 予約は成功する。予約履歴にも研修 42 が表示される。
- 研修 42 の資料を開くとエラーになる。研修 41 の資料は読める。
- アプリの記録では、研修 42 の受講資格の照合には成功し、S3 の `GetObject` に対して `403 AccessDenied`（アクセス拒否）が返っている。

この情報から、どこまで絞れるでしょうか。

| 観察 | 読み取れること | まだ分からないこと |
|---|---|---|
| 予約履歴が表示された | 予約情報を表示する処理は動いた | PDF の場所と権限が正しいか |
| 研修 41 の PDF は読めた | 少なくとも一部の配布経路は機能している | 両講座が同じバケット、同じ権限を使うか |
| S3 から拒否応答が返った | S3 とのやり取りは応答を受け取る段階まで進んだ | キーの間違い、対象がない、権限の不足などのどれか |

例えば、資料担当者は `handouts/course-42/guide.pdf` に登録し、アプリが `handout/course-42/guide.pdf` を要求していたとします。`s` が一文字抜けています。読み取ってよい範囲が `handouts/*` だけなら、誤った名前はその範囲に入りません。さらに、S3 では存在しないオブジェクトを要求したとき、バケット内の一覧を取得する `s3:ListBucket` 権限がないと、`404`（見つからない）ではなく `403` が返る場合があります。

この例なら、先に要求した正確なバケット名・キーと登録先を照合し、実際のロールと許可範囲を確認します。原因が名前の不一致と分かれば参照を修正します。公開範囲を広げる理由はありません。最後に、受講者が正しい版を読めることと、未予約者が読めないことの両方を確かめます。

## 理解度チェック

**問い**　問い合わせに対して「Terraform のテストが三件とも合格した」とだけ返すと、どんな情報が足りませんか。

<details>
<summary>答えと理由</summary>

テストが保証した範囲と、利用者が必要としている機能の間にある情報です。コードで確認した条件、実際に失敗した処理、調べた記録、原因と対策、復旧後に誰がどの資料を読めたかを分けて説明します。保管先の設定が正しくても、資料の登録先やアプリの判断に問題があれば業務は成立しません。

</details>

## 参考資料

- [HashiCorp — Terraform tests](https://developer.hashicorp.com/terraform/language/tests)
- [HashiCorp — Mocks](https://developer.hashicorp.com/terraform/language/tests/mocking)
- [Amazon S3 — GetObject の権限とエラー](https://docs.aws.amazon.com/AmazonS3/latest/API/API_GetObject.html)

---

[全体目次](../README.md)　·　[この部の目次](README.md)　·　[用語集](../GLOSSARY.md)

[← 5-4　変更計画の記号から、データへの影響を読む](04-plan-review.md)　｜　[→ 全体を振り返る](../README.md)
