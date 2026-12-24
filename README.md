# CloudStudy | Web アプリから学ぶクラウド入門

クラウドは、ネットワーク経由で計算能力や保存場所、ログインなどの機能を必要に応じて使える仕組みです。このリポジトリでは、クラウド未経験の IT エンジニアが、新しい Web アプリの設計で何を自分で作り、何をサービスに任せるかを学びます。

**[最初の章を読む](01-cloud-basics/01-what-is-cloud.md)**　｜　[用語集](GLOSSARY.md)　｜　[判断シート](DECISION.md)　｜　[比較の応用例](CASES.md)　｜　[費用と人時の試算表](comparison.xlsx)　｜　[教材の要件](REQUIREMENTS.md)

## 自分たちで変更したい部分から考える

| 任せる範囲 | 自分たちで主に扱うもの | 代表例 |
|---|---|---|
| 0 自社管理 | 機器からアプリまで | 自社サーバー |
| 1 仮想マシン | OS からアプリまで | EC2 |
| 2 実行環境 | 独自コードと必要な部品 | Fargate、Lambda |
| 3 機能 | 画面や処理から機能を呼ぶ部分 | Cognito、RDS、S3 |
| 4 完成品 | 設定、利用者、データ | SaaS |

この数字は教材内の整理です。例えば独自の処理は段階2で動かし、ログインだけ段階3に任せられます。第1〜3部では同じ機能を実現できる案を比較し、第4〜5部では独立した題材で Terraform のコードを読みます。契約や環境の作成は不要です。

## 目次

### [第1部　クラウドとは何か、どこまで任せられるか](01-cloud-basics/README.md)

- [1-1　クラウドとは何か、どこまで任せられるか](01-cloud-basics/01-what-is-cloud.md)
- [1-2　ブラウザーからデータ保存までを分解する](01-cloud-basics/02-request-journey.md)
- [1-3　IaaS・PaaS・サーバーレス・SaaS の違い](01-cloud-basics/03-service-models.md)
- [1-4　任せた後に自分たちが守るもの](01-cloud-basics/04-operations.md)

### [第2部　同じ Web アプリを五つの段階で比較する](02-on-premises/README.md)

- [2-1　五つの段階を同じ尺度で比べる](02-on-premises/01-operations.md)
- [2-2　学習・導入・保守と支払いを分ける](02-on-premises/02-costs.md)
- [2-3　同じ障害からの復旧で保守性を比べる](02-on-premises/03-recovery.md)
- [2-4　同じ Web アプリを三つの構成で比較する](02-on-premises/04-decision.md)

### [第3部　Web アプリの設計から AWS サービスを選ぶ](03-aws/README.md)

- [3-1　Web アプリの役割と AWS サービスの対応](03-aws/01-regions-and-accounts.md)
- [3-2　Cognito と IAM で二種類の権限を分ける](03-aws/02-iam.md)
- [3-3　VPC で通信経路を設計する](03-aws/03-vpc.md)
- [3-4　EC2・Fargate・Lambda から実行先を選ぶ](03-aws/04-compute.md)
- [3-5　S3 で保存し CloudFront で配信する](03-aws/05-s3.md)
- [3-6　同じ PostgreSQL を自分で管理するか RDS に任せるか](03-aws/06-rds.md)
- [3-7　CloudWatch と CloudTrail で障害を調べる](03-aws/07-operations.md)
- [3-8　小規模な Web アプリの構成と負荷の見方](03-aws/08-web-scale.md)
- [3-9　文章要約をローカル LLM と Amazon Bedrock で比べる](03-aws/09-local-llm-bedrock.md)
- [3-10　検索・メール・待ち行列をどこまで任せるか](03-aws/10-feature-choices.md)
- [3-11　設計レビューで採用案を決める](03-aws/11-design-review.md)
- [第1〜3部の総括　Web アプリにクラウドを使うメリット](03-aws/12-cloud-benefits.md)

### [第4部　Terraform の基本と運用](04-terraform/README.md)

- [4-1　インフラの設計をコードに残す](04-terraform/01-iac.md)
- [4-2　コードから AWS に指示が届くまで](04-terraform/02-language.md)
- [4-3　変更計画を読むための三つの情報](04-terraform/03-plan-and-state.md)
- [4-4　チームで変更を安全に扱う](04-terraform/04-team-workflow.md)

### [第5部　実際の Terraform コードを読む](05-terraform-code/README.md)

- [5-1　研修サイトの要件をコードに対応させる](05-terraform-code/01-scope.md)
- [5-2　入力値が届く先と、バケット名の決まり方](05-terraform-code/02-values.md)
- [5-3　公開の防止、版の保存、削除の違い](05-terraform-code/03-guardrails.md)
- [5-4　変更計画の記号から、データへの影響を読む](05-terraform-code/04-plan-review.md)
- [5-5　テスト結果と利用者の体験をつなげる](05-terraform-code/05-testing.md)

[Terraform の構成ファイル](05-terraform-code/example/)　·　[テストコード](05-terraform-code/example/tests/handouts.tftest.hcl)
