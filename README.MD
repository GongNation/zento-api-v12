# 禅道 Skills v12

基于禅道（ZenTao）12.x 二次开发 `*.json` 类型接口的技能实现。

用于在不依赖 `api.php/v2` 的情况下，完成 Bug/任务/需求/项目等常见查询与状态流转。

## 目录结构

- `SKILL.md`：技能说明与意图识别规则
- `api-reference.md`：接口总览（按模块映射）
- `zentao-openapi.json`：接口 OpenAPI 描述
- `scripts/get-token.sh`：统一鉴权入口（推荐）
- `scripts/query-my-assigned-bugs.sh`：查询我被指派的 Bug
- `scripts/query-bug-detail.sh`：查询单个 Bug（含步骤富文本渲染 + 自动提取“包含文字或图片”的回复记录）

## 快速开始

### 1) 获取会话

```bash
eval "$(bash scripts/get-token.sh)"
```

执行后可直接使用以下变量：

- `ZENTAO_URL`
- `ZENTAO_SESSION_ID`
- `ZENTAO_TOKEN`
- `ZENTAO_ACCOUNT`

### 2) 查询“我被指派的 Bug”

```bash
bash scripts/query-my-assigned-bugs.sh --project-name "冠盛项目" --limit 20
```

### 3) 查询单个 Bug 详情

```bash
bash scripts/query-bug-detail.sh --bug-id 55597 --format markdown
```

## 认证与缓存

`get-token.sh` 认证优先级：

1. `~/.zentao-v12-session.json`（缓存可用则直接复用）
2. `ZENTAO_SESSION_ID + ZENTAO_URL`
3. `ZENTAO_URL + ZENTAO_ACCOUNT + ZENTAO_PASSWORD`

缓存文件位置：

- `~/.zentao-v12-session.json`

缓存字段示例：

```json
{
  "url": "http://chandao.example.com",
  "sessionID": "xxxx",
  "token": "xxxx",
  "account": "your-account",
  "updatedAt": "2026-04-09T11:00:00.000Z"
}
```

## 环境变量

| 变量                | 必需     | 说明                                      |
| ------------------- | -------- | ----------------------------------------- |
| `ZENTAO_URL`        | 是       | 禅道地址，如 `http://chandao.example.com` |
| `ZENTAO_SESSION_ID` | 否       | 已有会话 ID（可跳过账号密码登录）         |
| `ZENTAO_ACCOUNT`    | 条件必需 | 账号密码登录或会话缓存匹配使用            |
| `ZENTAO_PASSWORD`   | 条件必需 | 账号密码登录使用                          |
| `ZENTAO_TOKEN`      | 否       | 登录返回值，接口一般不强依赖            |

## 常用接口示例（`*.json`）

查询我的 Bug：

```bash
curl -s "$ZENTAO_URL/my-bug-assignedTo-id_desc-0-100-1.json?zentaosid=$ZENTAO_SESSION_ID"
```

查询 Bug 详情：

```bash
curl -s "$ZENTAO_URL/bug-view-55597.json?zentaosid=$ZENTAO_SESSION_ID"
```

解决 Bug：

```bash
curl -s -X POST "$ZENTAO_URL/bug-resolve-55597.json?zentaosid=$ZENTAO_SESSION_ID" \
  --data-urlencode "resolution=fixed" \
  --data-urlencode "resolvedBuild=trunk"
```

## 输出约定

- 列表输出优先 JSON 数组，保留 `bug_id/title/status/assigned_to/assigned_at/url`
- 单 Bug 详情至少包含：
  - `steps_html`（原始富文本）
  - `steps_rendered`（渲染后纯文本/链接）
  - `reply_records`（包含文字或图片的回复记录）
  - 若回复中包含指派变更，展示 `assigned_from`、`assigned_to`
  - 每条回复必须展示 `comment_rendered`（即使该条已有图片，也不能省略文字）
- 图片统一输出可点击链接，避免终端渲染不一致

## 排障

会话失效：

- 现象：响应中出现 `user-login` 跳转或数据为空
- 处理：删除缓存后重登

```bash
rm -f ~/.zentao-v12-session.json
eval "$(bash scripts/get-token.sh)"
```

权限不足：

- 现象：响应中出现 `user-deny-*`
- 处理：联系管理员检查账号在禅道中的 API/模块权限

## 参考

- 接口清单：`api-reference.md`
- OpenAPI：`zentao-openapi.json`
- 技能说明：`SKILL.md`
