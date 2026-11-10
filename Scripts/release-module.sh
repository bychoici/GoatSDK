#!/usr/bin/env bash
# Export xcframework(s) → pack zip → optional Artifactory upload → refresh SPM Artifacts.
#
# Usage:
#   ./release-module.sh <ModuleKey> <Version> [--upload] [--skip-spm] [--publish-git] [--force-upload] [--force-publish-git]
#
# --publish-git         validate + git commit (+ push). Package git tag only for sdk-ios / GoatSDKCore
#                       unless GOAT_SPM_GIT_TAG is set (plugin releases default: push branch, no tag)
# --force-upload        skip Artifactory duplicate check (default: refuse if artifact URL already returns 200)
# --force-publish-git   overwrite existing local/remote git tag (same version); use only for internal hotfix
#
# ModuleKey: sdk-ios | GoatSDK | GoatBasic | MaxSdkManager | AppsFlyerSdkManager | …
#   (see Scripts/release-manifest.json)
#
# Upload credentials (do NOT commit secrets):
#   export GOAT_UPLOAD_USER=...
#   export GOAT_UPLOAD_PASSWORD=...
#   export GOAT_UPLOAD_REGION=gb   # default gb
#
# Paths:
#   export IOS_GB=$HOME/Desktop/Project/ios_gb
#   export GOAT_LIB=$HOME/Desktop/GOAT_LIB
#   export GOAT_SPM_ROOT=/path/to/spm-git-clone   # optional: git repo root (--publish-git); default is parent of Scripts/
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SPM="${GOAT_SPM_ROOT:-$(cd "$SCRIPT_DIR/.." && pwd)}"
IOS_GB="${IOS_GB:-$HOME/Desktop/Project/ios_gb}"
GOAT_LIB="${GOAT_LIB:-$HOME/Desktop/GOAT_LIB}"
UPLOADER="${GOAT_UPLOAD_BIN:-$GOAT_LIB/sdk_uploader/sdk_uploader}"
MANIFEST="$SCRIPT_DIR/release-manifest.json"
WORKSPACE="$IOS_GB/GoatSpace.xcworkspace"

MODULE_KEY=""
VERSION=""
DO_UPLOAD=0
DO_SPM=1
DO_PUBLISH_GIT=0
FORCE_UPLOAD=0
FORCE_PUBLISH_GIT=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --upload) DO_UPLOAD=1; shift ;;
    --skip-spm) DO_SPM=0; shift ;;
    --publish-git) DO_PUBLISH_GIT=1; shift ;;
    --force-upload) FORCE_UPLOAD=1; shift ;;
    --force-publish-git) FORCE_PUBLISH_GIT=1; DO_PUBLISH_GIT=1; shift ;;
    -h|--help)
      sed -n '2,20p' "$0"
      exit 0
      ;;
    *)
      if [[ -z "$MODULE_KEY" ]]; then MODULE_KEY="$1"; shift
      elif [[ -z "$VERSION" ]]; then VERSION="$1"; shift
      else echo "unknown arg: $1" >&2; exit 1; fi
      ;;
  esac
done

[[ -n "$MODULE_KEY" && -n "$VERSION" ]] || { sed -n '2,8p' "$0" >&2; exit 1; }
[[ -f "$MANIFEST" ]] || { echo "missing $MANIFEST" >&2; exit 1; }
[[ -d "$IOS_GB" ]] || { echo "missing IOS_GB: $IOS_GB" >&2; exit 1; }
if [[ "$DO_PUBLISH_GIT" -eq 1 && "$DO_SPM" -eq 0 ]]; then
  echo "error: --publish-git requires SPM update (do not use --skip-spm)" >&2
  exit 1
fi

