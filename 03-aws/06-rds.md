# 3-6　同じ PostgreSQL を自分で管理するか RDS に任せるか

**表を組み合わせて検索・更新する Web アプリで、データベースの運用を新たに用意するなら Amazon RDS for PostgreSQL** を第一候補にします。PostgreSQL は複数の表を関連付けて管理するソフトで、SQL は検索や更新を指示する言語です。

| 比較 | 自社機器または EC2 に導入（段階0・1） | RDS を利用（段階3） |
|---|---|---|
| 最初の準備 | ソフトの導入と更新、複製、バックアップを構成 | 対応版、容量、保持期間、予備構成を選択 |
| 保守 | OS とデータベース両方の更新と障害対応 | 更新時期や互換性の確認、復元・再接続試験 |
| 調整 | OS や追加機能まで広く変更できる | 対応する設定や拡張機能の範囲で調整 |
| 共通作業 | 表の設計、遅い検索の改善、データの正しさの検証 | 同左 |

自社で複数のデータベースを同じ手順で保守でき、細かな内部調整による改善が多い場合は自社運用の価値が上がります。EC2 に載せるだけではデータベースの更新手順は減りません。

## 両案に残る実装を読む

二人が同じ行の第3版を開いて編集するとします。後の保存で先の変更が消えるのを防ぐため、画面で開いた版を条件に含めます。

```sql
UPDATE entries
SET title = '新しい見出し', version = version + 1
WHERE id = 42 AND version = 3
RETURNING version;
```

先に保存が確定すれば版は4です。通常の PostgreSQL の既定の分離レベル（同時処理中にどの変更が見えるかの規則）では、後の更新は条件に合わず0行になります。アプリは変更が反映されなかったことを伝え、最新版の確認を促します。実際には利用者の編集権限も検証し、入力値は SQL 本文と分けて渡します。

## RDS が受け持つ範囲

アプリは RDS が提供する接続先を示す名前（エンドポイント）とポートを使い、データベース利用者として認証を受けます。今回の構成は外部への公開を無効にし、アプリからの接続だけを許可します。接続時は暗号化と証明書の確認を行い、認証情報をコードに埋め込みません。

| 機能 | 役割 | 利用者が考えること |
| --- | --- | --- |
| マルチ AZ の DB インスタンス配置 | 通常の書き込み先とは別の AZ に待機先を置き、同期して変更を反映。障害時は切り替える | この方式の待機先は読み取りには使えない。接続断と再接続を想定する |
| リードレプリカ | 変更を時間差で反映する読み取り用の複製 | 一覧表示には便利でも、最新の値を保証できない |
| 自動バックアップ | 保持期間内の復元可能な時点を選び、新しい DB インスタンスへ復元できる | 復元後のデータ確認、接続先の変更、復元時点以降の更新の扱い |

## 理解度チェック

**問い**　RDS の待機先で誤更新を防げますか。

<details>
<summary>答えと理由</summary>

正しい更新も誤更新も複製されます。更新条件の検証と過去の状態からの復元を別に設計します。

</details>

## 参考資料

- [RDS の概要](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/Welcome.html)
- [マルチ AZ の DB インスタンス配置](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/Concepts.MultiAZSingleStandby.html)
- [リードレプリカ](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_ReadRepl.html)
- [指定時点への復元](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_PIT.html)
- [PostgreSQL のトランザクション分離と更新時の挙動](https://www.postgresql.org/docs/current/transaction-iso.html)

---

[全体目次](../README.md)　·　[この部の目次](README.md)　·　[用語集](../GLOSSARY.md)

← [3-5　S3 で保存し CloudFront で配信する](05-s3.md)　｜　→ [3-7　CloudWatch と CloudTrail で障害を調べる](07-operations.md)
