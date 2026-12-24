# API reference publishing

Lens generates its OpenAPI 3.0.3 document from Phoenix controller operations
and schema modules. The generated document is the single source of truth for
HTTP endpoints, request/response schemas, allowed enum values, defaults, and
field constraints (including `/api/sources`, `/api/targets`, `/api/search`,
`/api/feed-materials/:id`, `/api/earnings/*`, `/api/health`, and `/api/ready`),
and is published as the static API reference at GitHub Pages.

The reference is available at `https://9renpoto.github.io/lens/` after GitHub
Pages is configured to publish through GitHub Actions.

Configure this once in the repository settings: open **Settings → Pages** and
set the source to **GitHub Actions**.

## HTTP API overview

- `/api/targets`: Manage configured analysis targets and registered issuers (listed in `security_code` order; deactivation is non-destructive).
- `/api/sources`: Register and update polled feed sources. See [source operations](operations.md) for operational workflow and the OpenAPI reference for field defaults and `PATCH`/`PUT` behavior.
- `/api/search`, `/api/documents/*`, and `/api/feed-materials/:id`: Query indexed documents, earnings releases, and feed material provenance/revisions. See [search](search.md).
- `/api/earnings/*`: Inspect earnings release extraction status and retrieve verified retained PDF originals. See [earnings extraction](earnings-extraction.md).

## Retained earnings RSS

`GET /feeds/earnings.rss` publishes eligible input updates and confirmed earnings releases through the service feed. See the [RSS reference](reference/earnings-feed.md) for eligibility, GUIDs, links and the read-only consumer check.

## Generate locally

Generate the JSON document without starting the application:

```sh
mix openapi.spec.json --spec LensWeb.ApiSpec --pretty --start-app=false --filename openapi.json
```

Open `docs/api/index.html` beside the generated `openapi.json` to render the
reference. The HTML template uses a versioned ReDoc asset from jsDelivr.

## Publishing

The `Elixir CI` workflow generates the API document and Octocov coverage badge
after tests pass for pull requests and changes merged to `main`. It deploys both
in one GitHub Pages site only after a push to `main`; pull requests build the site
without publishing it. The README badge uses the published `coverage.svg`.

GitHub Pages stores the generated deployment artifact; no `gh-pages` branch is
created or maintained.

## Keeping the contract accurate

Each public controller action has an OpenAPI operation declaration, and
controller tests validate JSON responses against the generated schemas. Add or
update the operation and schema in the same change as every HTTP API change.

<details>
<summary>日本語</summary>

# APIリファレンスの公開

LensはPhoenixコントローラの操作とスキーマモジュールからOpenAPI 3.0.3ドキュメントを生成します。生成されたドキュメントは、HTTPエンドポイント・リクエスト/レスポンスのスキーマ・許容される列挙値・既定値・項目制約（`/api/sources`・`/api/targets`・`/api/search`・`/api/feed-materials/:id`・`/api/earnings/*`・`/api/health`・`/api/ready`）の唯一の信頼できる情報源であり、GitHub Pagesで静的APIリファレンスとして公開されます。

GitHub Actions経由で公開するようGitHub Pagesを設定すると、リファレンスは `https://9renpoto.github.io/lens/` で閲覧可能になります。

リポジトリ設定の **Settings → Pages** でソースを **GitHub Actions** に設定してください。

## HTTP API の概要

- `/api/targets`: 分析対象および登録済み発行体を管理する（`security_code` 順で一覧取得し、無効化は非破壊）。
- `/api/sources`: 巡回対象のフィード取得先を登録・更新する。運用手順は [取得先の操作](operations.md)、項目既定値や `PATCH`/`PUT` の仕様は OpenAPI リファレンスを参照する。
- `/api/search`・`/api/documents/*`・`/api/feed-materials/:id`: 検索登録済み文書・決算リリース・フィード資料の出典や改訂履歴を参照する。[検索](search.md) を参照する。
- `/api/earnings/*`: 決算リリースの抽出状況の確認および検証済み保持PDF原本の取得を行う。[決算抽出](earnings-extraction.md) を参照する。

## 保存済み決算情報のRSS

`GET /feeds/earnings.rss` で、掲載条件を満たした入力更新と確定済み決算リリースをサービス共通フィードから取得できる。掲載条件、GUID、リンク、読み取り専用の購読側検証は [RSS 参照資料](reference/earnings-feed.md) を参照する。

## ローカルでの生成

アプリケーションを起動せずにJSONドキュメントを生成します：

```sh
mix openapi.spec.json --spec LensWeb.ApiSpec --pretty --start-app=false --filename openapi.json
```

生成された `openapi.json` の隣にある `docs/api/index.html` を開いてリファレンスを描画します。HTMLテンプレートはjsDelivrのバージョン指定されたReDocアセットを使用します。

## 公開

`Elixir CI` ワークフローは、プルリクエストおよび `main` へのマージ時にテストが成功した後、APIドキュメントとOctocovカバレッジバッジを生成します。`main` へのプッシュ時のみ両方を1つのGitHub Pagesサイトとして公開します。プルリクエストではサイトを生成し、公開は行いません。READMEのバッジは公開された `coverage.svg` を参照します。

GitHub Pagesは生成されたデプロイ成果物を保持し、`gh-pages` ブランチの作成や維持は行われません。

## 契約の正確性維持

公開コントローラアクションにはそれぞれOpenAPI操作宣言があり、コントローラテストで生成されたスキーマに対するJSON応答の検証を行います。すべてのHTTP API変更において、同一変更内で操作とスキーマを追加・更新してください。

</details>
