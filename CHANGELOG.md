## v0.5.1 (2026-12-29)
<!-- Release notes generated using configuration in .github/release.yml at 0903266fad63ad6ec99b67c1f30dd3696e33367c -->

## What's Changed
### :memo: Documentation
* docs(earnings): demonstrate how evidence selection changes a cited brief by @9renpoto in https://github.com/9renpoto/lens/pull/343
### Other Changes
* test(ingestion): verify automatic earnings feed ingestion and align guides by @9renpoto in https://github.com/9renpoto/lens/pull/333
* build(deps): bump debian from bookworm-20261123-slim to bookworm-20261218-slim by @dependabot[bot] in https://github.com/9renpoto/lens/pull/344
* build(deps): bump peter-evans/create-pull-request from 8.1.3 to 8.1.4 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/345
* build(deps): bump actions/upload-pages-artifact from 5.0.0 to 5.0.1 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/346
* build(deps): bump reviewdog/action-actionlint from 1.85.1 to 1.85.3 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/347


**Full Changelog**: https://github.com/9renpoto/lens/compare/v0.5.0...v0.5.1
## v0.5.0 (2026-12-22)
<!-- Release notes generated using configuration in .github/release.yml at b4bf42ad70d20498cf8f650a24cd61a8c1a8f1d9 -->

## What's Changed
### :bug: Type: Bug
* fix(ci): retain all published container images by @9renpoto in https://github.com/9renpoto/lens/pull/341
### :rocket: Type: Feature
* feat(earnings): render local earnings brief from one cited disclosure record by @9renpoto in https://github.com/9renpoto/lens/pull/316
* feat(earnings): generate job-demand hypothesis with local Ollama model by @9renpoto in https://github.com/9renpoto/lens/pull/317
### Other Changes
* build(deps): bump debian from bookworm-20261027-slim to bookworm-20261104-slim by @dependabot[bot] in https://github.com/9renpoto/lens/pull/283
* Verify first-poll earnings PDF delivery over RSS by @9renpoto in https://github.com/9renpoto/lens/pull/312
* build(deps): bump docker/login-action from 4.7.0 to 4.8.0 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/285
* build(deps): bump zizmorcore/zizmor-action from 0.8.1 to 0.9.2 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/321
* build(deps): bump phoenix from 1.8.16 to 1.8.17 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/320
* build(deps): bump actions/dependency-review-action from 5.0.0 to 5.0.1 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/319
* build(deps): bump bandit from 1.14.1 to 1.15.0 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/322
* build(deps): bump postgrex from 0.22.4 to 0.23.0 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/323
* build(deps): bump sentry from 14.0.1 to 14.1.0 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/325
* build(deps): bump debian from bookworm-20261104-slim to bookworm-20261123-slim by @dependabot[bot] in https://github.com/9renpoto/lens/pull/324
* build(deps): bump ecto_sql from 3.14.0 to 3.15.0 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/331
* build(deps): bump crate-ci/typos from 1.52.2 to 1.53.0 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/330
* build(deps): bump reviewdog/action-actionlint from 1.84.1 to 1.85.0 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/332
* build(deps): bump sentry from 14.1.0 to 14.2.0 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/338
* build(deps): bump reviewdog/action-actionlint from 1.85.0 to 1.85.1 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/334
* build(deps): bump saxy from 1.7.0 to 1.7.1 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/336
* build(deps): bump phoenix_ecto from 4.7.0 to 4.7.1 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/337


**Full Changelog**: https://github.com/9renpoto/lens/compare/v0.4.0...v0.5.0
## v0.4.0 (2026-11-25)
<!-- Release notes generated using configuration in .github/release.yml at 8977933cfd7f4372538daa081f7782f07c7b9432 -->

