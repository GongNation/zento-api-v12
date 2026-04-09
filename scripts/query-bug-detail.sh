#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

BUG_ID=""
FORMAT="json"

usage() {
  cat <<'EOF'
用法:
  bash scripts/query-bug-detail.sh --bug-id <ID> [--format json|markdown]

参数:
  --bug-id, -i    必填，Bug ID
  --format, -f    可选，输出格式：json(默认) 或 markdown
  --help, -h      显示帮助
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --bug-id|-i)
      BUG_ID="${2:-}"
      shift 2
      ;;
    --format|-f)
      FORMAT="${2:-}"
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

if ! [[ "$BUG_ID" =~ ^[0-9]+$ ]]; then
  echo "错误：--bug-id 必须是数字" >&2
  exit 1
fi

if [[ "$FORMAT" != "json" && "$FORMAT" != "markdown" ]]; then
  echo "错误：--format 仅支持 json 或 markdown" >&2
  exit 1
fi

# shellcheck disable=SC1091
eval "$(bash "${SCRIPT_DIR}/get-token.sh")"

DETAIL_URL="${ZENTAO_URL}/bug-view-${BUG_ID}.json?zentaosid=${ZENTAO_SESSION_ID}"
DETAIL_RESP="$(curl -sS "$DETAIL_URL")"