resolve_config() {
  python3 - "$MANIFEST" "$MODULE_KEY" <<'PY'
import json, sys
manifest = json.load(open(sys.argv[1]))
key = sys.argv[2]

def merge(entry):
    if "extends" in entry:
        base = merge(dict(manifest[entry["extends"]]))
        base.update({k: v for k, v in entry.items() if k != "extends"})
        if "builds" in entry and "builds" in manifest.get(entry.get("extends"), {}):
            pass  # entry builds replace when explicitly set in child
        return base
    return dict(entry)

if key not in manifest and key != manifest.get(key):
    # allow alias keys only at top level
    pass
if key not in manifest:
    raise SystemExit(f"unknown ModuleKey: {key}")
cfg = merge(manifest[key])
print(json.dumps(cfg))
PY
}

CFG="$(resolve_config)"
ARTIFACT_ID="$(echo "$CFG" | python3 -c "import json,sys; print(json.load(sys.stdin)['artifactId'])")"
LIB_DIR="$(echo "$CFG" | python3 -c "import json,sys; print(json.load(sys.stdin)['libDir'])")"
ZIP_PREFIX="$(echo "$CFG" | python3 -c "import json,sys; print(json.load(sys.stdin)['zipPrefix'])")"
UPLOAD_ZIP="$(echo "$CFG" | python3 -c "import json,sys; print(json.load(sys.stdin)['uploadZip'])")"
SPM_KEY="$(echo "$CFG" | python3 -c "import json,sys; print(json.load(sys.stdin).get('spmVersionKey',''))")"
PRESERVE="$(echo "$CFG" | python3 -c "import json,sys; print(json.load(sys.stdin).get('preserveLibDir', False))")"

GIT_REMOTE="${GOAT_SPM_GIT_REMOTE:-origin}"
PUBLISH_GIT_TAG=0
GIT_TAG=""

if [[ "$DO_PUBLISH_GIT" -eq 1 ]]; then
  if [[ "$SPM_KEY" == "GoatSDKCore" ]]; then
    GIT_TAG="${GOAT_SPM_GIT_TAG:-$VERSION}"
    PUBLISH_GIT_TAG=1
  elif [[ -n "${GOAT_SPM_GIT_TAG:-}" ]]; then
    GIT_TAG="$GOAT_SPM_GIT_TAG"
    PUBLISH_GIT_TAG=1
  else
    echo "==> Plugin release: spm will commit/push branch only (no package tag; partners use packageReleaseTag from sdk-ios)" >&2
  fi
fi

if [[ "$DO_UPLOAD" -eq 1 && "$FORCE_UPLOAD" -eq 0 ]]; then
  echo "==> Checking Artifactory for existing $ARTIFACT_ID $VERSION"
  "$SCRIPT_DIR/check-artifact-version.sh" "$ARTIFACT_ID" "$VERSION"
fi

if [[ "$DO_PUBLISH_GIT" -eq 1 ]]; then
  [[ -d "$SPM/.git" ]] || { echo "error: $SPM is not a git repo" >&2; exit 1; }
  if [[ "$PUBLISH_GIT_TAG" -eq 1 ]]; then
    if [[ "$FORCE_PUBLISH_GIT" -eq 1 ]]; then
      echo "warning: --force-publish-git will move tag '$GIT_TAG' to the new commit (partners may need Reset Package Cache)" >&2
    elif git -C "$SPM" rev-parse "$GIT_TAG" >/dev/null 2>&1; then
      echo "error: spm 本地 git tag '$GIT_TAG' 已存在，禁止 --publish-git（改用新版本号或 --force-publish-git）" >&2
      exit 1
    elif git -C "$SPM" ls-remote --tags "$GIT_REMOTE" "refs/tags/${GIT_TAG}" 2>/dev/null | grep -q .; then
      echo "error: spm 远程 $GIT_REMOTE 已有 tag '$GIT_TAG'，禁止发布（改用新版本号或 --force-publish-git）" >&2
      exit 1
    else
      echo "Git: tag $GIT_TAG 尚未存在于 $GIT_REMOTE"
    fi
  fi
fi

if [[ "$SPM_KEY" == "GoatSDKCore" ]]; then
  DEST="$GOAT_LIB/$LIB_DIR"
else
  PLUGIN_STAGING="${GOAT_PLUGIN_STAGING:-$SPM/.release-staging}"
  DEST="$PLUGIN_STAGING/$LIB_DIR"
fi
mkdir -p "$DEST"

