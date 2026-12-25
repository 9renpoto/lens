# Local earnings brief

Render a short, readable brief from one operator-prepared disclosure record
without starting the Lens application, collection, or PostgreSQL.
See [ADR 0019](../adr/0019-generate-local-earnings-brief-from-cited-facts.md).

## Run

### Facts and local-model hypothesis

Configure an Ollama endpoint and model (such as `gpt-oss:20b`) in your shell:

```sh
LENS_OLLAMA_ENDPOINT=http://127.0.0.1:11434 \
LENS_OLLAMA_MODEL=gpt-oss:20b \
mix lens.earnings.brief test/fixtures/earnings/brief_example.json
```

Optional environment variables:

- `LENS_OLLAMA_THINK`: `true`, `false`, or a model-supported level such as `low`.
- `LENS_OLLAMA_TIMEOUT_MS`: per-request timeout in milliseconds (1–300000).

Code renders `## 開示ファクト` directly from the validated input record. Only the
validated facts and excerpt are sent to the configured local model, which drafts
one job-demand hypothesis (`## 仕事の需要仮説（推測）`), one primary-source
check (`## 一次情報での確認方法`), and an optional concrete next step
(`## 任意の次の一歩`). If model configuration is missing/invalid or inference
fails, the command prints the validated facts section together with a visible
failure notice under `## 仕事の需要仮説（推測）` and exits non-zero.

### Facts only (without a model)

```sh
mix lens.earnings.brief --facts-only test/fixtures/earnings/brief_example.json
```

## Input record contract

Provide one UTF-8 JSON object with exactly six required non-empty string fields:

| Field | Allowed value |
| --- | --- |
| `excerpt` | Verbatim excerpt selected from a retained disclosure |
| `resource` | `people`, `capital`, or `equipment` |
| `activity` | Business activity the resource moves toward or away from |
| `action` | Free-text description of the resource movement |
| `status` | `actual` or `planned` |
| `source_locator` | Human-verifiable citation to the source disclosure |

Keep real disclosure inputs and outputs private and untracked. Repository
fixtures and documentation examples must remain wholly fictional.

## Comparing evidence selection

Before choosing an automatic extraction rule, use this walkthrough to review how
a change in selected evidence alters the cited facts and the resulting brief.
Both candidate records below are prepared fictional comparison examples, not
outputs from an extraction rule.

### Fictional disclosure section

Source locator: `架空精機 2026年3月期 第3四半期 決算短信 p.5「人材投資・開発体制」`

```text
当第3四半期累計期間では、既存生産ラインの保守手順を標準化し、工場全体の稼働率を前年同期比1.4ポイント改善した。
一方、来期に向けた新施策として、検査自動化ソフトウェアの専任エンジニアを新たに15名採用し、開発チームを拡充する計画である。
なお、研究開発費の通期見通しは12億円で変更していない。
```

The first sentence describes a completed maintenance improvement on existing
lines, the second states a **planned** next-year initiative to hire 15
dedicated engineers for inspection-automation software, and the third repeats an
unchanged full-year R&D forecast of 1.2 billion yen.

### Prepared comparison examples

Two ADR 0019 candidate records are prepared from the section above:

- **Comparison example A (grounded)** —
  `test/fixtures/earnings/brief_comparison_grounded.json`: keeps the second
  sentence verbatim and records `status` as `planned` with a future hiring
  `action`.
- **Comparison example B (deliberate selection error: plan treated as
  implemented)** —
  `test/fixtures/earnings/brief_comparison_misread_status.json`: keeps the same
  `excerpt` and `source_locator`, but deliberately misclassifies the plan as
  `status: "actual"` and rewrites `action` in completed past tense.

### 1. Compare cited facts with `--facts-only`

Run both prepared records through the existing command without invoking a model:

```sh
mix lens.earnings.brief --facts-only test/fixtures/earnings/brief_comparison_grounded.json
mix lens.earnings.brief --facts-only test/fixtures/earnings/brief_comparison_misread_status.json
```

Check four fields against the fictional section above:

| Field | What to verify against the section | Comparison example A (grounded) | Comparison example B (deliberate error) |
| --- | --- | --- | --- |
| `excerpt` | Matches the target sentence verbatim without mixing in the maintenance result or the R&D figure | Matches target sentence (`……計画である。`) | Matches target sentence (`……計画である。`) |
| `source_locator` | Points to the same section in the disclosure | `p.5「人材投資・開発体制」` | `p.5「人材投資・開発体制」` |
| `action` | Preserves the stated movement and tense | Future hiring plan (`……拡充する`) | Completed past tense (`……拡充した`) |
| `status` | Distinguishes `planned` from `actual` | `計画 (planned)` | `実施済み (actual)` |

