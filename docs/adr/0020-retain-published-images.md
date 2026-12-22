---
status: accepted
---

# Retain published container images

CI publishes release-tagged (`vX.Y.Z`), `latest`, and `sha-...` images to GHCR
and does not delete any published version. Storage and bandwidth for public
GHCR packages are free, and this repository and its package are public, so a
retention limit would only discard release images that operators may need.

Re-evaluate this decision if GitHub announces charges for container storage or
if the package becomes private. Cleanup, if reintroduced, must never delete a
version that carries a release tag.

<details>
<summary>日本語</summary>

# 公開済みコンテナイメージを保持する

CIはリリースタグ（`vX.Y.Z`）・`latest`・`sha-...`のイメージをGHCRへ公開し、公開済みの
バージョンを削除しない。公開GHCRパッケージの保存と帯域は無料であり、このリポジトリと
パッケージは公開されている。保持数の上限は、運用者が必要とし得るリリースイメージを
捨てるだけになる。

GitHubがコンテナ保存の課金を告知した場合、またはパッケージが非公開になった場合は、
この判断を見直す。将来cleanupを再導入する場合も、リリースタグ付きのバージョンを削除しては
ならない。

</details>
