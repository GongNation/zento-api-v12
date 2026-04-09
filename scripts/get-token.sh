#!/usr/bin/env bash
# 获取禅道12旧接口调用所需的 URL、sessionID、token 和用户名。
# 用法：eval "$(bash scripts/get-token.sh)"
# 缓存文件：~/.zentao-v12-session.json

set -euo pipefail

CACHE_FILE="${HOME}/.zentao-v12-session.json"

output_and_exit() {
  local url="$1" session_id="$2" token="$3" account="$4"
  echo "ZENTAO_URL=${url}"
  echo "ZENTAO_SESSION_ID=${session_id}"
  echo "ZENTAO_TOKEN=${token}"
  echo "ZENTAO_ACCOUNT=${account}"
  exit 0
}

md5_hex() {
  local input="$1"
  if command -v md5 >/dev/null 2>&1; then
    printf '%s' "$input" | md5 | awk '{print $NF}'
  else
    printf '%s' "$input" | md5sum | awk '{print $1}'
  fi
}

is_session_valid() {
  local url="$1" session_id="$2"
  local resp
  resp="$(curl -s "${url}/my-project.json?zentaosid=${session_id}" || true)"
  [[ -n "$resp" ]] || return 1
  node -e '
const fs = require("fs");
const raw = fs.readFileSync(0, "utf8");
try {
  const o = JSON.parse(raw);
  if (o.status !== "success") process.exit(1);
  const data = typeof o.data === "string" ? JSON.parse(o.data) : (o.data || {});
  const locate = String((data && data.locate) || "");
  if (locate.includes("user-login") || locate.includes("user-deny")) process.exit(1);
  process.exit(0);
} catch (e) {
  process.exit(1);
}
' <<<"$resp"
}

