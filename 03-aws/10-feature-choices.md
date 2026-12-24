# 3-10　検索・メール・待ち行列をどこまで任せるか

段階3のサービスを加えると専門機能を使えます。その代わりに、片方だけ成功したときの処理が増えます。**同じ結果を返せるなら、追加で減る仕事が連携の手間より大きい機能から採用します。**

| 機能 | 小さく始める第一候補 | サービスを選ぶ理由 | 新たに必要な実装 |
|---|---|---|---|
| 検索 | PostgreSQL の索引（検索用の目印）と SQL。保存直後の内容も同じ場所で探せる | 検索結果の順位付けや表記の違いへの対応を頻繁に調整するなら Amazon OpenSearch Service の検索機能を使える | 検索用コピーの同期、削除の反映、反映待ちの表示 |
| メール | 送信基盤を新設するなら Amazon SES。送信サーバーの運用を省ける | 宛先や本文を渡して送信し、不達の通知を受け取れる | 送信元の確認、不達先への再送防止。共用の送信機能で対応済みなら再利用する |
| 時間のかかる処理 | 少量なら同じ DB に処理待ちの行を保存。更新と同時に記録できる | 集中時の処理を平準化するなら Amazon SQS が受け渡しと再配信を担当 | 重複実行の防止、失敗記録、未処理件数の監視 |

## 保存と通知の関係を追う

```mermaid
flowchart LR
 A["保存要求"] --> B["データと通知予定を同時に記録"]
 B --> C["画面に保存完了を返す"]
 B --> D["別の処理が通知予定を読む"]
 D --> E["SQS に依頼"]
 E --> F["送信処理が SES を呼ぶ"]
```

待ち行列は依頼を一時的にため、処理できる順に取り出す仕組みです。通知予定をデータと一緒に確定すれば、保存直後にアプリが止まっても送るべき依頼が残ります。SQS は標準キューでは同じ依頼を複数回渡す場合があります。

処理ごとに番号を付け、完了済みなら送信を省きます。ただし送信成功直後、完了記録前に止まれば送れたか判断できない場合が残ります。再送の方針まで含めて比較します。少量なら図の SQS を省き、通知予定を読む処理が直接 SES を呼ぶ方が調査しやすくなります。

## 理解度チェック

**問い**　SQS を追加すれば通知が必ず一度だけ届きますか。

<details>
<summary>答えと理由</summary>

重複配信や送信先の不達があり得ます。依頼番号による確認や不達時の扱いはアプリ側に残ります。

</details>

## 参考資料

- [Amazon Cognito ユーザープール](https://docs.aws.amazon.com/cognito/latest/developerguide/cognito-user-pools.html)
- [SQLite の適用範囲](https://www.sqlite.org/whentouse.html)
- [Amazon OpenSearch Service](https://docs.aws.amazon.com/opensearch-service/latest/developerguide/what-is.html)
- [Amazon SES](https://docs.aws.amazon.com/ses/latest/dg/Welcome.html)
- [Amazon SQS の標準キュー](https://docs.aws.amazon.com/AWSSimpleQueueService/latest/SQSDeveloperGuide/standard-queues.html)
- [AWS — 取引と送信依頼を一緒に記録する設計](https://docs.aws.amazon.com/prescriptive-guidance/latest/cloud-design-patterns/transactional-outbox.html)

---

[全体目次](../README.md)　·　[この部の目次](README.md)　·　[用語集](../GLOSSARY.md)

← [3-9　文章要約をローカル LLM と Amazon Bedrock で比べる](09-local-llm-bedrock.md)　｜　→ [3-11　設計レビューで採用案を決める](11-design-review.md)
