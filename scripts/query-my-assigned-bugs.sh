#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

PROJECT_NAME=""
LIMIT=20
PAGE_SIZE=100

usage() {
  cat <<'EOF'
用法:
  bash scripts/query-my-assigned-bugs.sh [--project-name <项目名>] [--limit <数量>] [--page-size <列表页大小>]

参数:
  --project-name, -p   可选，按项目名精确过滤（例如：冠盛项目）
  --limit, -n          可选，返回条数，默认 20
  --page-size          可选，接口查询数量，默认 100
  --help, -h           显示帮助
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --project-name|-p)
      PROJECT_NAME="${2:-}"
      shift 2
      ;;
    --limit|-n)
      LIMIT="${2:-}"
      shift 2
      ;;
    --page-size)
      PAGE_SIZE="${2:-}"
      shift 2
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    *)
      echo "错误：未知参数 $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if ! [[ "$LIMIT" =~ ^[0-9]+$ ]] || [[ "$LIMIT" -le 0 ]]; then
  echo "错误：--limit 必须是正整数" >&2
  exit 1
fi

if ! [[ "$PAGE_SIZE" =~ ^[0-9]+$ ]] || [[ "$PAGE_SIZE" -le 0 ]]; then
  echo "错误：--page-size 必须是正整数" >&2
  exit 1
fi

# shellcheck disable=SC1091
eval "$(bash "${SCRIPT_DIR}/get-token.sh")"

LIST_URL="${ZENTAO_URL}/my-bug-assignedTo-id_desc-0-${PAGE_SIZE}-1.json?zentaosid=${ZENTAO_SESSION_ID}"
LIST_RESP="$(curl -sS "$LIST_URL")"
PRODUCT_RESP="$(curl -sS "${ZENTAO_URL}/product.json?zentaosid=${ZENTAO_SESSION_ID}")"

node -e '
const url = process.argv[1];
const account = process.argv[2];
const projectName = process.argv[3];
const limit = Number(process.argv[4]);
const raw = process.argv[5];
const productRaw = process.argv[6];

function asStr(v, fallback) {
  if (v === undefined || v === null) return fallback || "";
  return String(v);
}

function parseOuter(s) {
  const o = JSON.parse(s);
  if (o.status && o.status !== "success") {
    throw new Error(`接口返回失败: ${JSON.stringify(o)}`);
  }
  return o;
}

function parseDataField(dataField) {
  if (typeof dataField === "string") return JSON.parse(dataField);
  if (dataField && typeof dataField === "object") return dataField;
  return {};
}

const outer = parseOuter(raw);
const payload = parseDataField(outer.data);
const productOuter = parseOuter(productRaw);
const productPayload = parseDataField(productOuter.data);
const products = productPayload.products || {};
const bugs = Array.isArray(payload.bugs) ? payload.bugs : [];

let list = bugs.map((b) => {
  const productId = asStr(b.product, "");
  const project = asStr(products[productId], "");
  const bugId = asStr(b.id, "");
  return {
    bug_id: bugId,
    title: asStr(b.title, ""),
    project,
    assigned_to: asStr(b.assignedTo, account),
    assigned_at: asStr(b.assignedDate, ""),
    status: asStr(b.status, ""),
    url: `${url.replace(/\/$/, "")}/bug-view-${bugId}.html`,
  };
});

if (projectName) {
  list = list.filter((x) => x.project === projectName);
}

list = list.slice(0, limit);
process.stdout.write(JSON.stringify(list, null, 2));
' "$ZENTAO_URL" "$ZENTAO_ACCOUNT" "$PROJECT_NAME" "$LIMIT" "$LIST_RESP" "$PRODUCT_RESP"
printf '\n'
