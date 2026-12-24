# 4-2　コードから AWS に指示が届くまで

> **選択例　資料の保管先を開発用と本番用に用意**
>
> **共通部分を再利用し、環境ごとの値だけ分ける。** 丸ごとコピーすると一方だけ修正が漏れます。要件や担当が大きく異なる部分まで共通化すると変更が互いに影響します。

> **この章の問い**　ファイルの中の名前と、AWS の画面に表示される名前はどう違うのでしょうか。

Terraform は AWS 専用のツールではありません。Terraform 本体は設定の読み取り、依存関係の判断、変更計画の組み立てなどを担当します。AWS の個々の操作を知っているのは、追加で読み込む **プロバイダー** というプログラムです。

```text
人が記述するファイル（.tf）
    │ 何を管理したいか
    ▼
Terraform 本体  ←→  管理対象の記録（State）
    │ 設定の確認、現状の照会、変更の依頼
    ▼
AWS プロバイダー
    │ AWS の API へ、実行者の権限でリクエスト
    ▼
AWS のサービス（例：Amazon S3）
```

プロバイダーを入れただけで AWS の操作権限は得られません。AWS がリクエストを許可するには [3-2 の IAM](../03-aws/02-iam.md) などによる権限の確認を通る必要があります。社員がサイトにログインする権限、アプリが PDF を読む権限、構築担当者が設定を変更する権限はそれぞれ異なります。

## 短いコードを分解する

以下は [第5部のファイル](../05-terraform-code/example/main.tf) からの抜粋です。Terraform の標準的な設定ファイルでは、**HCL（HashiCorp Configuration Language）** という記述形式を使います。英単語をすべて暗記する必要はありません。まず、外側から内側へ読んでみましょう。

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

1. **ブロック** は、先頭の種類とそれに続く波括弧で囲まれた内容から成るひとまとまりです。`resource` は外部の管理対象を定義するブロックです。管理対象を **リソース** と呼びます。
2. **ラベル** はブロックを識別する名前です。一つ目の `"aws_s3_bucket"` は種類（S3 のバケット）、二つ目の `"handouts"` はこのコードの中で付けた名前です。バケットはオブジェクトを入れる容器です。
3. **引数** は `名前 = 式` の形で渡す設定です。`bucket_prefix` は実際のバケット名の先頭部分、`force_destroy` は削除時に中身の削除も試みるかの指定です。`false` でも空のバケットは削除できます。
4. **式** は値を決める記述です。引用符付きの `"CloudStudy"` は文字列、引用符なしの `false` は真偽値の「偽」です。`tags` の右側は項目名と値を組にしたまとまりです。ここでは管理用の目印を二つ付けます。`var.environment` は入力から値を取る式です。

`aws_s3_bucket.handouts` という組み合わせを、この構成での **リソースアドレス** と呼びます。実物のバケット名は `cloudstudy-handouts-` にプロバイダーが一意になるように文字を付けて決めます。`handouts` だけを AWS の画面で検索しても、どの構成が管理しているかは断定できません。

## 値を使い回すと、関係も伝わる

```hcl
resource "aws_s3_bucket_versioning" "handouts" {
  bucket = aws_s3_bucket.handouts.id

  versioning_configuration {
    status = "Enabled"
  }
}
```

`id` はプロバイダーが示す対象の識別情報、すなわち **属性** の一つです。この種類のリソースではバケット名が入ります。`bucket = aws_s3_bucket.handouts.id` は「先ほどのバケットの名前を使う」という参照です。`"aws_s3_bucket.handouts.id"` と引用符で囲むと、単にその文字列を渡す意味に変わります。

版管理を設定するには、対象のバケットが先に存在する必要があります。このような前後関係を **依存関係** といいます。Terraform は参照から依存関係を読み取り、作成時にはバケットを先に用意します。ファイルに書かれた順序は実行順序を決めません。互いに依存しない操作は同時に進む場合があります。

## 一つのディレクトリを一つのまとまりとして読む

同じディレクトリにある Terraform の設定ファイル群を **モジュール** と呼びます。起点となるものがルートモジュールです。別のディレクトリのモジュールを明示的に呼び出せば、複数の環境で同じ設計を再利用できます。サブディレクトリの設定すべてを自動的に合わせて読む仕組みではありません。

| ブロック | 読むときの問い | 研修サイトでの例 |
|---|---|---|
| `terraform` | どのツールと依存ソフトウェアが必要か | 本体・AWS プロバイダーのバージョン範囲 |
| `provider` | どこに接続するか | AWS 東京リージョン |
| `variable` | 外から何を受け取るか | 環境を表す文字列 |
| `resource` | 何の設定を管理するか | S3 とその保護設定 |
| `data` | 管理対象にせず何を調べるか | 例えば現在の AWS アカウントの ID |
| `output` | 外へ何を返すか | 作成されたバケット名 |

`data` は参照用で、第5部の例には登場しません。データの取得にも読み取り権限が必要な場合があります。

## 理解度チェック

**問い**　`aws_s3_bucket` と `aws_s3_bucket_versioning` の両方が `handouts` というラベルです。どちらを指しているか判別できますか。

<details>
<summary>答えと理由</summary>

できます。種類を含めたアドレスが異なります。逆に、同一モジュールで同じ種類・同じ名前のリソースを二つ定義すると、別ファイルに分けても重複になります。

</details>

## 参考資料

- [HashiCorp — Providers](https://developer.hashicorp.com/terraform/language/providers)
- [HashiCorp — References to named values](https://developer.hashicorp.com/terraform/language/expressions/references)
- [HashiCorp — Files and configuration structure](https://developer.hashicorp.com/terraform/language/files)

---

[全体目次](../README.md)　·　[この部の目次](README.md)　·　[用語集](../GLOSSARY.md)

[← 4-1　インフラの設計をコードに残す](01-iac.md)　｜　[→ 4-3　変更計画を読むための三つの情報](03-plan-and-state.md)