node - "$ZENTAO_URL" "$DETAIL_RESP" "$FORMAT" <<'NODE'
const baseUrl = process.argv[2];
const raw = process.argv[3];
const format = process.argv[4];
const baseNoSlash = String(baseUrl || "").replace(/\/$/, "");
let baseOrigin = "";
try {
  baseOrigin = new URL(baseNoSlash).origin;
} catch (e) {
  baseOrigin = "";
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

function asStr(v, fallback) {
  if (v === undefined || v === null) return fallback || "";
  return String(v);
}

function toAbsUrl(url) {
  const u = asStr(url, "");
  if (!u) return "";
  if (/^https?:\/\//i.test(u)) return u;
  if (u.charAt(0) === "/") {
    if (baseOrigin && /^\/zentao\//i.test(u) && /\/zentao$/i.test(baseNoSlash)) {
      return baseOrigin + u;
    }
    return baseNoSlash + u;
  }
  return baseNoSlash + "/" + u;
}

function decodeEntities(s) {
  return asStr(s, "")
    .replace(/&nbsp;/g, " ")
    .replace(/&amp;/g, "&")
    .replace(/&quot;/g, "\"")
    .replace(/&#39;/g, "'")
    .replace(/&lt;/g, "<")
    .replace(/&gt;/g, ">");
}

function renderRichText(html) {
  let out = asStr(html, "");

  out = out.replace(/<img\b[^>]*>/gi, (tag) => {
    const srcMatch = tag.match(/\bsrc=["'"]([^"'"]+)["'"]/i);
    const altMatch = tag.match(/\balt=["'"]([^"'"]*)["'"]/i);
    const src = srcMatch ? toAbsUrl(srcMatch[1]) : "";
    const alt = decodeEntities(altMatch ? altMatch[1] : "image");
    if (!src) return "";
    // 终端/部分客户端对 Markdown 图片渲染不稳定，统一输出可点击链接。
    return `[查看图片${alt ? `(${alt})` : ""}](${src})`;
  });

  out = out.replace(/<a\b[^>]*href=["'"]([^"'"]+)["'"][^>]*>([\s\S]*?)<\/a>/gi, (_m, href, text) => {
    const link = toAbsUrl(href);
    const label = decodeEntities(asStr(text, "").replace(/<[^>]*>/g, "").trim()) || link;
    return `[${label}](${link})`;
  });

  out = out
    .replace(/<br\s*\/?>/gi, "\n")
    .replace(/<\/p>/gi, "\n")
    .replace(/<\/div>/gi, "\n")
    .replace(/<\/li>/gi, "\n")
    .replace(/<li\b[^>]*>/gi, "- ")
    .replace(/<\/tr>/gi, "\n")
    .replace(/<\/h[1-6]>/gi, "\n")
    .replace(/<[^>]*>/g, "");

  out = decodeEntities(out)
    .replace(/[ \t]+\n/g, "\n")
    .replace(/\n{3,}/g, "\n\n")
    .trim();

  return out;
}

function extractImageUrls(html) {
  const s = asStr(html, "");
  const urls = [];
  const re = /<img\b[^>]*\bsrc=["']([^"'"]+)["'][^>]*>/gi;
  let m;
  while ((m = re.exec(s)) !== null) {
    const u = toAbsUrl(m[1]);
    if (u) urls.push(u);
  }
  return [...new Set(urls)];
}

function hasTextContent(rendered) {
  const clean = asStr(rendered, "")
    .replace(/\[查看图片[^\]]*\]\([^)]+\)/g, "")
    .replace(/\s+/g, "")
    .trim();
  return clean.length > 0;
}

function normalizeActions(actionsField) {
  if (Array.isArray(actionsField)) return actionsField;
  if (actionsField && typeof actionsField === "object") return Object.values(actionsField);
  return [];
}

function normalizeHistory(historyField) {
  return Array.isArray(historyField) ? historyField : [];
}

function extractAssignedTo(actionItem) {
  const history = normalizeHistory(actionItem.history);
  for (let i = history.length - 1; i >= 0; i -= 1) {
    const h = history[i] || {};
    if (asStr(h.field, "") === "assignedTo") {
      return {
        assigned_to: asStr(h.new, ""),
        assigned_from: asStr(h.old, ""),
      };
    }
  }
  const extra = asStr(actionItem.extra, "");
  if (asStr(actionItem.action, "") === "assigned" && extra) {
    return {
      assigned_to: extra,
      assigned_from: "",
    };
  }
  return {
    assigned_to: "",
    assigned_from: "",
  };
}

const outer = parseOuter(raw);
const d = parseDataField(outer.data);
const bug = d.bug || {};
const products = d.products || {};
const actions = normalizeActions(d.actions);

const productId = asStr(bug.product, "");
const projectName = asStr(products[productId], "") || asStr(bug.projectName, "");
const bugId = asStr(bug.id, "");
const stepsHtml = asStr(bug.steps, "");
const replyRecords = actions
  .map((a) => {
    const commentHtml = asStr(a.comment, "").trim();
    const commentRendered = renderRichText(commentHtml);
    const images = extractImageUrls(commentHtml);
    const hasImage = images.length > 0;
    const hasText = hasTextContent(commentRendered);
    const assignedMeta = extractAssignedTo(a);
    return {
      id: asStr(a.id, ""),
      date: asStr(a.date, ""),
      actor: asStr(a.actor, ""),
      action: asStr(a.action, ""),
      assigned_to: assignedMeta.assigned_to,
      assigned_from: assignedMeta.assigned_from,
      comment_html: commentHtml,
      comment_rendered: commentRendered,
      has_text: hasText,
      has_image: hasImage,
      images,
    };
  })
  .filter((x) => x.comment_html && (x.has_text || x.has_image))
  .sort((a, b) => {
    const d1 = a.date;
    const d2 = b.date;
    if (d1 === d2) return Number(a.id || 0) - Number(b.id || 0);
    return d1.localeCompare(d2);
  });

const result = {
  bug_id: bugId,
  title: asStr(bug.title, ""),
  project: projectName,
  assigned_to: asStr(bug.assignedTo, ""),
  assigned_at: asStr(bug.assignedDate, ""),
  status: asStr(bug.status, ""),
  severity: asStr(bug.severity, ""),
  pri: asStr(bug.pri, ""),
  type: asStr(bug.type, ""),
  opened_by: asStr(bug.openedBy, ""),
  opened_at: asStr(bug.openedDate, ""),
  url: `${baseUrl.replace(/\/$/, "")}/bug-view-${bugId}.html`,
  steps_html: stepsHtml,
  steps_rendered: renderRichText(stepsHtml),
  reply_records: replyRecords,
};

if (format === "markdown") {
  const lines = [];
  lines.push(`- Bug：[#${result.bug_id}](${result.url})`);
  lines.push(`- 标题：${result.title}`);
  lines.push(`- 项目：${result.project}`);
  lines.push(`- 指派给：${result.assigned_to}`);
  lines.push(`- 指派时间：${result.assigned_at}`);
  lines.push(`- 状态：${result.status}`);
  lines.push(`- 严重程度/优先级：${result.severity}/${result.pri}`);
  lines.push(`- 类型：${result.type}`);
  lines.push(`- 创建人：${result.opened_by}（${result.opened_at}）`);
  lines.push(`- 步骤原文：${result.steps_html}`);
  lines.push(`- 步骤渲染：${result.steps_rendered || "（无）"}`);
  lines.push(`- 回复记录（含文字/图片）：${result.reply_records.length} 条`);
  if (result.reply_records.length > 0) {
    for (const r of result.reply_records) {
      lines.push(`  - [${r.date}] ${r.actor} / ${r.action}`);
      if (r.assigned_to) {
        if (r.assigned_from) {
          lines.push(`    - 指派：${r.assigned_from} -> ${r.assigned_to}`);
        } else {
          lines.push(`    - 指派给：${r.assigned_to}`);
        }
      }
      lines.push(`    - 内容：${r.comment_rendered || "（无）"}`);
      lines.push(`    - 图片数：${r.images.length}`);
      if (r.images.length > 0) {
        for (const img of r.images) lines.push(`      - ${img}`);
      }
    }
  }
  process.stdout.write(lines.join("\n"));
} else {
  process.stdout.write(JSON.stringify(result, null, 2));
}
NODE
printf '\n'