## What's Changed
### :boom: Type: Breaking Change
* Publish acquired updates through the service RSS feed by @9renpoto in https://github.com/9renpoto/lens/pull/272
* Remove manual earnings PDF collection by @9renpoto in https://github.com/9renpoto/lens/pull/286
* Retire earnings listing sources and legacy assessments by @9renpoto in https://github.com/9renpoto/lens/pull/287
* Remove historical index membership from target management by @9renpoto in https://github.com/9renpoto/lens/pull/289
### :bug: Type: Bug
* Publish issuer-matched earnings PDFs across document types by @9renpoto in https://github.com/9renpoto/lens/pull/309
### :memo: Documentation
* docs: define feed-driven earnings ingestion by @9renpoto in https://github.com/9renpoto/lens/pull/239
* Define the service-wide RSS publication contract by @9renpoto in https://github.com/9renpoto/lens/pull/271
* Propose Ecto migrations for PostgreSQL upgrades by @9renpoto in https://github.com/9renpoto/lens/pull/291
* Define event-based RSS publication for earnings PDFs by @9renpoto in https://github.com/9renpoto/lens/pull/297
* Accept partial earnings PDFs for downstream classification by @9renpoto in https://github.com/9renpoto/lens/pull/303
* Define first-poll PDF publication by @9renpoto in https://github.com/9renpoto/lens/pull/308
### :rocket: Type: Feature
* feat: compare configurable assessment models through Ollama by @9renpoto in https://github.com/9renpoto/lens/pull/231
* feat: add sanitized Sentry ingestion error reporting by @9renpoto in https://github.com/9renpoto/lens/pull/240
* feat: detect new and changed earnings feed items by @9renpoto in https://github.com/9renpoto/lens/pull/241
* feat: acquire earnings material with source references by @9renpoto in https://github.com/9renpoto/lens/pull/243
* Index acquired earnings feed materials by @9renpoto in https://github.com/9renpoto/lens/pull/248
* Preserve feed material revisions by @9renpoto in https://github.com/9renpoto/lens/pull/249
* Collect one operator-selected earnings PDF for RSS by @9renpoto in https://github.com/9renpoto/lens/pull/266
* Establish the supported PostgreSQL schema as an Ecto migration by @9renpoto in https://github.com/9renpoto/lens/pull/294
* Adopt supported PostgreSQL schemas during release preparation by @9renpoto in https://github.com/9renpoto/lens/pull/295
* Configure issuer binding and PDF publication eligibility by @9renpoto in https://github.com/9renpoto/lens/pull/300
* Publish eligible earnings PDFs with stable update GUIDs by @9renpoto in https://github.com/9renpoto/lens/pull/301
* Publish PDFs from the first earnings feed item on enrollment by @9renpoto in https://github.com/9renpoto/lens/pull/310
### Other Changes
* build(deps): bump zizmorcore/zizmor-action from 0.6.2 to 0.7.1 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/244
* build(deps): bump reviewdog/action-actionlint from 1.80.0 to 1.80.4 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/246
* build(deps): bump debian from bookworm-20261005-slim to bookworm-20261020-slim by @dependabot[bot] in https://github.com/9renpoto/lens/pull/257
* build(deps): bump reviewdog/action-actionlint from 1.80.4 to 1.80.6 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/255
* build(deps): bump docker/login-action from 4.6.0 to 4.7.0 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/256
* build(deps): bump bandit from 1.12.5 to 1.14.0 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/253
* build(deps): bump zizmorcore/zizmor-action from 0.7.1 to 0.8.0 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/251
* build(deps-dev): bump castore from 1.0.21 to 1.0.22 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/252
* build(deps): bump phoenix from 1.8.15 to 1.8.16 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/254
* build(deps): bump zizmorcore/zizmor-action from 0.8.0 to 0.8.1 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/258
* build(deps): bump crate-ci/typos from 1.51.1 to 1.52.0 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/262
* build(deps): bump sentry from 14.0.0 to 14.0.1 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/263
* build(deps): bump debian from bookworm-20261020-slim to bookworm-20261027-slim by @dependabot[bot] in https://github.com/9renpoto/lens/pull/264
* build(deps): bump floki from 0.38.4 to 0.38.5 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/261
* build(deps): bump reviewdog/action-actionlint from 1.80.6 to 1.81.1 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/260
* build(deps): bump saxy from 1.6.1 to 1.7.0 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/259
* Verify scheduled RSS notification delivery by @9renpoto in https://github.com/9renpoto/lens/pull/273
* build(deps): bump reviewdog/action-actionlint from 1.81.1 to 1.83.0 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/282
* build(deps): bump peter-evans/create-pull-request from 8.1.1 to 8.1.2 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/284
* build(deps): bump reviewdog/action-actionlint from 1.83.0 to 1.84.1 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/307
* build(deps-dev): bump dialyxir from 1.4.8 to 1.4.9 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/305
* build(deps): bump crate-ci/typos from 1.52.0 to 1.52.2 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/306
* build(deps): bump peter-evans/create-pull-request from 8.1.2 to 8.1.3 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/304


