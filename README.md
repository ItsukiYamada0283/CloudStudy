# CloudStudy | はじめてのクラウド設計

CloudStudy は、**クラウドの利用経験がない IT エンジニア**のための学習用リポジトリです。今回はクラウド事業者の一例として Amazon Web Services（AWS）を取り上げ、最後にインフラの設定をコードで管理する Terraform を読み解きます。

## 同じ Web アプリを作れるなら、何で選ぶのか

**自分で管理する手間と、サービスを利用するための手間のどちらが小さいか**を比べます。両案で性能・機能・安全性をそろえた新規開発がテーマです。

| 自社で管理する価値 | クラウドのサービスに任せる価値 |
|---|---|
| 使い慣れた技術を組み合わせ、内部の処理を直接変更できる | 機器の管理や更新の仕組みを製品ごとに作らずに済む |
| 代わりに、故障の調査や復元までできる人を確保する | 代わりに、サービス固有の操作や権限、通信失敗の扱いを覚える |

仮想マシンだけを借りても、その中に自分で入れたソフトの保守は残ります。そこで「自社設備」「AWS で機器だけ借りる」「AWS にデータベースの保守も一部任せる」の三案に分けて比較します。

## 読み進め方

1. [第1部　選ぶ原則](01-cloud-basics/README.md)　どこまで自社で管理するか、どんな変更が多いかを整理します。
2. [第2部　負担の見積もり](02-on-premises/README.md)　学習・導入・保守を分け、作業時間と支払額が逆の結論になる理由を追います。
3. [第3部　技術ごとの比較](03-aws/README.md)　計算、保存、認証、AI などに同じ考え方を当てはめます。個別の事例は原則を確かめるための応用です。

**[三案を一表で比較](02-on-premises/04-decision.md)**　·　[Excel 試算表](comparison.xlsx)　·　[設計判断シート](DECISION.md)　·　[比較の応用例](CASES.md)

全5部・28章です。第4〜5部では、選んだ構成をコードで管理する方法を学べます。アカウント作成や実機操作は不要です。

[最初から読む](01-cloud-basics/01-what-is-cloud.md)　·　[用語集](GLOSSARY.md)　·　[教材の要件](REQUIREMENTS.md)

## 目次

### [第1部　同じ機能を実現するための設計原則](01-cloud-basics/README.md)

- [1-1　クラウドを選ぶと、何が変わるのか](01-cloud-basics/01-what-is-cloud.md)
- [1-2　実装の難しさをどこで比べるか](01-cloud-basics/02-request-journey.md)
- [1-3　どこまで任せるか、誰が使うか](01-cloud-basics/03-service-models.md)
- [1-4　料金・障害・情報漏えいに備える](01-cloud-basics/04-operations.md)

### [第2部　学習・導入・保守コストの比較](02-on-premises/README.md)

- [2-1　学習・導入・保守を別々に見積もる](02-on-premises/01-operations.md)
- [2-2　人時・支払額・総費用で結論が変わる理由](02-on-premises/02-costs.md)
- [2-3　障害が起きたときの違いを比べる](02-on-premises/03-recovery.md)
- [2-4　同じ Web アプリを三つの構成で比較する](02-on-premises/04-decision.md)

### [第3部　AWS の機能を自社実装と比較する](03-aws/README.md)

- [3-1　自社設備か AWS か](03-aws/01-regions-and-accounts.md)
- [3-2　権限管理をどこに置くか](03-aws/02-iam.md)
- [3-3　通信経路をどう分けるか](03-aws/03-vpc.md)
- [3-4　仮想マシンと自動増減をどう選ぶか](03-aws/04-compute.md)
- [3-5　共有ディスクか S3 か](03-aws/05-s3.md)
- [3-6　PostgreSQL を自社運用するか RDS に任せるか](03-aws/06-rds.md)
- [3-7　監視を自社構築するか CloudWatch を使うか](03-aws/07-operations.md)
- [3-8　小規模 Web の最初の構成を決める](03-aws/08-web-scale.md)
- [3-9　ローカル LLM か Amazon Bedrock か](03-aws/09-local-llm-bedrock.md)
- [3-10　どの機能を別サービスに切り出すか](03-aws/10-feature-choices.md)
- [3-11　設計レビューで採用案を決める](03-aws/11-design-review.md)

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

## 目的から引く

| 気になること | 読み比べる章 |
|---|---|
| アクセスが集中する時間だけ台数を増やすと、安くなる？ | [費用の試算](02-on-premises/02-costs.md) → [台数の決め方](03-aws/04-compute.md) → [実績の見方](03-aws/07-operations.md) |
| 同時更新で在庫がマイナスになるのをどう防ぐ？ | [共通の実装作業](01-cloud-basics/02-request-journey.md) → [データベースでの同時更新](03-aws/06-rds.md) |
| 非公開の PDF を閲覧権限のある人だけに渡すには？ | [二つの権限判定](03-aws/02-iam.md) → [配布の仕組み](03-aws/05-s3.md) → [保護設定のコード](05-terraform-code/03-guardrails.md) → [取得失敗の調査](05-terraform-code/05-testing.md) |

章ごとの数値は、比較や計算のために条件を置いた例です。現在の料金や実際の性能を保証するものではありません。サービスの仕様や用語の定義は各章末の参考資料から確認できます。
