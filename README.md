# CloudStudy | はじめてのクラウド設計

CloudStudy は、**クラウドの利用経験がない IT エンジニア**のための学習用リポジトリです。今回はクラウド事業者の一例として Amazon Web Services（AWS）を取り上げ、最後にインフラの設定をコードで管理する Terraform を読み解きます。

## 新規開発で、どの処理を社内に置き、どこにクラウドを使うか

**[設計例から読む　同じ社員12人でも、配置の結論が変わる理由](CASES.md)**

まだアプリも専用サーバーもない会社で、初めて研修予約サイトを作ります。まず「予約確定までに必要な処理」を並べます。次に、どの障害中にもその処理を続けたいかを決めます。

| 守りたい条件 | 選ぶ構成 | なぜそうなるか |
|---|---|---|
| 外部回線が切れても事務所で予約を確定 | 社内の共有サーバー | ログインから台帳更新まで社内で完結できる |
| 本社が停電しても出張先から予約。本社以外に自社設備はない | AWS にアプリ・台帳を置き、認証も本社から独立 | 本社の電源や回線を通らずに使える |
| 予約は社内で継続。AI 要約だけ遅れてよい | 予約は社内、送信可能な要約だけ外部サービス | 外部が停止しても予約には影響しない |
| 同じ席を二人に売らない | どちらでも台帳の更新規則を設計 | 設置場所では決まらない問題もある |

[自社の要件で設計する判断シート](DECISION.md)　·　[別の小規模案件も比較する](02-on-premises/04-decision.md)

### 具体的な疑問から探す

- [小規模 Web アプリは何人からクラウドを使うか](03-aws/08-web-scale.md)
- [ローカル LLM と Amazon Bedrock はどちらが扱いやすいか](03-aws/09-local-llm-bedrock.md)
- [ログインや通知など9機能の作り方を比べる](03-aws/10-feature-choices.md)
- [機器を買わずに公開期限を守れるか](01-cloud-basics/01-what-is-cloud.md)
- [3年なら AWS、4年なら自社設備が安くなるのはなぜか](02-on-premises/02-costs.md)
- [社内連携が遅くなるなら、どこを移すべきか](03-aws/03-vpc.md)
- [導入後に効果をどう測るか](03-aws/07-operations.md)

## 月曜の朝9時、最後の一席に二人が申し込んだら？

社員研修の予約サイトを題材に、受付開始時だけ処理能力を増やす方法、二重予約を防ぐ場所、受講者にだけ PDF を届ける方法を考えます。同じサイトを自社の設備で運用する場合とも比べます。

**[第1章から読み始める](01-cloud-basics/01-what-is-cloud.md)**　·　[用語集](GLOSSARY.md)　·　[教材の要件と執筆方針](REQUIREMENTS.md)

全5部・28章です。初めての方は番号順に進み、各章末の「理解度チェック」で答えを考えてから解説を開いてください。AWS アカウントやツールの導入は不要です。今回は資料とコードの読解までを扱い、ハンズオンは含みません。

## 目次

### [第1部　クラウドの基礎知識](01-cloud-basics/README.md)

- [1-1　クラウドとは何か](01-cloud-basics/01-what-is-cloud.md)
- [1-2　予約ボタンを押すとどこで何が起きるか](01-cloud-basics/02-request-journey.md)
- [1-3　どこまで任せるか、誰が使うか](01-cloud-basics/03-service-models.md)
- [1-4　料金・障害・情報漏えいに備える](01-cloud-basics/04-operations.md)

### [第2部　オンプレミスとクラウドの比較](02-on-premises/README.md)

- [2-1　設備と運用の分担を比べる](02-on-premises/01-operations.md)
- [2-2　3年間の総費用を比べる](02-on-premises/02-costs.md)
- [2-3　障害が起きたときの違いを比べる](02-on-premises/03-recovery.md)
- [2-4　新規アプリの要件から配置を決める](02-on-premises/04-decision.md)

### [第3部　AWS のサービスと使い方](03-aws/README.md)

- [3-1　AWS の地図とアカウント](03-aws/01-regions-and-accounts.md)
- [3-2　誰に何を許可するか](03-aws/02-iam.md)
- [3-3　通信の通り道と門番](03-aws/03-vpc.md)
- [3-4　予約を受け付けるサーバーと負荷分散](03-aws/04-compute.md)
- [3-5　研修資料を非公開で保管して届ける](03-aws/05-s3.md)
- [3-6　最後の一席を正しく予約する](03-aws/06-rds.md)
- [3-7　システム全体を監視し、費用を管理する](03-aws/07-operations.md)
- [3-8　小規模 Web アプリは何人からクラウドを使うか](03-aws/08-web-scale.md)
- [3-9　ローカル LLM と Amazon Bedrock を比較する](03-aws/09-local-llm-bedrock.md)
- [3-10　ログイン・保存・検索・通知をどこまで自社で作るか](03-aws/10-feature-choices.md)
- [3-11　開発者2人の設計判断を追う](03-aws/11-design-review.md)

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
| 二人が同時に申し込んだら、最後の一席はどう守る？ | [予約処理の全体像](01-cloud-basics/02-request-journey.md) → [データベースでの同時更新](03-aws/06-rds.md) |
| 非公開の PDF を受講者だけに渡すには？ | [二つの権限判定](03-aws/02-iam.md) → [配布の仕組み](03-aws/05-s3.md) → [保護設定のコード](05-terraform-code/03-guardrails.md) → [取得失敗の調査](05-terraform-code/05-testing.md) |

章ごとの数値は、比較や計算のために条件を置いた例です。現在の料金や実際の性能を保証するものではありません。サービスの仕様や用語の定義は各章末の参考資料から確認できます。