# 1) 缓存优先
if [[ -f "$CACHE_FILE" ]]; then
  _cache_url='' _cache_session='' _cache_token='' _cache_account=''
  {
    IFS= read -r _cache_url
    IFS= read -r _cache_session
    IFS= read -r _cache_token
    IFS= read -r _cache_account
  } < <(node -e '
try {
  const d = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8"));
  process.stdout.write((d.url || "") + "\n" + (d.sessionID || "") + "\n" + (d.token || "") + "\n" + (d.account || "") + "\n");
} catch (e) {
  process.stdout.write("\n\n\n\n");
}
' "$CACHE_FILE" 2>/dev/null || printf '\n\n\n\n')

  [[ -z "${ZENTAO_URL:-}" && -n "$_cache_url" ]] && ZENTAO_URL="$_cache_url"
  [[ -z "${ZENTAO_ACCOUNT:-}" && -n "$_cache_account" ]] && ZENTAO_ACCOUNT="$_cache_account"

  if [[ -n "$_cache_session" \
     && "${ZENTAO_URL:-}" == "$_cache_url" \
     && ( -z "${ZENTAO_ACCOUNT:-}" || "${ZENTAO_ACCOUNT:-}" == "$_cache_account" ) ]]; then
    if is_session_valid "$_cache_url" "$_cache_session"; then
      output_and_exit "$_cache_url" "$_cache_session" "$_cache_token" "$_cache_account"
    fi
  fi
fi

# 2) 环境变量直接提供会话
if [[ -n "${ZENTAO_SESSION_ID:-}" ]]; then
  if [[ -z "${ZENTAO_URL:-}" ]]; then
    echo "错误：设置了 ZENTAO_SESSION_ID 但缺少 ZENTAO_URL。" >&2
    exit 1
  fi
  if ! is_session_valid "${ZENTAO_URL}" "${ZENTAO_SESSION_ID}"; then
    echo "错误：提供的 ZENTAO_SESSION_ID 已失效或无权限。" >&2
    exit 1
  fi
  node - "$CACHE_FILE" "${ZENTAO_URL}" "${ZENTAO_SESSION_ID}" "${ZENTAO_TOKEN:-}" "${ZENTAO_ACCOUNT:-}" <<'JSEOF'
const [,, cachePath, url, sessionID, token, account] = process.argv;
const fs = require('fs');
fs.writeFileSync(cachePath, JSON.stringify({
  url, sessionID, token, account,
  updatedAt: new Date().toISOString()
}, null, 2));
JSEOF
  output_and_exit "${ZENTAO_URL}" "${ZENTAO_SESSION_ID}" "${ZENTAO_TOKEN:-}" "${ZENTAO_ACCOUNT:-}"
fi

# 3) 账号密码登录
if [[ -z "${ZENTAO_URL:-}" || -z "${ZENTAO_ACCOUNT:-}" || -z "${ZENTAO_PASSWORD:-}" ]]; then
  echo "错误：Session 获取失败。请通过以下任一方式提供鉴权信息：" >&2
  echo "  · 缓存文件 ~/.zentao-v12-session.json（含 url、sessionID、token、account）" >&2
  echo "  · 环境变量 ZENTAO_SESSION_ID + ZENTAO_URL（直接提供会话）" >&2
  echo "  · 环境变量 ZENTAO_URL、ZENTAO_ACCOUNT、ZENTAO_PASSWORD（账号密码登录）" >&2
  exit 1
fi

SESSION_RESP="$(curl -sS "${ZENTAO_URL}/api-getSessionID.json")"
SESSION_DATA="$(printf '%s' "$SESSION_RESP" | node -e '
const fs = require("fs");
const outer = JSON.parse(fs.readFileSync(0, "utf8"));
process.stdout.write(outer.data || "{}");
')"

SESSION_ID="$(printf '%s' "$SESSION_DATA" | node -e '
const fs = require("fs");
const d = JSON.parse(fs.readFileSync(0, "utf8"));
process.stdout.write(String(d.sessionID || ""));
')"
VERIFY_RAND="$(printf '%s' "$SESSION_DATA" | node -e '
const fs = require("fs");
const d = JSON.parse(fs.readFileSync(0, "utf8"));
process.stdout.write(String(d.rand || ""));
')"

if [[ -z "$SESSION_ID" || -z "$VERIFY_RAND" ]]; then
  echo "错误：获取 sessionID/rand 失败，响应：$SESSION_RESP" >&2
  exit 1
fi

HASH1="$(md5_hex "$ZENTAO_PASSWORD")"
HASH2="$(md5_hex "${HASH1}${VERIFY_RAND}")"

LOGIN_RESP="$(curl -sS -X POST "${ZENTAO_URL}/user-login.json?zentaosid=${SESSION_ID}" \
  --data-urlencode "account=${ZENTAO_ACCOUNT}" \
  --data-urlencode "password=${HASH2}")"

LOGIN_STATUS="$(printf '%s' "$LOGIN_RESP" | node -e '
const fs = require("fs");
const o = JSON.parse(fs.readFileSync(0, "utf8"));
process.stdout.write(String(o.status || ""));
')"

if [[ "$LOGIN_STATUS" != "success" ]]; then
  echo "错误：登录失败，服务器响应：$LOGIN_RESP" >&2
  exit 1
fi

LOGIN_ACCOUNT="$(printf '%s' "$LOGIN_RESP" | node -e '
const fs = require("fs");
const o = JSON.parse(fs.readFileSync(0, "utf8"));
const u = o.user || {};
process.stdout.write(String(u.account || ""));
')"
TOKEN="$(printf '%s' "$LOGIN_RESP" | node -e '
const fs = require("fs");
const o = JSON.parse(fs.readFileSync(0, "utf8"));
const u = o.user || {};
process.stdout.write(String(u.token || ""));
')"

if [[ -z "$LOGIN_ACCOUNT" ]]; then
  echo "错误：登录成功但未获取账号信息，响应：$LOGIN_RESP" >&2
  exit 1
fi

node - "$CACHE_FILE" "${ZENTAO_URL}" "${SESSION_ID}" "${TOKEN}" "${LOGIN_ACCOUNT}" <<'JSEOF'
const [,, cachePath, url, sessionID, token, account] = process.argv;
const fs = require('fs');
fs.writeFileSync(cachePath, JSON.stringify({
  url, sessionID, token, account,
  updatedAt: new Date().toISOString()
}, null, 2));
JSEOF

output_and_exit "${ZENTAO_URL}" "${SESSION_ID}" "${TOKEN}" "${LOGIN_ACCOUNT}"
