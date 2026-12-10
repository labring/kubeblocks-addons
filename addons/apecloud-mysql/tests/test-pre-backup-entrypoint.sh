#!/bin/bash
set -euo pipefail

# The ActionSet passes pre-backup.sh to `bash -c`. Make sure the script still
# runs its check in that mode instead of only defining functions.
script="$(cd "$(dirname "${BASH_SOURCE[0]}")/../dataprotection" && pwd)/pre-backup.sh"
work_dir="$(mktemp -d)"
trap 'rm -rf "${work_dir}"' EXIT

cat >"${work_dir}/mysql" <<'STUB'
#!/bin/bash
echo "$*" >>"${MYSQL_STUB_LOG}"
STUB
chmod +x "${work_dir}/mysql"

run_mode() {
  local name="$1"
  shift
  : >"${work_dir}/mysql.log"
  output="$(PATH="${work_dir}:${PATH}" MYSQL_STUB_LOG="${work_dir}/mysql.log" DP_DB_HOST=127.0.0.1 "$@" 2>&1)"
  if ! grep -Fq 'no tables with instant DDL row versions found' <<<"${output}" || [ ! -s "${work_dir}/mysql.log" ]; then
    printf 'FAIL: %s did not run the instant DDL check\n%s\n' "${name}" "${output}" >&2
    exit 1
  fi
  printf 'PASS: %s runs the instant DDL check\n' "${name}"
}

run_mode 'bash -c' bash -c "$(cat "${script}")"
run_mode 'bash FILE' bash "${script}"

if (source "${script}" && declare -F fix_mysql_instant_ddl_tables >/dev/null) | grep -q .; then
  printf 'FAIL: sourcing pre-backup.sh produced output\n' >&2
  exit 1
fi
printf 'PASS: sourcing pre-backup.sh only loads functions\n'