echo "==> Paths"
echo "    IOS_GB=$IOS_GB"
echo "    GOAT_LIB=$GOAT_LIB"
echo "    SPM=$SPM"
echo "    DEST=$DEST"

RESOLVED_IOS_GB="$(cd "$IOS_GB" && pwd)"
RESOLVED_DEST="$(cd "$DEST" && pwd)"
if [[ "$RESOLVED_IOS_GB" == "$RESOLVED_DEST" ]] || [[ "$RESOLVED_DEST" == "$RESOLVED_IOS_GB"/* ]]; then
  echo "error: staging DEST ($RESOLVED_DEST) must not be inside IOS_GB ($RESOLVED_IOS_GB)" >&2
  exit 1
fi
if [[ -n "${GOAT_LIB:-}" ]] && [[ "$(cd "$GOAT_LIB" && pwd)" == "$RESOLVED_IOS_GB" ]]; then
  echo "error: GOAT_LIB must not point at the ios_gb repo (currently $GOAT_LIB)" >&2
  echo "  Use GOAT_LIB=$HOME/Desktop/GOAT_LIB and IOS_GB=$HOME/Desktop/Project/ios_gb" >&2
  exit 1
fi

assert_clean_lib_dir() {
  local d="$1"
  local marker
  for marker in .git Podfile Podfile.lock GoatSpace.xcworkspace Pods; do
    if [[ -e "$d/$marker" ]]; then
      echo "error: $d is not a plugin staging folder (found $marker — ios_gb must not be copied here)" >&2
      echo "  Fix: mv $d ${d}.bak && mkdir -p $d && re-run release-module.sh" >&2
      exit 1
    fi
  done
  if [[ -d "$d/GoatBasic" || -d "$d/GoatSDK" ]]; then
    echo "error: $d contains GoatBasic/GoatSDK source trees — use GOAT_LIB/$LIB_DIR for *.xcframework staging only" >&2
    exit 1
  fi
}
if [[ "$PRESERVE" != "True" && "$SPM_KEY" != "GoatSDKCore" ]]; then
  echo "==> Clearing plugin staging $DEST"
  find "$DEST" -mindepth 1 -maxdepth 1 -exec rm -rf {} +
fi
assert_clean_lib_dir "$DEST"

if [[ "$PRESERVE" != "True" ]]; then
  rm -rf "$DEST/device" "$DEST/simulator"
  find "$DEST" -maxdepth 1 \( -name '*.xcframework' -o -name '*.framework' \) -exec rm -rf {} +
fi

echo "==> Building xcframework(s) for $MODULE_KEY → $DEST"
BUILD_COUNT="$(echo "$CFG" | python3 -c "import json,sys; print(len(json.load(sys.stdin)['builds']))")"
for i in $(seq 0 $((BUILD_COUNT - 1))); do
  read -r SCHEME PROJECT PRODUCT <<EOF
$(echo "$CFG" | python3 -c "import json,sys; b=json.load(sys.stdin)['builds'][$i]; print(b['scheme'], b['project'], b['product'])")
EOF
  "$SCRIPT_DIR/export-xcframework.sh" \
    --workspace "$WORKSPACE" \
    --scheme "$SCHEME" \
    --project "$PROJECT" \
    --product "$PRODUCT" \
    --dest "$DEST"
done

EXTRA_COUNT="$(echo "$CFG" | python3 -c "import json,sys; print(len(json.load(sys.stdin).get('extras', [])))")"
for ((i = 0; i < EXTRA_COUNT; i++)); do
  read -r FROM TO <<EOF
$(echo "$CFG" | python3 -c "import json,sys; e=json.load(sys.stdin).get('extras',[])[$i]; print(e['from'], e['to'])")
EOF
  SRC="$IOS_GB/$FROM"
  [[ -e "$SRC" ]] || { echo "warning: extra missing: $SRC" >&2; continue; }
  rm -rf "$DEST/$TO"
  ditto "$SRC" "$DEST/$TO"
done

if [[ "$DO_UPLOAD" -eq 1 ]]; then
  UPLOAD_EXTRA_COUNT="$(echo "$CFG" | python3 -c "import json,sys; print(len(json.load(sys.stdin).get('uploadExtras', [])))")"
  for ((i = 0; i < UPLOAD_EXTRA_COUNT; i++)); do
    read -r FROM TO <<EOF
$(echo "$CFG" | python3 -c "import json,sys; e=json.load(sys.stdin).get('uploadExtras',[])[$i]; print(e['from'], e['to'])")
EOF
    SRC="$IOS_GB/$FROM"
    [[ -e "$SRC" ]] || {
      echo "error: uploadExtra missing (required for Artifactory zip): $SRC" >&2
      exit 1
    }
    echo "==> Staging for upload zip: $TO"
    rm -rf "$DEST/$TO"
    ditto "$SRC" "$DEST/$TO"
  done
fi

if [[ "$DO_UPLOAD" -eq 1 ]]; then
  echo "==> Packing $GOAT_LIB/$UPLOAD_ZIP"
  STAGE="$(mktemp -d)"
  trap 'rm -rf "$STAGE"' EXIT
  mkdir -p "$STAGE/$ZIP_PREFIX"
  ZIP_INCLUDES=()
  while IFS= read -r line; do
    [[ -n "$line" ]] && ZIP_INCLUDES+=("$line")
  done < <(echo "$CFG" | python3 -c "import json,sys; print('\n'.join(json.load(sys.stdin).get('zipIncludes') or []))")
  if [[ ${#ZIP_INCLUDES[@]} -gt 0 ]]; then
    for name in "${ZIP_INCLUDES[@]}"; do
      [[ -e "$DEST/$name" ]] || {
        echo "error: zipIncludes entry missing under $DEST: $name" >&2
        exit 1
      }
      echo "  zip include: $name"
      ditto "$DEST/$name" "$STAGE/$ZIP_PREFIX/$name"
    done
  else
    ditto "$DEST" "$STAGE/$ZIP_PREFIX"
  fi
  rm -f "$GOAT_LIB/$UPLOAD_ZIP"
  (cd "$STAGE" && zip -r -q "$GOAT_LIB/$UPLOAD_ZIP" "$ZIP_PREFIX" -x "*.DS_Store")
else
  echo "==> Skipping $UPLOAD_ZIP (add --upload to build Artifactory zip; avoids packing a polluted staging dir)"
fi

if [[ "$DO_UPLOAD" -eq 1 ]]; then
  : "${GOAT_UPLOAD_USER:?set GOAT_UPLOAD_USER}"
  : "${GOAT_UPLOAD_PASSWORD:?set GOAT_UPLOAD_PASSWORD}"
  REGION="${GOAT_UPLOAD_REGION:-gb}"
  [[ -x "$UPLOADER" ]] || { echo "missing uploader: $UPLOADER" >&2; exit 1; }
  echo "==> Uploading $ARTIFACT_ID $VERSION"
  (cd "$(dirname "$UPLOADER")" && "./$(basename "$UPLOADER")" \
    "$GOAT_UPLOAD_USER" "$GOAT_UPLOAD_PASSWORD" "$REGION" \
    "$ARTIFACT_ID" "$VERSION" "$GOAT_LIB/$UPLOAD_ZIP")
fi

if [[ "$DO_SPM" -eq 1 && -n "$SPM_KEY" ]]; then
  echo "==> Updating SPM (Versions.json + Artifacts)"
  python3 - "$SPM/Versions.json" "$SPM_KEY" "$VERSION" <<'PY'
import json, sys
path, key, ver = sys.argv[1:4]
data = json.load(open(path))
data.setdefault("modules", {}).setdefault(key, {})["podspecVersion"] = ver
if key == "GoatSDKCore":
    data["packageReleaseTag"] = ver
    data["modules"][key]["artifactoryZip"] = f"sdk-ios-{ver}.zip"
json.dump(data, open(path, "w"), indent=2, ensure_ascii=False)
print(f"Versions.json: {key} -> {ver}")
PY
  GOAT_SPM_PREPARE_SCOPE="${SPM_KEY:-all}" "$SCRIPT_DIR/prepare-artifacts.sh"
fi

if [[ "$DO_SPM" -eq 1 && -n "${SPM_KEY:-}" ]]; then
  if [[ "$DO_PUBLISH_GIT" -eq 1 && -f "$SPM/Package.swift" ]]; then
    (cd "$SPM" && swift package resolve)
  elif [[ "$DO_PUBLISH_GIT" -eq 1 ]]; then
    "$SCRIPT_DIR/validate.sh"
  else
    "$SCRIPT_DIR/validate.sh" 2>/dev/null || echo "(validate: run ./Scripts/validate.sh when network is stable)"
  fi
fi

if [[ "$DO_PUBLISH_GIT" -eq 1 ]]; then
  GIT_BRANCH="${GOAT_SPM_GIT_BRANCH:-}"
  if [[ "$PUBLISH_GIT_TAG" -eq 1 ]]; then
    GIT_MSG="${GOAT_SPM_GIT_MESSAGE:-Release ${SPM_KEY:-$MODULE_KEY} $GIT_TAG}"
  else
    GIT_MSG="${GOAT_SPM_GIT_MESSAGE:-Update ${SPM_KEY:-$MODULE_KEY} module $VERSION (Artifacts)}"
  fi

  if [[ "$PUBLISH_GIT_TAG" -eq 1 && "$FORCE_PUBLISH_GIT" -eq 0 ]] && git -C "$SPM" rev-parse "$GIT_TAG" >/dev/null 2>&1; then
    echo "error: git tag '$GIT_TAG' already exists in spm repo (use a new version or --force-publish-git)" >&2
    exit 1
  fi

  if [[ "$PUBLISH_GIT_TAG" -eq 1 ]]; then
    echo "==> Publishing spm git ($GIT_REMOTE, tag $GIT_TAG)"
  else
    echo "==> Publishing spm git ($GIT_REMOTE, branch only — no tag)"
  fi
  git -C "$SPM" add -A
  if git -C "$SPM" diff --staged --quiet; then
    echo "warning: no staged changes in spm; skipping commit" >&2
  else
    git -C "$SPM" commit -m "$GIT_MSG"
  fi
  if [[ "$PUBLISH_GIT_TAG" -eq 1 ]]; then
    if [[ "$FORCE_PUBLISH_GIT" -eq 1 ]]; then
      git -C "$SPM" tag -f "$GIT_TAG"
    else
      git -C "$SPM" tag "$GIT_TAG"
    fi
  fi

  if [[ -z "$GIT_BRANCH" ]]; then
    GIT_BRANCH="$(git -C "$SPM" rev-parse --abbrev-ref HEAD)"
  fi
  if [[ "$GIT_BRANCH" == "HEAD" ]]; then
    echo "error: detached HEAD; set GOAT_SPM_GIT_BRANCH" >&2
    exit 1
  fi

  git -C "$SPM" push "$GIT_REMOTE" "$GIT_BRANCH"
  if [[ "$PUBLISH_GIT_TAG" -eq 1 ]]; then
    if [[ "$FORCE_PUBLISH_GIT" -eq 1 ]]; then
      git -C "$SPM" push --force "$GIT_REMOTE" "refs/tags/${GIT_TAG}"
    else
      git -C "$SPM" push "$GIT_REMOTE" "refs/tags/${GIT_TAG}"
    fi
    echo "  Git: pushed $GIT_REMOTE/$GIT_BRANCH and tag $GIT_TAG"
  else
    echo "  Git: pushed $GIT_REMOTE/$GIT_BRANCH (no tag)"
  fi
fi

echo "Done: $MODULE_KEY $VERSION"
echo "  Local lib:  $DEST"
if [[ "$DO_UPLOAD" -eq 1 ]]; then
  echo "  Upload zip: $GOAT_LIB/$UPLOAD_ZIP"
else
  echo "  Upload zip: (not built; use --upload)"
fi
echo "  Artifactory path: com/goatgames/sdk/$ARTIFACT_ID/$VERSION/${ARTIFACT_ID}-${VERSION}.zip"