**Full Changelog**: https://github.com/9renpoto/lens/compare/v0.3.0...v0.4.0
## v0.3.0 (2026-10-25)
<!-- Release notes generated using configuration in .github/release.yml at b784b91fa5e6630aed46f694affb52bcc1d5822b -->

## What's Changed
### :boom: Type: Breaking Change
* refactor(db)!: initialize databases from the current schema by @9renpoto in https://github.com/9renpoto/lens/pull/219
* refactor(storage)!: store RustFS references on originals by @9renpoto in https://github.com/9renpoto/lens/pull/220
* refactor!: remove legacy source types and abandoned paths by @9renpoto in https://github.com/9renpoto/lens/pull/221
### :house: Refactoring
* ci: reduce redundant validation and publication jobs by @9renpoto in https://github.com/9renpoto/lens/pull/202
* ci: decouple workflow lint with native path filters by @9renpoto in https://github.com/9renpoto/lens/pull/208
### :memo: Documentation
* docs: describe current capabilities and RSS publication design by @9renpoto in https://github.com/9renpoto/lens/pull/199
* docs: protect target privacy and revise earnings RSS scope by @9renpoto in https://github.com/9renpoto/lens/pull/211
* docs: define current-only storage and database contracts by @9renpoto in https://github.com/9renpoto/lens/pull/218
* docs: retain current architecture and operating contracts by @9renpoto in https://github.com/9renpoto/lens/pull/222
* docs: validate earnings RSS with a fresh bounded run by @9renpoto in https://github.com/9renpoto/lens/pull/226
### :rocket: Type: Feature
* ci: choose scheduled version increments from release labels by @9renpoto in https://github.com/9renpoto/lens/pull/203
* feat: publish retained earnings releases as RSS by @9renpoto in https://github.com/9renpoto/lens/pull/212


**Full Changelog**: https://github.com/9renpoto/lens/compare/v0.2.0...v0.3.0
## v0.2.0 (2026-10-20)
<!-- Release notes generated using configuration in .github/release.yml at main -->