**Discrepancy that changes interpretation:** Even though both records cite the
same verbatim excerpt and locator, example B turns a next-year hiring plan into
an already completed expansion (`actual` + past-tense `action`). Under example
A, a reader expects hiring demand to emerge ahead of next fiscal year and checks
whether new job postings have opened yet. Under example B, a reader can
conclude that the 15-person expansion has already finished, shifting the
expected work timing and pointing the next check toward post-hiring operations
rather than upcoming recruitment.

### 2. Repeat with identical local model settings

Run both prepared records with the exact same Ollama endpoint, model, and
optional thinking level so model settings stay constant across the pair:

```sh
LENS_OLLAMA_ENDPOINT=http://127.0.0.1:11434 \
LENS_OLLAMA_MODEL=gpt-oss:20b \
LENS_OLLAMA_THINK=low \
mix lens.earnings.brief test/fixtures/earnings/brief_comparison_grounded.json

LENS_OLLAMA_ENDPOINT=http://127.0.0.1:11434 \
LENS_OLLAMA_MODEL=gpt-oss:20b \
LENS_OLLAMA_THINK=low \
mix lens.earnings.brief test/fixtures/earnings/brief_comparison_misread_status.json
```

Compare two parts of the output across the pair:

- `## 仕事の需要仮説（推測）`: check whether the proposed work type, demand
  direction, and rationale reflect an upcoming plan (example A) versus an
  already completed expansion (example B), and whether any statement contradicts
  the quoted excerpt.
- `## 一次情報での確認方法`: check whether the next primary-source check asks
  for evidence appropriate to the status (for example, watching official job
  postings for new openings versus verifying an already expanded team).

Keep generated wording out of exact-match assertions. Local model phrasing
varies between runs, so verify `## 開示ファクト` deterministically with
`--facts-only` first and separate input-selection errors from wording variation
when reviewing the generated brief.

<details>
<summary>日本語</summary>

# ローカル決算レポート

Lens アプリ本体・収集・PostgreSQL を起動せずに、担当者が用意した 1 件の開示レコードから
短く読みやすいレポートを表示する。
[ADR 0019](../adr/0019-generate-local-earnings-brief-from-cited-facts.md) を参照する。

## 実行

### 開示ファクトとローカルモデルによる仮説生成

シェルで Ollama の接続先とモデル名（例: `gpt-oss:20b`）を設定して実行する。

```sh
LENS_OLLAMA_ENDPOINT=http://127.0.0.1:11434 \
LENS_OLLAMA_MODEL=gpt-oss:20b \
mix lens.earnings.brief test/fixtures/earnings/brief_example.json
```

任意の環境変数:

- `LENS_OLLAMA_THINK`: `true`・`false`、またはモデルが対応するレベル（例: `low`）。
- `LENS_OLLAMA_TIMEOUT_MS`: 1 リクエストあたりのタイムアウト（ミリ秒、1〜300000）。

`## 開示ファクト` は検証済みの入力レコードからコード側で直接表示する。モデルには
検証済みファクトと抜粋のみを渡し、仕事の需要仮説 1 件（`## 仕事の需要仮説（推測）`）、
一次情報での確認方法 1 件（`## 一次情報での確認方法`）、具体的な接点がある場合の
任意の一歩（`## 任意の次の一歩`）を生成する。モデル設定の不備や推論失敗時は、
検証済みの開示ファクトと失敗理由を並べて表示し、非 0 で終了する。

### ファクトのみ表示（モデルなし）

```sh
mix lens.earnings.brief --facts-only test/fixtures/earnings/brief_example.json
```

## 入力レコードの契約

次の 6 項目をすべて持つ UTF-8 の JSON オブジェクトを 1 件渡す。すべて非空文字列とする。

| 項目 | 許容する値 |
| --- | --- |
| `excerpt` | 保存済み開示から選んだ原文抜粋 |
| `resource` | `people`・`capital`・`equipment` のいずれか |
| `activity` | 資源の投入先または引き揚げ元となる事業活動 |
| `action` | 資源の動きを表す自由記述 |
| `status` | `actual` または `planned` |
| `source_locator` | 一次資料へ辿れる出典箇所 |

実資料の入力と出力は非公開かつ Git 追跡対象外に置く。リポジトリ内の fixture と
ドキュメント例には完全な架空データを使う。

## 根拠選択の比較

自動抽出ルールを選ぶ前に、選んだ根拠の違いが開示ファクトとレポートの解釈をどう変えるかを確認する手順である。
ここで使う 2 件の候補レコードはいずれも比較用に**あらかじめ準備した架空の例**であり、自動抽出ルールの出力ではない。

