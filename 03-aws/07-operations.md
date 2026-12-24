# 3-7　CloudWatch と CloudTrail で障害を調べる

**AWS 内の監視を始めるなら、アプリの遅さは CloudWatch、設定変更の調査は CloudTrail** を使います。段階3として記録の収集・保管を任せると、監視用サーバーの維持を省けます。複数の場所で同じ監視環境を共用できるなら、既存の仕組みに集約する方が通知の重複を減らせます。

ここでは ALB → EC2 → RDS の順で一覧を取得します。CPU は計算を担当する装置です。

## Amazon CloudWatch で何が起きているかを知る

**Amazon CloudWatch** は、AWS のサービスや自分のプログラムから数値と記録を集めて監視するサービスです。

- **メトリクス**は、時刻に対応した数値です。例として、1 分間のリクエスト数や CPU 使用率があります。
- **ログ**は、個々の出来事の記録です。例えば、アプリが一覧取得を受け取った時刻、処理の結果、各段階の所要時間を記録します。アプリのログを CloudWatch Logs に送る設定は別途必要です。
- **アラーム**は、数値が指定した条件を満たしたときに状態を変える仕組みです。通知を配信する Amazon SNS と組み合わせると、担当者に知らせることができます。

仮に次の数値が観測されたとします。数値は教材用です。実際の通知基準はサイトの目標から決めます。

| 観測箇所と指標 | 平常時 | 9 時 5 分 |
| --- | ---: | ---: |
| ALB が受けた 1 分間の依頼数 | 600 件 | 9,000 件 |
| ALB が処理先に送ってから応答が始まるまでの時間（p95） | 0.2 秒 | 4 秒 |
| 正常な処理先の数 | 2 台 | 6 台 |
| EC2 の平均 CPU 使用率 | 25% | 35% |
| RDS への接続数 | 20 | 180 |

**p95**（95 パーセンタイル）は、観測値を小さい順に見たとき、約 95% がその値以下になる境目です。処理時間の平均だけでは見えづらい、遅い依頼の状況が分かります。表の時間は ALB の `TargetResponseTime` を想定し、端末までの通信や PDF のダウンロード完了までは含みません。

台数が増えても応答は遅く、RDS への接続が増えています。まずアプリのログを使い、接続の空きを待つ時間と、データベースが命令を処理する時間を分けます。例えば前者が長い場合は、アプリが保持する接続の使い方や RDS 側の上限を調べます。後者が長い場合は、同じ行を多数の処理が更新しようとして待っていないかも調べます。接続数が多いという事実だけで原因は確定しません。

「一覧取得応答の p95 が 1 分ごとに 2 秒を超え、それが 3 回連続した」などの条件で通知するなら、一覧取得処理に絞った計測をアプリにも設けます。入力誤りに対する正常な応答、システムのエラー、一覧取得成功の件数を分け、計測値が届かない場合の扱いも決めます。

## AWS CloudTrail で誰が設定を変えたかを調べる

**AWS CloudTrail** は、AWS 上での操作の記録を調べるためのサービスです。例えば「直前にデータベースの SG を変更したのはどのロールか」は、操作時刻、実行主体、操作名、対象を照合して調べられます。

標準のイベント履歴では、そのリージョンの直近 90 日間の管理イベント（設定変更など）を確認できます。S3 の個々の PDF を取得するような**データイベント**はこの履歴に含まれず、必要に応じて別途記録を設定します。追加料金や保管期間にも注意します。

アプリのロールが PDF を取得した記録から、どの利用者が閲覧を要求したかは分かりません。アプリ側でも依頼ごとの識別番号と必要最小限の操作記録を保持します。パスワードや署名付き URL を記録せず、ログを読める人も制限します。

## 記録量も見積もる

1回あたり2 KB のログが毎秒10回なら1日約1.73 GB です。保存期間を短くすると蓄積量が減りますが、取り込み量は同じです。重複する詳細記録を減らし、失敗の理由と処理時間は残します。料金通知だけに頼らず記録量の変化も確認します。

## 理解度チェック

**問い**　処理が遅くなったとき、すぐ台数を増やしますか。

<details>
<summary>答えと理由</summary>

待ち時間の発生場所を調べます。データベースの接続待ちなら、台数を増やすと接続競合を強める場合があります。

</details>

## 参考資料

- [CloudWatch の基本用語](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/cloudwatch_concepts.html)
- [ALB のメトリクス](https://docs.aws.amazon.com/elasticloadbalancing/latest/application/load-balancer-cloudwatch-metrics.html)
- [CloudTrail イベント履歴の対象と制限](https://docs.aws.amazon.com/awscloudtrail/latest/userguide/view-cloudtrail-events.html)
- [CloudTrail のデータイベント](https://docs.aws.amazon.com/awscloudtrail/latest/userguide/logging-data-events-with-cloudtrail.html)
- [AWS Pricing Calculator](https://calculator.aws/)
- [AWS Cost Explorer](https://docs.aws.amazon.com/cost-management/latest/userguide/ce-what-is.html)
- [AWS Budgets](https://docs.aws.amazon.com/cost-management/latest/userguide/budgets-managing-costs.html)

---

[全体目次](../README.md)　·　[この部の目次](README.md)　·　[用語集](../GLOSSARY.md)

← [3-6　同じ PostgreSQL を自分で管理するか RDS に任せるか](06-rds.md)　｜　→ [3-8　小規模な Web アプリの構成と負荷の見方](08-web-scale.md)
