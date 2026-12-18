#!/usr/bin/env bash
set -euo pipefail
repo="$1"; tag="$2"
sha=$(git ls-remote "https://github.com/${repo}.git" "refs/tags/${tag}" "refs/tags/${tag}^{}" | tail -n1 | cut -f1)
echo "uses: ${repo}@${sha} # ${tag}"
