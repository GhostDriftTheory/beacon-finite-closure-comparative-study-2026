# Beacon × Finite Closure: Comparative Study 2026

[![Verify](https://github.com/GhostDriftTheory/beacon-finite-closure-comparative-study-2026/actions/workflows/ci.yml/badge.svg)](https://github.com/GhostDriftTheory/beacon-finite-closure-comparative-study-2026/actions/workflows/ci.yml)

**保証を成立させる数学から、何を観測し、何を再検証し、どの責任を引き継ぐべきかまでを導く。**

**2025～2026年の近接研究との比較を通じて、Beacon×有限閉包が提示する数理体系の独自性と、その成立条件を明確にした総合研究。**

株式会社AIアシュアランス / AI Assurance, Inc.

[研究レポート全文](Beacon_Finite_Closure_Mathematical_Framework.md) · [目的起点の統合保証・UK AISI向け比較研究（EN）](PURPOSE_GROUNDED_ASSURANCE_REVIEW.md) · [統合形式証明](ComparativeStudy.lean) · [参照文献一覧](#参照文献) · [再現方法](#再現方法)

## 2026-12-24：Beacon×有限閉包の統合比較とUK AISIへの研究提案

**保証の質は、保証項目の数だけでなく、本来の保証目的に合っているか、必要な証拠がそろえば判断を閉じられるかで決まる。**

AI-GRACE・Proof-Carrying Contracts（PC²）などを強い統合技術として精査し、目的の妥当性から観測の要否・有限閉包・変更後の再評価・独立検証への接続を比較した。調査対象の公開成果では、この全接続の同等な実証を確認できていない。ただし当社公開数理も外部から認定された目的を前提としており、目的認定からの全工程の優位性は今後の比較実証課題である。

UK AISIが2026年12月10日に公表した[技術的ベストプラクティスの討議文書](https://www.aisi.gov.uk/blog/towards-safer-frontier-ai-development-our-first-technical-best-practices)に対応し、既公開の数理・合成実証と第三者評価方法を整理した。未解決の安全上の論点や必要な検査を省略せず、保証の自己目的化と不必要な反復を抑えるための研究提案である。AISIによる承認・安全認証を意味しない。

**[English technical review — comparative findings, published evidence, and a proposed UK AISI-oriented evaluation](PURPOSE_GROUNDED_ASSURANCE_REVIEW.md)**

## 本研究が明らかにしたこと

保証のために、世界のすべてを観測する必要はない。しかし、保証目的に対して何を調べなくてもよいかには、数学的な根拠が必要である。さらに、環境・モデル・規則・担当者が変わった後も、その根拠が有効かどうか、どの責任が残っているかを確かめなければならない。

Beacon×有限閉包は、この問題を一つの数理体系として扱う。**保証目的から必要な観測・証拠・依存関係を導出し、固定した判断原点の下で経験を判断能力へ変え、その意味を変更・圧縮・受領・責任承継の間で保存する。**

```mermaid
flowchart TD
  B[判断原点と保証目的] --> R[認証された影響境界・残余]
  R --> O[必要な観測・識別]
  O --> S[証拠支持の生成]
  S --> D[保証判断と必要な依存範囲]
  E[経験追加・撤回・環境変化] --> S
  D --> U[影響範囲の局所更新]
  U --> P[現在の証明書・受領]
  P --> L[実行・効果の確認と責任承継]
```

図は研究体系の導出関係を示す。各接続の成立条件と、形式化済みの範囲は研究レポートおよび下記の証明対応表に示す。

## 四特性を同じ数理原理で成立させる

本体系の研究貢献は、次の四特性を個別の技術として列挙することではなく、**共通の数理構成によって相互に両立させる具体的な仕組み**にある。

| 四特性 | 何ができるのか | 数理的な根拠 |
|---|---|---|
| **外乱耐性** | 変化の影響を評価し、保証の維持・失効・再成立を判断する | 収縮残余、分離余裕、認証されたモデル差分 |
| **直観親和性** | 保証したい目的から、必要な観測・証拠条件を逆算する | 目的別の識別同値、極小支持、必要依存 |
| **分野横断性** | 物理・AI・サイバーの異なる保証を共通の原理で扱う | 共通プラントからの異種保証と、異なる世界型からの適合証明 |
| **保証独立性** | 共有依存を保ちながら、影響を受ける保証を局所的に更新する | 目的由来の依存、完全な局所ビュー、完全再計算との一致 |

たとえば、同じプラント・同じ認証残余から、物理的安全性、AI介入の影響、サイバー介入の影響という三つの保証を導出できる。サイバー側の特定の証拠が撤回されても、物理・AI側の保証が依存しない範囲ではその保証を維持できる。一方、共有依存が失効した場合は、その影響を必要な保証へ伝播させる。

さらに、健全な経験の追加によって、固定された意味論の下で肯定・否定できる範囲を精密化できる。未確定を自動的に承認することはない。支持を保つ圧縮は、後から証拠が撤回された場合にも保証の意味を保存する。保証が復旧しても、既に発生した義務は正当な終結根拠がなければ消えない。

## 2025～2026年の近接研究との比較で明確になった独自性

契約合成、適応的な安全保証、形式証明に基づくAIの実行制御、保証ケース、証拠来歴などは活発に研究されている。本研究はそれらの成果を尊重し、個別機能の優劣ではなく、**数学的な出発点・導出関係・変更後にも保存する意味**を比較した。

| 中核比較文献 | 研究上の焦点 | Beacon×有限閉包で具体化した接続 |
|---|---|---|
| [Hypercontracts](https://doi.org/10.1007/s10703-025-00473-6)（2025） | 契約の合成、精緻化、不足仕様の導出 | 数値残余から目的別の観測識別を導き、証拠・責任の更新へ接続 |
| [Adaptive Shielding via Parametric Safety Proofs](https://doi.org/10.1145/3720450)（2025） | 経験に応じた安全包絡の更新と保証付き監視 | 経験成長を、撤回可能な支持・現在文脈・起源付き義務の保存へ接続 |
| [ScenicProver](https://arxiv.org/abs/2511.02164)（2025初出、報告書参照版は2026年） | 試験・形式証明・外部仮定の合成と保証の来歴 | 目的別の有限識別、撤回後の判断、既発生義務の承継を同じ構成で追跡 |
| [Proof-Carrying Contracts（PC²）](https://arxiv.org/abs/2610.28484)（2026年10月、プレプリント） | 実行前の証明検査、契約維持、能力合成 | 数値由来の観測条件、目的生成支持、固定原点、保証復旧後にも残る義務の経路 |
| [An assumption-based TMS](https://doi.org/10.1016/0004-3702%2886%2990080-9)（1986） | 仮定集合、代替根拠、極小支持、増分更新 | 二つの排除支持から四値判断・必要依存を生成し、原始数値保証と責任へ接続 |

上記の比較は、それぞれの研究が持つ正当な成果を前提に、本体系が示す導出関係を位置付けるものである。比較の焦点は、各研究が扱う数理構成・成立条件・保存対象である。

**比較を通じて鮮明になったのは、保証目的から生成した情報構成が、観測義務だけでなく、経験の活用、局所更新、異種保証の整合性、責任の連続性を規定するという体系上の貢献である。**

個別の数学的要素が既知であることと、それらの導出関係を具体的な数理体系として提示することは異なる。要求を共有して強化した比較方式A4も、宣言した有限応答仕様を実現した。この再構成可能性は、同じ数理体系が過去に提示されていたことや、独立創出・運用の負担が等しいことを意味しない。歴史的最先行や固有の実費用優位は、本稿の構成上の貢献と区別して評価する。

詳しい比較・証明・成立条件は[レポート第7～9章と付録A](Beacon_Finite_Closure_Mathematical_Framework.md)を参照。

## 四つの基礎定理と今回の形式証明

| 基礎命題 | 研究上の意味 |
|---|---|
| **最小性定理** | 保証目的や将来の応答を正しく区別するため、何を省略できないかを定める |
| **有限保証生成定理** | 認証残余から目的別の有限観測を導き、証拠から保証判断を生成する |
| **保証意味保存定理** | 更新・撤回・圧縮・受領・承継の前後で、宣言した保証の意味を保存する |
| **複雑性吸収定理** | 判断原理を保ちつつ、目的に影響しない履歴・冗長候補・再検証範囲を抑える |

これらは実在する定理群の役割を整理したものであり、定理の本数ではなく、前段の出力が後段の入力となる接続を評価する。

<details>
<summary>証明と実装の対応（定理名・成立範囲）</summary>

| 対象 | 形式化・根拠 | 射程 |
|---|---|---|
| 共通プラントからの三保証 | `CrossAssurance.omission_sound`, `cross_assurance_end_to_end` | 指定行列箱、2座標、2ステップ。同じ証明書から保証と責任へ接続 |
| 目的別の観測条件 | `beacon_cyber_window_exact`, `beacon_cyber_zero_window_exact` | 宣言した単独入力軌道の任意有限時刻 |
| 経験成長と支持付き圧縮 | `envelope_two_sided_growth`, `prune_preserves_bound` | 固定した影響条件、整合する観測、撤回後の意味保存 |
| 圧縮から実受領への接続 | `compressed_packet_equals_full`, `compressed_receipt_equals_full` | 実際の圧縮発行と既存受領の完全一致 |
| 生成依存・現在証明書への接続 | `compiled_dependency_sound`, `refreshDerived_equals_full` | 宣言した有限カタログから十分依存を生成し、再利用と完全発行の両経路を同一化 |
| 固定原点・局所更新・義務履歴 | `same_derived_preparation_preserves_joint_contract`, `preparedDerived_history_preserves_sources` | 同じ現在パケットについて原点・数値・分野の意味・実受領・義務の起源を保存 |
| 目的生成支持からライフサイクルへ | レポート付録の `SupportLifecycleBridge.lean` | 支持生成、局所性、検証済みパケット、固定原点のRun |
| 有限実現 | `finite_realizer_iff` | 将来応答の有限指数と報告の識別条件 |

レポートには、共通プラントの任意有限期間への拡張、最小依存座標、数値再束縛、四特性の合成命題について数学的証明を示している。各主張が既存Lean定理・本文の証明・有限参照検査のどれで裏付けられるかは、第10章の対応表で確認できる。

本リポジトリで追加する `ComparativeStudy.lean` は、有限のSnapshotカタログを入力として、実際の発行器の上下界・reviewを保存する十分な証拠依存を生成する。再利用条件を満たす場合は、旧検証済み数値を現在の完全なViewへ再束縛する。カタログ外・文脈変更・依存不一致・依存生成不成立の場合は、圧縮付き完全発行へ移る。両経路が同じ `issue current` と一致すること、その証明書が既存の `receive` と義務履歴へ接続することを形式化している。

ここでの生成依存の十分性は、指定したカタログに対するものである。全証拠部分集合を許す契約での一意の最小依存座標は、レポート本文の命題3・4が扱う。

</details>

## 再現方法

**必要環境：Python 3.12以上、Git、Lean 4.19.0と同梱のLake。** Pythonは標準ライブラリのみを使う。Leanの版は `lean-toolchain`、依存コミットはLake設定とmanifestに固定する。初回は固定した公開依存の取得にネットワーク接続が必要となる。

リポジトリのルートで実行する。

```bash
python3 verify.py
```

この一つの入口が、次を実行する。

1. 固定した技術入力のハッシュ、付録のmanifest、ソースの整合性を確認する。
2. レポートに埋め込んだ再現ソースを `.verification/` 内へ展開する。
3. ルートの `ComparativeStudy.lean` をビルドし、公理の推移依存を監査する。
4. 依存版の異なる二つの再現プロジェクトを分けてビルドし、形式証明・独立検算・公開Lean関数との照合を実行する。
5. 添付由来の有限参照検査と、依存・更新条件の限定例を実行し、結果を `.verification/results/receipt.json` に記録する。

レポート付録Bのコマンドは、展開後の再現用ディレクトリを対象にする。ここに示すルートの `verify.py` が、抽出から実行までをまとめて行う。

Pythonの有限検査だけを行う場合は、次を使う。この実行はLean検証済みを意味しない。

```bash
python3 verify.py --finite
```

assertを無効にする `python3 -O` や `PYTHONOPTIMIZE` を指定した実行は拒否する。技術入力を編集した場合は、内容に対応する検証と `verify.py` 内の固定ハッシュ更新が必要となる。

GitHub Actionsも同じ完全検証入口を呼び、結果をartifactに保存する。上部バッジはGitHub上の実行状態を示す。レポート内のローカル実行記録と、アップロード後のActions実行は別の記録である。

## 検証結果の読み方

レポートには、次の再現結果と、その検査範囲を収録している。

| 検証 | 収録した結果 |
|---|---|
| 既存の形式証明・検算 | 24工程が終了コード0 |
| 公開Lean関数と独立表 | 105ケース×12フィールド、差分0 |
| 有限参照モデルの数値再束縛 | 70文脈×256旧状態×256新状態＝4,587,520件、全一致 |
| 支持生成 | 3世界・3証拠の全解釈と全目的を照合 |
| 公理監査 | `propext`, `Classical.choice`, `Quot.sound` の範囲内 |

4,587,520件は有限参照タプルの照合であり、任意の実資格・実証拠・受領処理に対する新たな一般証明ではない。一般命題は各証明の量化範囲で評価する。検査件数を学術的価値や保証確率に換算しない。

<details>
<summary>コンパクトな公開構成（10ファイル）</summary>

公開ファイルは**10個（うちGitHub Actions設定1個）**。詳細な再現ソース32ファイルはレポートの折り畳み付録に収録し、検証時に自動展開する。

| ファイル | 役割 |
|---|---|
| `README.md` | 目的、貢献、比較、再現方法 |
| `PURPOSE_GROUNDED_ASSURANCE_REVIEW.md` | 目的起点の統合比較、公開済み数理との対応、UK AISI向け評価提案（英語） |
| `Beacon_Finite_Closure_Mathematical_Framework.md` | 研究レポート全文、証明、固定参照、再現ソース、実行記録 |
| `ComparativeStudy.lean` | 生成依存・固定原点・局所更新・受領・責任保存の統合形式証明 |
| `verify.py` | 完全検証と有限検査の共通入口 |
| `lakefile.toml` | ルートLeanプロジェクトと依存の定義 |
| `lake-manifest.json` | ルート依存コミットの固定 |
| `lean-toolchain` | Lean実行環境の固定 |
| `.github/workflows/ci.yml` | GitHub Actionsでの自動検証 |
| `.gitignore` | ビルド・展開先・実行出力の除外 |

外部依存は固定コミットから取得する。展開されたファイル、`.lake/`、`.verification/` を公開ソースへ追加する必要はない。

</details>

## 固定した基盤との関係

| 固定ソース | 役割 |
|---|---|
| [責任OS `7c3f08d`](https://github.com/GhostDriftTheory/responsibility-os-foundations/tree/7c3f08d5abd07ee00b5f48ae2601386923302387) | 共通プラント、経験成長、圧縮、局所更新、受領と義務履歴 |
| [有限閉包 `53bb250`](https://github.com/GhostDriftTheory/beacon-finite-closure-foundations/tree/53bb250c5906fdca613ffbdbb512673273d299c7) | 目的別有限観測、支持生成、有限実現、固定原点のRun |
| [経済性 `0451ddc`](https://github.com/GhostDriftTheory/beacon-finite-closure-economics/tree/0451ddcdfe8bf546e85adfd5b2c7150aa3a0fb18) | 応答・選択肢・義務・費用の保存条件 |

有限閉包の再現プロジェクトは責任OS `911660d57f20ae9a38605120375b8ca58713a096` を固定している。ルートの責任OS版とは別プロジェクトで検証し、依存を混在させない。

関連する研究：[独立創出の数理的成立条件（Creation Barriers）](https://github.com/GhostDriftTheory/beacon-finite-closure-creation-barriers) · [AIアシュアランスの検証基盤](https://github.com/GhostDriftTheory/verifiable-ai-assurance-core)。これらは本リポジトリの追加ビルド依存ではない。

## 参照文献

### 中核比較の一次資料（5件）

研究レポート第9章・付録Aの主要文献。2026年のプレプリントと査読済み論文を区別する。

1. Inigo Incer, Albert Benveniste, Alberto Sangiovanni-Vincentelli, Sanjit A. Seshia. [Hypercontracts](https://doi.org/10.1007/s10703-025-00473-6). *Formal Methods in System Design* 66, 455–497, 2025.
2. Yao Feng, Jun Zhu, André Platzer, Jonathan Laurent. [Adaptive Shielding via Parametric Safety Proofs](https://doi.org/10.1145/3720450). *Proceedings of the ACM on Programming Languages* 9, OOPSLA1, 2025. [著者稿](https://arxiv.org/abs/2502.18879v1).
3. Eric Vin et al. [ScenicProver: A Framework for Compositional Probabilistic Verification of Learning-Enabled Systems](https://arxiv.org/abs/2511.02164). arXiv:2511.02164, 2025年11月4日初出。研究レポートが参照する改稿は2026年10月30日（プレプリント）。
4. Carlo Ciliberto, Alessandro Rudi, Enrico Tassi. [Proof-Carrying Contracts: Commitments AI Agents Cannot Break](https://arxiv.org/abs/2610.28484). arXiv:2610.28484, 2026年10月20日（プレプリント）。
5. Johan de Kleer. [An assumption-based TMS](https://doi.org/10.1016/0004-3702%2886%2990080-9). *Artificial Intelligence* 28(2), 127–162, 1986. [著者公開本文](https://dekleer.org/Publications/An%20Assumption-Based%20TMS.pdf).

### 2026年までの比較研究過程で参照した関連文献（48項目）

以下は比較研究の文献台帳に記録された関連研究を分野別に収録したものである。中核5件と合わせて53項目（技術ノート・補助書誌を含む。同一論文の別版・関連技術報告は同じ項目にまとめる）。今回の最終レポートで全53項目を直接比較したという意味ではない。本文の一部を確認した資料、概要・書誌までの資料を区別し、全原著の再検証や追試を一律に主張しない。

<details>
<summary>保証・実行時監視・安全工学（5項目）</summary>

- David “davidad” Dalrympleほか. [Towards Guaranteed Safe AI: A Framework for Ensuring Robust and Reliable AI Systems](https://arxiv.org/abs/2405.06624)（2024）
- Alessandro Cimatti, Thomas M. Grosen, Kim G. Larsen, Stefano Tonetta, Martin Zimmermann. [Exploiting Assumptions for Effective Monitoring of Real-Time Properties under Partial Observability](https://doi.org/10.1007/s10270-026-01394-6)（2024–2026）
- Alessandro Cimatti, Chun Tian, Stefano Tonetta. [Assumption-Based Runtime Verification with Partial Observability and Resets](https://doi.org/10.1007/978-3-030-32079-9_10)（2019）
- Alessandro Cimatti, Chun Tian, Stefano Tonetta. [Assumption-based Runtime Verification](https://doi.org/10.1007/s10703-023-00416-z)（2022／2023）
- Ran Weiほか. [ACCESS: Assurance Case Centric Engineering of Safety-critical Systems](https://doi.org/10.1016/j.jss.2024.112034)（2024）

</details>

<details>
<summary>仮定管理・データ来歴・増分計算（4項目）</summary>

- Todd J. Green, Grigoris Karvounarakis, Val Tannen. [Provenance Semirings](https://doi.org/10.1145/1265530.1265535)（2007）
- Yael Amsterdamer, Daniel Deutch, Val Tannen. [Provenance for Aggregate Queries](https://www.cs.tau.ac.il/~danielde/publications/pods2011b.pdf)（2011）
- Themistoklis Palpanas, Richard Sidle, Roberta Cochrane, Hamid Pirahesh. [Incremental Maintenance for Non-Distributive Aggregate Functions](https://doi.org/10.1016/B978-155860869-6/50076-7)（2002）
- Frank McSherry, Derek Murray, Rebecca Isaacs, Michael Isard. [Differential Dataflow](https://www.microsoft.com/en-us/research/publication/differential-dataflow/)（2013）

</details>

<details>
<summary>診断・抽象化・識別・整合性（9項目）</summary>

- Raymond Reiter. [A Theory of Diagnosis from First Principles](https://doi.org/10.1016/0004-3702(87)90062-2)（1987）
- Andrzej Skowron, Cecylia Rauszer. [The Discernibility Matrices and Functions in Information Systems](https://doi.org/10.1007/978-94-015-7975-9_21)（1992）（概要・書誌）
- Roberto Giacobazzi, Francesco Ranzato, Francesca Scozzari. [Making Abstract Interpretations Complete](https://doi.org/10.1145/333979.333989)（2000）
- Edmund Clarke, Orna Grumberg, Somesh Jha, Yuan Lu, Helmut Veith. [Counterexample-Guided Abstraction Refinement for Symbolic Model Checking](https://www.cs.cmu.edu/~emc/papers/Papers%20In%20Refereed%20Journals/Counterexample-guided%20abstraction%20refinement.pdf)（2003）
- Francesco Ranzato, Francesco Tapparo. [Generalized Strong Preservation by Abstract Interpretation](https://doi.org/10.1093/logcom/exl035)（2007）
- Catriel Beeri, Ronald Fagin, David Maier, Mihalis Yannakakis. [On the Desirability of Acyclic Database Schemes](https://research.ibm.com/publications/on-the-desirability-of-acyclic-database-schemes)（1983）
- Albert Atserias, Phokion G. Kolaitis. [Consistency, Acyclicity, and Positive Semirings](https://arxiv.org/abs/2009.09488v1)（2020）
- Albert Atserias, Phokion G. Kolaitis. [Gamma Acyclicity, Annotated Relations, and Consistency Witness Functions](https://doi.org/10.4230/LIPIcs.ICDT.2026.16)（2026）
- David I. Spivak. [Functorial Data Migration](https://doi.org/10.1016/j.ic.2012.05.001)（2012）（概要・書誌）

</details>

<details>
<summary>RISU Instituteの技術ノート（2026年）（3項目）</summary>

- Moon Lee. [Reliance Before Closure: Evidence-Qualified Stability for Machine Decisions Under Unresolved Effects](https://risuinstitute.org/research/technical-notes/2026-02/)（2026、技術ノート）
- Moon Lee. [Consequence Closure: Semantic Assurance at the Machine Action Boundary](https://risuinstitute.org/research/technical-notes/2026-03/)（2026、技術ノート）
- Moon Lee. [Projection Assurance: Consequence-Relevant Semantics Across Agent-Facing Interfaces](https://risuinstitute.org/research/technical-notes/2026-04/)（2026、技術ノート）

</details>

<details>
<summary>数値解析・観測・安定性（8項目）</summary>

- J. M. Varah. [A Lower Bound for the Smallest Singular Value of a Matrix](https://doi.org/10.1016/0024-3795(75)90112-3)（1975）
- Stephen Demko, William F. Moss, Philip W. Smith. [Decay Rates for Inverses of Band Matrices](https://doi.org/10.1090/S0025-5718-1984-0758197-9)（1984）（概要・書誌）
- Stéphane Jaffard. [Propriétés des matrices « bien localisées » près de leur diagonale et quelques applications](https://doi.org/10.1016/S0294-1449(16)30287-6)（1990）（概要・書誌）
- Eduardo D. Sontag, Yuan Wang. [On Characterizations of Input-to-State Stability with Respect to Compact Sets](https://doi.org/10.1016/B978-0-08-042371-5.50039-3)（1995）
- Sanjay P. Bhat, Dennis S. Bernstein. [Finite-Time Stability of Continuous Autonomous Systems](https://doi.org/10.1137/S0363012997321358)（2000）
- Arthur N. Montanari, Chao Duan, Luis A. Aguirre, Adilson E. Motter. [Functional Observability and Target State Estimation in Large-Scale Networks](https://doi.org/10.1073/pnas.2113750119)（2022）
- Julian D. Schiller, Simon Muntwiler, Johannes Köhler, Melanie N. Zeilinger, Matthias A. Müller. [A Lyapunov Function for Robust Stability of Moving Horizon Estimation](https://doi.org/10.1109/TAC.2023.3280344)（2023）（概要・書誌）
- Sarah Day, Jean-Philippe Lessard, Konstantin Mischaikow. [Validated Continuation for Equilibria of PDEs](https://doi.org/10.1137/050645968)（2007）（概要・書誌）

</details>

<details>
<summary>知覚契約・モデル適合（2項目）</summary>

- Angello Astorga, Chiao Hsieh, P. Madhusudan, Sayan Mitra. [Perception Contracts for Safety of ML-Enabled Systems](https://doi.org/10.1145/3622875)（2023）
- Stefan Mitsch, André Platzer. [ModelPlex: Verified Runtime Validation of Verified Cyber-Physical System Models](https://doi.org/10.1007/s10703-016-0241-z)（2016）

</details>

<details>
<summary>責任・監査・実効果（4項目）</summary>

- J. G. Cederquist, R. Corin, M. A. C. Dekker, S. Etalle, J. I. den Hartog. [An Audit Logic for Accountability](https://doi.org/10.1109/POLICY.2005.5)（2005）（概要・書誌）
- Deepak Garg, Limin Jia, Anupam Datta. [Policy Auditing over Incomplete Logs: Theory, Implementation and Applications](https://doi.org/10.1145/2046707.2046726)（2011）。関連技術報告：[A Logical Method for Policy Enforcement over Evolving Audit Logs](https://arxiv.org/abs/1102.2521)（2011）
- Vladimir Stantchev. [Computational Jurisprudence: Verifiable Law for Machine Societies](https://doi.org/10.3390/fi18080437)（2026）
- Zhongjie Wang, Mingyi Liu, Xiang He, Xiao Wang, Shuang Yu, Kai Wang. [Trustworthy Execution of Industrial Agents](https://arxiv.org/abs/2611.02300)（2026、プレプリント）（概要・書誌）

</details>

<details>
<summary>問い合わせの完全性・分散状態（2項目）</summary>

- Wenfei Fan, Floris Geerts. [Relative Information Completeness](https://doi.org/10.1145/1559795.1559811)（2009）（概要・書誌）
- Peter Bailis, Alan Fekete, Michael J. Franklin, Ali Ghodsi, Joseph M. Hellerstein, Ion Stoica. [Coordination Avoidance in Database Systems](https://www.vldb.org/pvldb/vol8/p185-bailis.pdf)（2014）

</details>

<details>
<summary>研究系譜の補助書誌（2項目）</summary>

- Patrick Cousot, Radhia Cousot. [Abstract Interpretation: A Unified Lattice Model for Static Analysis of Programs by Construction or Approximation of Fixpoints](https://www.di.ens.fr/~cousot/COUSOTpapers/POPL77.shtml)（1977）（概要・書誌）
- Alan Nash, Luc Segoufin, Victor Vianu. [Views and Queries: Determinacy and Rewriting](https://doi.org/10.1145/1806907.1806913)（2010）（概要・書誌）

</details>

<details>
<summary>超性質・制御・最適化・目的指向の要求導出（9項目）</summary>

- Mahathi Anand, Vishnu Murali, Ashutosh Trivedi, Majid Zamani. [Verification of Hyperproperties for Dynamical Systems via Barrier Certificates](https://doi.org/10.1109/TAC.2024.3384448)（2024）
- Jian Xiang, Ruggero Lanotte, Simone Tini, Stephen Chong, Massimo Merro. [Measuring Robustness in Cyber-Physical Systems under Sensor Attacks](https://doi.org/10.1016/j.nahs.2024.101559)（2025）
- Anitha Murugesan et al. [Automating Semantic Analysis of System Assurance Cases Using Goal-Directed ASP](https://doi.org/10.1017/S1471068424000425)（2024／2025）
- Givan, Dean, Greig. [Equivalence Notions and Model Minimization in Markov Decision Processes](https://doi.org/10.1016/S0004-3702(02)00376-4)（2003）
- Peter J. Ramadge, W. Murray Wonham. [Supervisory Control of a Class of Discrete Event Processes](https://doi.org/10.1137/0325013)（1987）（概要・書誌）
- Dardenne, van Lamsweerde, Fickas. [Goal-directed requirements acquisition](https://doi.org/10.1016/0167-6423(93)90021-G)（1993）（概要・書誌）
- Beckett et al. [Don't Mind the Gap: Bridging Network-wide Objectives and Device-level Configurations](https://doi.org/10.1145/2934872.2934909)（2016）（概要・書誌）
- Daniel Golovin, Andreas Krause, Debajyoti Ray. [Near-Optimal Bayesian Active Learning with Noisy Observations](https://papers.nips.cc/paper_files/paper/2010/file/1e6e0a04d20f50967c64dac2d639a577-Paper.pdf)（2010）
- Falciani, Sánchez-Pérez. [Semi-Lipschitz functions and machine learning for discrete dynamical systems on graphs](https://doi.org/10.1007/s10994-022-06130-x)（2022）

</details>

## 成立範囲

数学的な直観親和性は、目的から条件へ逆算できる性質である。利用者の理解時間・誤設定率や実費用は、同等の保証・完遂率の下で測定する別の対象となる。歴史的な最先行性は、同じ問題設定・仮定・導出・保存対象を持つ先行資料との比較によって評価する。

有限閉包は宣言した目的・変更・照会契約に相対的である。全履歴の任意照会や独立した支持の増加を許す場合、保存する情報も増え得る。現在の判断依存、数値結果の依存、将来応答、更新状態の遷移閉性を区別している。

現実の計測、校正、証拠の真正性、権限、実行結果、旧義務台帳の完全性とモデルの対応は、適用時の前提として扱う。構成の数学的成立と、こうした現実適合の確認を対応付けることが、本研究の適用方法である。

---

© 2026 AI Assurance, Inc.（株式会社AIアシュアランス）

引用文献および外部依存の権利・ライセンスは、それぞれの配布元に従う。
