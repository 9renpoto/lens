# Acquiring earnings material

An `earnings_updates` source automatically acquires identifiable material after
new or changed items are detected (or from the first feed item in feed order
when a newly registered source has `earnings_issuer_id` bound for PDF
publication). Remaining baseline items and unchanged items do not acquire
material. Discovery success and material acquisition success are separate:
`Result.materials` holds successful observations and `Result.material_errors`
holds transient failures. Failures are reported through the
[Sentry interface](ingestion-errors.md), without a database error inbox or replay.
Successfully acquired materials are subsequently extracted and indexed.

## Configure before enabling

Create or edit the source through `/api/sources`. Keep it disabled while reviewing
publisher conditions and configuring `acquisition_metadata`:

```json
{
  "source": {
    "ingestion_mode": "earnings_updates",
    "endpoint_url": "https://feeds.example.test/earnings.xml",
    "enabled": false,
    "poll_interval_seconds": 300,
    "acquisition_metadata": {
      "material_origins": ["https://publisher.example.test", "https://files.example.test"],
      "html_selector": "article.release"
    }
  }
}
```

`material_origins` must contain 1–16 exact HTTP(S) origins, including non-default
ports. Paths other than `/`, queries, fragments and credentials are rejected.
Every material request and redirect uses this policy; RSSHub's origin grants no
permission to fetch publisher material. Missing or invalid policy causes an error
before any material request. Configure RustFS privately for PDFs using the existing
[storage contract](../deployment.md#earnings-pdf-storage). HTML-only acquisition
does not require a storage client.

`html_selector` is optional and must identify only the detected item's body on
that source. Exactly one element must match. It is an operator-defined association
rule, not automatic confirmation of issuer or release identity. A URL fragment
instead selects exactly one matching element ID. Without either, the fallback
requires one `article`, one matching `h1`, and at most one distinct PDF link;
multiple historical PDFs are ambiguous. Ambiguous pages are not retained or
crawled. Explicit feed PDF references can still succeed independently.

To bind a source for PDF publication, set its optional `earnings_issuer_id` to
the ID of a registered company from `/api/targets`. The source's acquired
material records the configured issuer code for use when evaluating publication
eligibility. Use `null` to remove the binding.

Material identity uses the requested URL including query and fragment. Only when
reviewed for that source, `material_identity_ignore_query_params` may list query
parameter names to exclude and `material_identity_ignore_fragment` may be set to
`true`. These options affect identity comparison only, not fetching or provenance.
Changing the policy does not rewrite existing revision relationships or replay
observations. Configure it before enabling the source to avoid splitting history.

After configuration review, enable the source. Changing a policy does not replay
previously failed items. The first successful feed read establishes a baseline
without acquiring existing entries, except that a newly registered PDF
publication source (`earnings_issuer_id` configured) passes the first item in feed
order through the PDF path.

## Retained representation

HTML is parsed without a browser, JavaScript execution or asset requests. Keep
only text derived from the selected body, its SHA-256, acquisition time,
requested/final URLs, source/feed snapshots and provenance. Provenance includes
link URLs, anchor text, fragments, heading context, element-ID anchors with short
quotes, and an `html-text-v1` extractor marker. HTML response bytes, markup,
stylesheets, scripts and rendered-page snapshots are not retained. Links and
anchors may stop resolving after publisher edits; they are navigation references.

PDFs are detected by explicit feed attachments, item links or scoped page links.
Direct PDF responses also work for URLs without a `.pdf` suffix. Store and verify
bytes in RustFS before recording the original and the material observation.
Identical bytes reuse the existing `earnings_originals` reference; observations
retain their independent source/item/HTTP provenance. The subscription observation supplies the acquisition facts without inferring issuer or release identity.

Successful observations are append-only `feed_materials` rows. HTML rows hold
text and no original reference; PDF rows hold an original reference and no byte
copy or extracted text. No source response headers or raw feed HTML are copied
into snapshots. These records support indexing and revision history and do not establish semantic
completeness or backup guarantees.

## Bounds and handoff

Reuse the streaming HTTP transport: HTML is limited to 2 MiB and PDFs to 20 MiB,
with at most three redirects and no HTTP retries. Known HTML response types use
the 2 MiB cap while streaming; unknown types are bounded by 20 MiB, classified,
and rejected if HTML exceeds 2 MiB. Reject unsupported formats. There are at most
8 distinct material requests per item by default (up to 32 HTTP requests with
redirects). Library callers can set `max_materials` from 1 to the hard cap of 16
(up to 64 HTTP requests). A shared 30-second acquisition deadline covers each feed batch. Exhausted bounds
produce errors, not an assertion that remaining material was acquired. Independent
items are processed and failures stay visible; failed material is not queued.

Retain at most 200 outgoing links, 200 element-ID anchors and 100 heading labels
per HTML observation; excessive link/anchor counts fail extraction. Quotes and
link labels are bounded. Navigation links are recorded, not followed recursively;
only PDFs associated with the selected body become additional acquisition requests.

`Result.materials` returns committed observations. The application also publishes
`{:earnings_material_acquired, material}` on `Lens.PubSub` topic
`earnings_materials` after acquisition. Discovery notifications remain separate;
do not install another acquisition consumer for the same discovery signals.
Handoffs remain best-effort with no recovery queue. Recreate disposable databases
when the current schema fingerprint changes, following [setup](../development.md).

<details>
<summary>日本語</summary>

# 決算資料の取得

`earnings_updates`の取得先は、新着・変更検知後（または新規登録時に
`earnings_issuer_id`を紐付けたPDF配信ソースの初回取得でフィード先頭項目がある場合）に
対応を特定できる資料を自動取得する。残りの初回基準項目と変更のない項目は取得しない。
更新検知の成功と資料取得の成功を区別し、
`Result.materials`へ成功した観測、`Result.material_errors`へ一時的な失敗を返す。
失敗は[Sentryインターフェース](ingestion-errors.md)へ報告し、DBのエラー管理一覧や再処理は
導入しない。取得に成功した資料は後続処理で本文を抽出し、検索登録する。

## 有効化前の設定

`/api/sources`から取得先を作成・編集する。公開元条件の確認と`acquisition_metadata`の設定中は
無効に保つ。上記のJSON例を使用でき、`material_origins`には非既定ポートを含む正確な
HTTP(S)のoriginを1〜16件設定する。`/`以外のパス、query、fragment、認証情報は拒否する。
すべての資料要求とリダイレクト先へポリシーを適用し、RSSHubのoriginだけでは公開元資料の
取得を許可しない。設定不足・不正では資料要求前にエラーとする。PDF用のRustFSは既存の
[保存契約](../deployment.md#earnings-pdf-storage)に従って非公開設定する。
HTMLだけの取得には保存クライアントは不要。

任意の`html_selector`は、その取得先の検知項目の本文だけを特定するルールとし、
一致する要素は必ず一つとする。運用者が定義する対応付けであり、発行元・リリース識別の
自動確定ではない。URLにfragmentがあれば対応するIDの要素一つを選択する。どちらもない場合は、
単一の`article`、表題と一致する単一の`h1`、異なるPDFリンクが最大一つという条件を必須とする。
過去分の複数PDFがあれば曖昧とする。曖昧なページは保持・巡回せず、フィードに明示された
PDF参照は独立して取得できる。

PDF 掲載のため取得先を発行体に紐付けるには、任意の `earnings_issuer_id` に
`/api/targets` で登録した会社の ID を設定する。取得資料には掲載判定に使う設定済みの
発行体コードが記録される。紐付けを解除するには `null` を指定する。

資料の識別には取得前URLのクエリーとfragmentを含む全体を使用する。その取得先について確認した
場合に限り、`material_identity_ignore_query_params`で除外するクエリーパラメータ名を指定し、
`material_identity_ignore_fragment`を`true`にできる。これらは識別比較だけに影響し、取得や
出典情報には影響しない。設定の変更は既存の改訂関係を書き換えず、観測も再処理しない。
履歴の分断を避けるため取得先を有効にする前に設定する。

設定確認後に有効化する。ポリシー変更で過去の失敗項目を再処理しない。
最初の正常なフィード取得では基準だけを作り既存項目を取得しないが、新規登録したPDF配信ソース
（`earnings_issuer_id`を設定済み）に限り、フィード順の先頭1項目をPDF処理へ渡す。

## 保持する表現

HTMLはブラウザ・JavaScript実行・付属資源取得なしで解析する。選択した本文からの抽出テキスト、
SHA-256、取得日時、取得前後のURL、取得先・項目のsnapshot、出典情報だけを保持する。
出典にはリンクURL・アンカーテキスト・fragment・見出しの文脈・短い引用を伴う要素IDアンカー・
`html-text-v1`の抽出器識別を含める。HTML応答バイト列・マークアップ・スタイルシート・script・
レンダリング結果は保持しない。リンクとアンカーは移動のための参照であり、公開元編集後に
参照できなくなる場合がある。

PDFはフィードの明示的な添付・項目リンク・選択本文内のリンクから特定する。`.pdf`で終わらない
URLでも、PDF応答を直接取得できる。RustFSへバイト列を保存・検証してから原本と資料観測を記録する。
同じバイト列は既存の`earnings_originals`参照を再利用し、観測ごとに取得先・項目・HTTP来歴を保つ。
購読の資料観測は取得事実を記録し、発行元やリリース識別を推測しない。

成功した観測は追記専用の`feed_materials`行となる。HTML行は本文を保持して原本参照を持たず、
PDF行は原本参照を保持してバイト列のコピーや抽出本文を持たない。応答ヘッダーと生のフィードHTMLは
snapshotへコピーしない。これらは検索登録・改訂管理に使用し、内容の完全性やバックアップを
保証しない。

## 上限と受け渡し

既存のストリーミングHTTPを再利用し、HTMLは2 MiB、PDFは20 MiB、リダイレクトは最大3回、
HTTP再試行なしとする。HTMLと分かる応答形式は転送中に2 MiB上限を適用する。形式不明の応答も
20 MiBで制限し、分類後にHTMLが2 MiBを超えていれば拒否する。未対応形式は拒否する。
1項目の異なる資料要求は既定で最大8件（リダイレクト込みHTTP要求は最大32件）とする。
ライブラリ呼び出しでは`max_materials`を1〜上限16件（HTTP要求は最大64件）に設定できる。
フィードbatch全体の取得は30秒の共通期限とする。上限超過は残りの取得完了ではなくエラーにする。独立した項目の処理を
進め、失敗を可視化し、失敗資料はキューに入れない。

HTML観測ごとにリンク200件・要素IDアンカー200件・見出し100件を上限とし、リンク・アンカーの
超過は抽出失敗にする。引用とリンク文字列も長さを制限する。移動用リンクは記録だけ行って再帰的に
巡回せず、選択本文に対応するPDFだけを追加取得する。

`Result.materials`はコミット済み観測を返す。取得後には`Lens.PubSub`の`earnings_materials`
トピックへ`{:earnings_material_acquired, material}`も配信する。更新検知の通知とは分離し、
同じ検知情報へ別の取得処理を二重接続しない。受け渡しは引き続きbest-effortで復旧キューを持たない。
現行スキーマのfingerprint変更時は[セットアップ](../development.md)に従い破棄可能DBを再作成する。

</details>