### 架空の開示セクション

出典箇所: `架空精機 2026年3月期 第3四半期 決算短信 p.5「人材投資・開発体制」`

```text
当第3四半期累計期間では、既存生産ラインの保守手順を標準化し、工場全体の稼働率を前年同期比1.4ポイント改善した。
一方、来期に向けた新施策として、検査自動化ソフトウェアの専任エンジニアを新たに15名採用し、開発チームを拡充する計画である。
なお、研究開発費の通期見通しは12億円で変更していない。
```

1 文目は既存ラインで実施済みの保守標準化、2 文目は来期に向けた検査自動化ソフトウェア専任エンジニア 15 名の採用**計画**、
3 文目は変更のない通期研究開発費見通し（12 億円）を述べている。

### 準備済みの比較用レコード

上のセクションから作成した ADR 0019 形式の候補レコード 2 件を用意している。

- **比較例 A（原文に沿う例）** —
  `test/fixtures/earnings/brief_comparison_grounded.json`: 2 文目をそのまま抜き出し、
  `status` を `planned`、`action` を今後の採用計画として記録している。
- **比較例 B（意図的な選択ミス: 計画を実施済みと誤読）** —
  `test/fixtures/earnings/brief_comparison_misread_status.json`: 同じ `excerpt` と
  `source_locator` を保ちつつ、`status` を誤って `actual` とし、`action` も完了形に書き換えている。

### 1. `--facts-only` で開示ファクトを比較する

モデルを呼ばずに、既存コマンドで両方の準備済みレコードを実行する。

```sh
mix lens.earnings.brief --facts-only test/fixtures/earnings/brief_comparison_grounded.json
mix lens.earnings.brief --facts-only test/fixtures/earnings/brief_comparison_misread_status.json
```

上の架空セクションと照合して、次の 4 項目を確認する。

| 項目 | 原文セクションとの照合点 | 比較例 A（原文に沿う例） | 比較例 B（意図的な選択ミス） |
| --- | --- | --- | --- |
| `excerpt` | 既存ラインの成果や研究開発費を混ぜず、対象文を原文どおり抜粋しているか | 対象文と一致（`……計画である。`） | 対象文と一致（`……計画である。`） |
| `source_locator` | 同じ開示セクションを指しているか | `p.5「人材投資・開発体制」` | `p.5「人材投資・開発体制」` |
| `action` | 記載された動きと時制を保っているか | 今後の採用計画（`……拡充する`） | 完了形に変化（`……拡充した`） |
| `status` | `planned` と `actual` を正しく区別しているか | `計画 (planned)` | `実施済み (actual)` |

**解釈を変える差異:** 同じ原文抜粋と出典を保っていても、比較例 B は来期の採用計画を実施済みの拡充（`actual` と過去形の `action`）に変えている。
比較例 A では採用需要が来期に向けてこれから立ち上がると読めるため、公式採用ページで新規求人が公開されたかを確認する流れになる。
一方、比較例 B では 15 名の拡充がすでに終わったと誤認しやすく、想定する仕事の時期や次に確認すべき一次情報（今後の募集開始か、増員後の運用体制か）の解釈がずれる。

### 2. 同じローカルモデル設定で再実行して比較する

比較の条件を揃えるため、2 件とも同じ Ollama 接続先・モデル名・任意の思考レベルで実行する。

```sh
LENS_OLLAMA_ENDPOINT=http://127.0.0.1:11434 \
LENS_OLLAMA_MODEL=gpt-oss:20b \
LENS_OLLAMA_THINK=low \
mix lens.earnings.brief test/fixtures/earnings/brief_comparison_grounded.json

LENS_OLLAMA_ENDPOINT=http://127.0.0.1:11434 \
LENS_OLLAMA_MODEL=gpt-oss:20b \
LENS_OLLAMA_THINK=low \
mix lens.earnings.brief test/fixtures/earnings/brief_comparison_misread_status.json
```

出力の次の 2 箇所を並べて確認する。

- `## 仕事の需要仮説（推測）`: 提案された仕事・見込み方向・理由が、比較例 A では今後の計画として、比較例 B では実施済みの拡充として扱われているか、また引用した原文と矛盾する記述がないかを確認する。
- `## 一次情報での確認方法`: 次に確認する一次情報が状態に合っているか（今後の新規求人公開の確認か、すでに拡充された体制の確認か）を比較する。

生成文の完全一致はテストや確認条件に含めない。ローカルモデルの言い回しは実行ごとに揺れるため、
まず `--facts-only` で `## 開示ファクト` を決定的に検証し、生成結果を読む際は入力選択の誤りと表現の揺れを区別して確認する。

</details>
