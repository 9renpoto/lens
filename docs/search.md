# Search API

The search decisions and reasons are recorded in [ADR 0008](adr/0008-use-postgresql-for-japanese-substring-search.md) and [ADR 0009](adr/0009-preserve-complete-text-when-search-vectors-overflow.md). Use the [earnings-search procedure](reference/earnings-value-validation.md) to compare search results with retained originals. [ADR 0010](adr/0010-defer-backups-for-disposable-development-data.md) defines the disposable-data boundary and when preservation requirements must be revisited; broader verification requires separately scoped work.

Lens keeps canonical Documents in PostgreSQL. Its full-text vector, normalized
search text, and GIN indexes are derived from each Document's title and
plain-text content, so they can be regenerated without fetching any source
again.

## Query documents

`GET /api/search` requires `q`. It accepts optional `limit` (1 to 100, default
20) and `offset` (zero or greater, default 0). Queries use PostgreSQL
`websearch_to_tsquery` with the explicit `simple` configuration and a
PostgreSQL `pg_trgm` substring predicate. Results are ranked with normalized
title matches above body-only matches and use document ID as the stable
tie-breaker.

```sh
curl --get http://127.0.0.1:4000/api/search \
  --data-urlencode 'q=postgresql indexing' \
  --data-urlencode 'limit=20' \
  --data-urlencode 'offset=0'
```

Each result contains the document ID, title, canonical URL, publication time,
a 300-character plain-text excerpt, and a stable `provenance_url` reference
(`/api/documents/:id/provenance`). `GET /api/documents/:id` returns the
canonical document content, source summaries, and `provenance_url`.

## Document observation provenance

`GET /api/documents/:id/provenance` returns the full acquisition history behind a
canonical document with bounded pagination (`limit` 1 to 100, default 20; `offset`
default 0). Observations are ordered deterministically (latest `observed_at`
first).

Each observation includes:
- Observation ID and Source ID
- UTC observation time (`observed_at`) and reported publication time (`reported_published_at`)
- SHA-256 content hash
- Known primary/entry references (`entry_url`, `primary_source_url`)
- Feed format, acquisition kind, and publisher authority classification snapshots
- Acquisition metadata snapshot

Operational source endpoint URLs and credentials are redacted and never returned
in provenance responses. Invalid pagination values return `422`. Missing or malformed
document IDs return `404`.

Empty, one-character, punctuation-only, or over-500-character queries, and
malformed pagination values, return `422`. Queries with no matching indexed
terms return `200` with an empty `results` list. Query text is passed as a
parameter and `%`, `_`, and backslash are treated as literal characters.

Japanese and other CJK text uses normalized substring matching. Lens applies
Unicode NFKC normalization and lowercase mapping to derived search data and
queries, so full-width and half-width Latin letters, spaces, and digits match
each other. This is not Japanese morphological analysis, stemming, translation,
or semantic search.

The current schema includes PostgreSQL's `pg_trgm` extension and the derived
GIN index. Rebuild derived fields without changing canonical Documents.

## Rebuild derived search data

From a development checkout, rebuild in bounded batches:

```sh
mix lens.search.rebuild --batch-size 1000
```

For the container deployment, run the same operation inside the release:

```sh
docker compose exec app /app/bin/lens eval 'Lens.Search.rebuild()'
```

The task only reads canonical PostgreSQL documents and regenerates derived
search data in bounded batches. It does not fetch feeds or change canonical
content.
# Earnings search

Retained earnings PDFs join ordinary search after successful extraction. Each
logical release contributes its newest eligible successful original only; older
successful text stays selected with `stale: true` when a newer original is pending
or failed. Selection precedes matching and global pagination across feed and
earnings results. Search uses the existing CJK normalizer and the rebuild task
also regenerates extraction search fields from plain text without publisher access.
See [earnings extraction](earnings-extraction.md) for commands, deterministic
ordering, result fields and `GET /api/earnings/releases/:id` inspection.

Earnings result titles are generated display labels, not verified publisher
publication titles. They combine the current registered issuer display name
(or security code when no nonblank display name is available), fiscal year-end
year/month, confirmed period and document kind. For example:
`架空株式会社 2027年3月期 第1四半期 決算短信`. Periods `q1`, `q2`, `q3` and
`full_year` display as `第1四半期`, `第2四半期`, `第3四半期` and `通期`.
Kinds `earnings_release` and `correction` display as `決算短信` and `決算短信訂正`;
other category values are retained verbatim rather than guessing a label.
Inactive registered targets still supply their display name. Updating that name
changes the display label without rewriting release identity, acquisition facts
or extracted text. Feed-document titles, search matching/ranking and result
identifiers and provenance links are unchanged.