## What's Changed
### :memo: Documentation
* docs: scope bilingual policy to GitHub and documentation by @9renpoto in https://github.com/9renpoto/lens/pull/102
### Other Changes
* Deploy API docs with GitHub Pages by @9renpoto in https://github.com/9renpoto/lens/pull/77
* docs: define bilingual documentation and review guidance by @9renpoto in https://github.com/9renpoto/lens/pull/78
* Delete labels.yaml by @9renpoto in https://github.com/9renpoto/lens/pull/79
* build(deps): bump zizmorcore/zizmor-action from 0.6.2 to 0.6.4 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/84
* build(deps): bump actions/deploy-pages from 5.0.0 to 5.0.1 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/81
* build(deps): bump phoenix from 1.8.13 to 1.8.14 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/80
* feat: expose paginated document provenance through JSON API by @9renpoto in https://github.com/9renpoto/lens/pull/85
* feat: manage attributed analysis targets and Nikkei 225 membership over time (#43) by @9renpoto in https://github.com/9renpoto/lens/pull/86
* Preserve immutable earnings originals and acquisition history by @9renpoto in https://github.com/9renpoto/lens/pull/87
* Persist earnings extraction attempts and select release text by @9renpoto in https://github.com/9renpoto/lens/pull/88
* Extract retained earnings PDFs with bounded offline reprocessing by @9renpoto in https://github.com/9renpoto/lens/pull/89
* Search selected earnings text and rebuild derived data by @9renpoto in https://github.com/9renpoto/lens/pull/90
* build(deps): bump codecov/codecov-action from 7.0.0 to 7.1.1 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/82
* build(deps): bump crate-ci/typos from 1.50.1 to 1.50.2 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/101
* build(deps): bump reviewdog/action-actionlint from 1.73.4 to 1.76.0 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/99
* build(deps): bump docker/setup-buildx-action from 4.3.0 to 4.4.1 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/98
* build(deps): bump docker/build-push-action from 7.3.0 to 7.4.0 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/97
* build(deps): bump debian from bookworm-20260824-slim to bookworm-20260918-slim by @dependabot[bot] in https://github.com/9renpoto/lens/pull/100
* Decide bounded PDF runner replacement for #92 by @9renpoto in https://github.com/9renpoto/lens/pull/95
* Hand off PDF runner implementation after #92 decision by @9renpoto in https://github.com/9renpoto/lens/pull/96
* Add bounded native PDF runner and Port adapter by @9renpoto in https://github.com/9renpoto/lens/pull/103
* Remove PDF extraction Python dependency after release proof by @9renpoto in https://github.com/9renpoto/lens/pull/104
* Clarify bilingual output for GitHub code reviews by @9renpoto in https://github.com/9renpoto/lens/pull/108
* Publish earnings source catalog and discovery fixtures by @9renpoto in https://github.com/9renpoto/lens/pull/105
* Map pilot PDF identity and select initial regular release by @9renpoto in https://github.com/9renpoto/lens/pull/106
* Discover bounded PDF links from reviewed pilot listings by @9renpoto in https://github.com/9renpoto/lens/pull/107
* Bound earnings HTTP bytes, redirects and total duration by @9renpoto in https://github.com/9renpoto/lens/pull/109
* Persist immutable earnings HTTP check history by @9renpoto in https://github.com/9renpoto/lens/pull/110
* Bound HTTP requests across earnings collection runs by @9renpoto in https://github.com/9renpoto/lens/pull/111
* docs(adr): record earnings preservation decisions by @9renpoto in https://github.com/9renpoto/lens/pull/112
* docs(v0.2): publish earnings pilot planning packet by @9renpoto in https://github.com/9renpoto/lens/pull/113
* ci: limit Elixir PR checks to relevant file changes by @9renpoto in https://github.com/9renpoto/lens/pull/114
* docs: retain earnings PDFs for reprocessing by @9renpoto in https://github.com/9renpoto/lens/pull/115
* docs: choose RustFS and define storage recovery by @9renpoto in https://github.com/9renpoto/lens/pull/116
* docs: register pilot targets and sources through an API by @9renpoto in https://github.com/9renpoto/lens/pull/118
* docs: revise v0.2 tasks around agreed ADRs by @9renpoto in https://github.com/9renpoto/lens/pull/119
* build(deps): bump phoenix from 1.8.14 to 1.8.15 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/121
* build(deps): bump crate-ci/typos from 1.50.2 to 1.50.3 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/122
* build(deps): bump reviewdog/action-actionlint from 1.76.0 to 1.77.0 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/123
* docs: consolidate v0.2 decisions and remove obsolete plans by @9renpoto in https://github.com/9renpoto/lens/pull/120
* docs: define source assessment boundaries and ADR management by @9renpoto in https://github.com/9renpoto/lens/pull/132
* Persist registered earnings sources and preserve HTTP history by @9renpoto in https://github.com/9renpoto/lens/pull/133
* Manage earnings sources through the analysis target API by @9renpoto in https://github.com/9renpoto/lens/pull/134
* Consolidate earnings source contracts in ADR and OpenAPI by @9renpoto in https://github.com/9renpoto/lens/pull/135
* Collect registered earnings candidates independently of assessment by @9renpoto in https://github.com/9renpoto/lens/pull/137
* Move v0.2 task references to authoritative issues by @9renpoto in https://github.com/9renpoto/lens/pull/140
* Remove the relocated temporary v0.2 task summary by @9renpoto in https://github.com/9renpoto/lens/pull/141
* feat(earnings): add immutable RustFS storage client by @9renpoto in https://github.com/9renpoto/lens/pull/148
* feat(earnings): add durable RustFS write recovery by @9renpoto in https://github.com/9renpoto/lens/pull/149
* feat(earnings): track original storage locations by @9renpoto in https://github.com/9renpoto/lens/pull/150
* ci: migrate coverage reporting to Octocov by @9renpoto in https://github.com/9renpoto/lens/pull/153
* refactor(earnings): remove unused storage rollback controls by @9renpoto in https://github.com/9renpoto/lens/pull/154
* ci: fetch full history for Octocov badge push by @9renpoto in https://github.com/9renpoto/lens/pull/155
* ci: publish Octocov coverage badge through GitHub Pages by @9renpoto in https://github.com/9renpoto/lens/pull/156
* Record RustFS integration decisions for #146 by @9renpoto in https://github.com/9renpoto/lens/pull/157
* Verify retained originals before creating extraction attempts by @9renpoto in https://github.com/9renpoto/lens/pull/161
* Connect collection to durable RustFS storage completion by @9renpoto in https://github.com/9renpoto/lens/pull/167
* build(deps): bump crate-ci/typos from 1.50.3 to 1.51.1 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/165
* build(deps): bump debian from bookworm-20260918-slim to bookworm-20261005-slim by @dependabot[bot] in https://github.com/9renpoto/lens/pull/166
* build(deps): bump reviewdog/action-actionlint from 1.77.0 to 1.79.1 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/163
* build(deps): bump req from 0.7.4 to 0.7.5 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/162
* Expose bounded storage-work views and verified original PDFs by @9renpoto in https://github.com/9renpoto/lens/pull/168
* build(deps): bump actions/download-artifact from 7.0.0 to 8.0.1 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/164
* Defer backups while Lens development data remains disposable by @9renpoto in https://github.com/9renpoto/lens/pull/174
* Prioritize value validation before backups by @9renpoto in https://github.com/9renpoto/lens/pull/175
* feat: record earnings assessment outcomes and evidence by @9renpoto in https://github.com/9renpoto/lens/pull/176
* Assess correction PDFs with evidence-backed release relationships by @9renpoto in https://github.com/9renpoto/lens/pull/177
* Assess registered earnings-release PDFs with retained evidence by @9renpoto in https://github.com/9renpoto/lens/pull/178
* docs: define earnings-search value-validation procedure by @9renpoto in https://github.com/9renpoto/lens/pull/179
* docs: clarify rights for collected earnings materials by @9renpoto in https://github.com/9renpoto/lens/pull/180
* docs: define Lens discovery value and product direction by @9renpoto in https://github.com/9renpoto/lens/pull/183
* fix(search): show readable earnings release titles by @9renpoto in https://github.com/9renpoto/lens/pull/182
* Allow bounded collection from long PDF listings by @9renpoto in https://github.com/9renpoto/lens/pull/188
* chore: migrate optional project hooks from lefthook to hk by @9renpoto in https://github.com/9renpoto/lens/pull/191
* Restructure README and refresh release documentation by @9renpoto in https://github.com/9renpoto/lens/pull/192
* docs: retire interrupted storage recovery for bounded validation by @9renpoto in https://github.com/9renpoto/lens/pull/196
* refactor!: retire earnings storage recovery by @9renpoto in https://github.com/9renpoto/lens/pull/197
* build(deps): bump actions/download-artifact from 8.0.1 to 8.0.2 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/189
* build(deps): bump reviewdog/action-actionlint from 1.79.1 to 1.80.0 by @dependabot[bot] in https://github.com/9renpoto/lens/pull/190


**Full Changelog**: https://github.com/9renpoto/lens/compare/v0.1.0...v0.2.0
