#!/bin/bash
set -euo pipefail

# KubeBlocks 0.8.2 renders the apecloud-mysql Addon with a fixed chart version
# (deploy/helm/templates/addons/apecloud-mysql-addon.yaml) and installs
# file:///apecloud-mysql-<version>.tgz from the addon charts image. The packaged
# chart must keep that exact version, otherwise the Addon cannot find it.
readonly kubeblocks_addon_version="0.8.0-beta.6"

chart_file="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/Chart.yaml"
chart_version="$(awk '$1 == "version:" { print $2; exit }' "${chart_file}")"

if [[ "${chart_version}" != "${kubeblocks_addon_version}" ]]; then
  printf 'FAIL: apecloud-mysql chart version is <%s>, KubeBlocks 0.8.2 Addon expects <%s>\n' \
    "${chart_version}" "${kubeblocks_addon_version}" >&2
  exit 1
fi
printf 'PASS: apecloud-mysql chart version matches the KubeBlocks 0.8.2 Addon\n'