Successful earnings text is retained in full even when its PostgreSQL full-text
vector exceeds the database size limit. Such text uses complete normalized
literal substring matching and a full-text rank of zero; boolean and phrase
full-text operators are unavailable for that text. Results expose `search_mode`
as `full_text` or `substring`; release attempt details also use `none` for
pending/failed attempts. Search responses include `full_text_complete`, false
when any selected eligible earnings text lacks a vector, even when the page has
no results. Coverage and results are computed in one database snapshot before
matching and pagination. This flag reports vector availability, not semantic
search completeness or Japanese morphological analysis. Feed matching is unchanged.

## Feed material search and revisions

Extracted HTML and PDF text acquired from `earnings_updates` feeds joins
ordinary `GET /api/search` as `resource_type: "feed_material"` without inferring
a confirmed release identity. Ordinary search prefers the latest successfully
indexed revision per material identity; a failed replacement preserves the last
successful revision. Each result's `provenance_url` points to
`GET /api/feed-materials/:id`, which returns the extracted text, navigable
material references, `original_id` when the material is a retained PDF (readable
through `GET /api/earnings/originals/:id`), and `previous_revision_id` for
explicit access to earlier revisions. See
[earnings subscriptions](reference/earnings-subscriptions.md) and
[material acquisition](reference/earnings-materials.md).

<details>
<summary>日本語</summary>

検索方式と理由は[ADR 0008](adr/0008-use-postgresql-for-japanese-substring-search.md)と[ADR 0009](adr/0009-preserve-complete-text-when-search-vectors-overflow.md)に記載する。[決算検索の手順](reference/earnings-value-validation.md)で検索結果と保存原本を照合する。[ADR 0010](adr/0010-defer-backups-for-disposable-development-data.md)が破棄可能なデータと保持の境界、保持要件を再検討する時点を定める。広範な検証は別途範囲を絞った作業として定義する。

## 決算本文の検索

保存した決算PDFは抽出成功後に通常検索へ加わる。論理短信ごとに対象原本の最新成功版1件を使い、
新しい原本が待機・失敗の場合は旧成功本文を `stale: true` で維持する。選択は照合と
フィード・短信全体のページングより先に行う。既存CJK正規化を使い、再構築タスクも発行元通信なしで
抽出本文から検索フィールドを再生成する。コマンド、決定的順序、結果項目、
`GET /api/earnings/releases/:id` による確認は[抽出説明](earnings-extraction.md)を参照。

決算検索の表題は生成した表示ラベルであり、発行元が公表した表題を検証したものではない。
現在の登録済み発行元表示名（空でない表示名がなければ証券コード）、決算期末の年月、
確定した期間・資料種類を組み合わせる。例は `架空株式会社 2027年3月期 第1四半期 決算短信`。
期間 `q1`、`q2`、`q3`、`full_year` は、それぞれ `第1四半期`、`第2四半期`、`第3四半期`、
`通期` と表示する。資料種類 `earnings_release` と `correction` は `決算短信` と
`決算短信訂正` と表示し、ほかの category はラベルを推測せず値をそのまま保持する。
無効な登録対象も表示名の参照に使う。表示名の更新は表示ラベルを変えるが、短信識別・
取得事実・抽出本文は書き換えない。フィード文書の表題、検索の照合・順位、結果の識別子と
出典リンクは変更しない。

PostgreSQLの全文検索ベクトルがDBサイズ制約を超えても、成功した決算本文は全文を保持する。
その本文では全文の正規化済み文字列部分一致を使い、全文順位は0とする。全文検索の論理・句
演算子は利用できない。検索結果の `search_mode` は `full_text` または `substring`。
原本の抽出詳細では待機・失敗に `none` も使う。検索応答の `full_text_complete` は、選択済み
対象本文にベクトルなしがあれば、0件のページでもfalseになる。対象の利用可否と結果は
同じDBスナップショットで、照合・ページング前に計算する。これはベクトル利用可否を示し、
意味検索の完全性や日本語形態素解析を示すものではない。フィードの照合は維持する。

## フィード資料の検索と改訂履歴

`earnings_updates` フィードから取得・抽出したHTML本文とPDF本文は、確定済みリリース識別を
推測することなく `resource_type: "feed_material"` として通常の `GET /api/search` に加わる。
通常検索は資料識別ごとの検索登録に成功した最新の改訂版を優先し、差し替えが失敗した場合は
直前の成功版を保持する。各検索結果の `provenance_url` は `GET /api/feed-materials/:id` を
指し、抽出本文・移動用出典参照・保持PDFの場合は `original_id`（`GET /api/earnings/originals/:id`
で取得可能）・以前の改訂版を明示的に参照するための `previous_revision_id` を返す。
詳細は[決算購読の更新検知](reference/earnings-subscriptions.md)および
[決算資料の取得](reference/earnings-materials.md)を参照する。

</details>
