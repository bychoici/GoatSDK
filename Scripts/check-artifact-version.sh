#!/usr/bin/env bash
# Return 0 if Artifactory artifact does NOT exist yet (safe to upload).
# Return 1 if artifact already exists.
# Return 2 if HTTP check failed (not 200/404).
set -euo pipefail

ARTIFACT_ID="${1:?artifactId}"
VERSION="${2:?version}"
BASE="${GOAT_ARTIFACTORY_BASE:-https://repo.goatgames.com/artifactory/goatgames/com/goatgames/sdk}"
URL="${BASE}/${ARTIFACT_ID}/${VERSION}/${ARTIFACT_ID}-${VERSION}.zip"

http_code() {
  local url="$1"
  local code
  if [[ -n "${GOAT_UPLOAD_USER:-}" && -n "${GOAT_UPLOAD_PASSWORD:-}" ]]; then
    code="$(curl -sI -u "${GOAT_UPLOAD_USER}:${GOAT_UPLOAD_PASSWORD}" -o /dev/null -w "%{http_code}" "$url" 2>/dev/null)" || true
  else
    code="$(curl -sI -o /dev/null -w "%{http_code}" "$url" 2>/dev/null)" || true
  fi
  [[ -n "$code" ]] && echo "$code" || echo "000"
}

CODE="$(http_code "$URL")"
if [[ "$CODE" == "401" || "$CODE" == "403" ]] && [[ -z "${GOAT_UPLOAD_USER:-}" ]]; then
  echo "error: Artifactory returned HTTP $CODE; set GOAT_UPLOAD_USER/PASSWORD to verify, or use --force-upload" >&2
  exit 2
fi

if [[ "$CODE" == "200" ]]; then
  echo "error: Artifactory 上该版本已存在，禁止重复上传：" >&2
  echo "  artifactId: $ARTIFACT_ID" >&2
  echo "  version:    $VERSION" >&2
  echo "  url:        $URL" >&2
  echo "  请使用新版本号，或去掉 --upload；紧急覆盖需 --force-upload" >&2
  exit 1
fi

if [[ "$CODE" == "404" ]]; then
  echo "Artifactory: version $ARTIFACT_ID/$VERSION 尚未发布，可上传"
  exit 0
fi

echo "error: 无法确认 Artifactory 是否已有该版本 (HTTP $CODE): $URL" >&2
exit 2
