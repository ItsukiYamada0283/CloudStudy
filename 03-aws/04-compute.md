# 3-4　EC2・Fargate・Lambda から実行先を選ぶ

同じ「一覧を返す」「編集内容を保存する」という API を実装します。**一つの Web アプリとしてまとめて変更するなら ECS と Fargate、短く独立した処理が時々走るなら Lambda、OS の調整を頻繁に行うなら EC2** を第一候補にします。

## 何を渡すかで運用が変わる

| 比較 | 段階1 EC2 | 段階2 ECS ＋ Fargate | 段階2 Lambda |
|---|---|---|---|
| 配布するもの | OS 上に実行用ソフトとアプリを導入 | アプリと必要な部品をまとめたコンテナイメージ | 呼び出される関数と必要な部品 |
| 要求の入口の例 | ALB から常駐アプリへ | ALB から実行中のコンテナへ | API Gateway が URL に対応する関数へ |
| 学習・導入 | OS、起動設定、更新手順 | イメージ作成、実行単位の設定、正常性の確認 | 入出力形式、実行権限、時間上限 |
| 更新時の作業 | OS と全ソフトを更新 | イメージ内の部品を更新して再配布 | 関数の部品と実行言語の対応版を更新 |
| 能力と料金 | 台数と稼働時間。空いていても負担 | 割り当てた処理能力とメモリの時間分 | 通常のオンデマンド実行は回数と実行時間・メモリ量など |

**コンテナ**は、プログラムをほかの処理と分離して動かす仕組みです。Amazon ECS がどのイメージを何個動かすかを管理し、Fargate が実行用サーバーを管理します。イメージに含めた基本ソフトの更新は自社に残ります。

## 同じ編集処理を変更するなら

一覧・編集・検索で共通の確認処理を毎週変えるなら、一つのアプリにまとめて一度にテストできる構成が便利です。EC2 でも可能ですが、OS を個別に調整しないなら Fargate で更新作業を減らせます。仮想マシンの更新がすでに自動化されているなら、コンテナ化の学習時間を省ける EC2 が有利になります。

時々呼ばれる短い処理なら、Lambda で待機台数を決めずに始められます。複数の URL を一つの関数で扱うこともできます。久しぶりの実行で初期化に時間がかかる場合や、同時実行の急増でデータベース接続が不足する場合を測定します。API Gateway やログの料金も加えます。

## 台数を増やす前に

ALB は処理先に定期的に問い合わせて状態を確認します。台数の自動調整は別途、EC2 Auto Scaling や ECS のサービスの自動スケーリングで設定します。増設には時間がかかります。どの処理先でも続きが扱えるよう、ログイン状態や保存済みファイルを一台のメモリやディスクだけに残さない設計が役立ちます。

## 理解度チェック

**問い**　常に要求がある場合も Lambda が最安でしょうか。

<details>
<summary>答えと理由</summary>

常時実行では待機を減らす利点が小さくなります。実行時間と回数、常駐時の必要台数、保守時間を比較します。

</details>

## 参考資料

- [Amazon EC2 の概要](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/concepts.html)
- [ALB のターゲットグループと通信方式](https://docs.aws.amazon.com/elasticloadbalancing/latest/application/load-balancer-target-groups.html)
- [ALB のヘルスチェック](https://docs.aws.amazon.com/elasticloadbalancing/latest/application/target-group-health-checks.html)
- [EC2 Auto Scaling の仕組み](https://docs.aws.amazon.com/autoscaling/ec2/userguide/what-is-amazon-ec2-auto-scaling.html)
- [AWS Fargate と ECS](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/AWS_Fargate.html)
- [AWS Lambda の概要](https://docs.aws.amazon.com/lambda/latest/dg/welcome.html)
- [関連サービスの公式解説](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/AWS_Fargate.html)

---

[全体目次](../README.md)　·　[この部の目次](README.md)　·　[用語集](../GLOSSARY.md)

← [3-3　VPC で通信経路を設計する](03-vpc.md)　｜　→ [3-5　S3 で保存し CloudFront で配信する](05-s3.md)
