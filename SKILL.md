---
name: zentao v12
description: 调用禅道（ZenTao）12.x 版二次开发 `*.json` 接口完成项目管理查询与操作，覆盖项目集、产品、项目、执行、需求（Story/Epic/Requirement）、Bug、任务、测试用例、测试单、产品计划、版本、发布、反馈、工单、应用、用户、文件等模块的增删改查及状态流转。当用户提到禅道12、`*.json` 接口、`zentaosid`、查询 Bug/任务/需求时使用本技能。
---

# 禅道v12接口

## 配置

优先级从高到低：

| 变量                | 说明                                                         |
| ------------------- | ------------------------------------------------------------ |
| `ZENTAO_URL`        | 服务器地址，如 `http://zentao.example.com/zentao`            |
| `ZENTAO_SESSION_ID` | 已登录会话ID（可选，提供后可跳过账号密码登录）               |
| `ZENTAO_ACCOUNT`    | 登录账号（会话缓存与账号密码登录场景使用）                   |
| `ZENTAO_PASSWORD`   | 登录密码（仅账号密码登录场景使用）                           |
| `ZENTAO_TOKEN`      | 登录返回的用户 token（接口通常不强依赖，但会一并输出与缓存） |

会话缓存文件：`~/.zentao-v12-session.json`

首次成功登录后会自动写入缓存，后续优先复用。

## 认证流程

禅道12接口统一通过 `zentaosid` 查询参数鉴权。

推荐命令：

```bash
eval "$(bash scripts/get-token.sh)"
# 执行后可直接使用：
# $ZENTAO_URL
# $ZENTAO_SESSION_ID
# $ZENTAO_TOKEN
# $ZENTAO_ACCOUNT
```

脚本认证优先级（`scripts/get-token.sh`）：

1. `~/.zentao-v12-session.json`（命中且会话有效则直接返回）
2. 环境变量 `ZENTAO_SESSION_ID + ZENTAO_URL`
3. 环境变量 `ZENTAO_URL + ZENTAO_ACCOUNT + ZENTAO_PASSWORD` 走登录流程

维护约定：

- 新增或维护脚本时统一依赖 `get-token.sh`，避免重复实现登录逻辑

后续所有请求统一携带：`?zentaosid=$ZENTAO_SESSION_ID`

## 执行 API 调用的步骤

1. 运行 `eval "$(bash scripts/get-token.sh)"` 获取会话。
2. 根据用户意图选择正确接口端点（参见 [api-reference.md](api-reference.md)）。
3. 若为编辑类接口，优先先查详情后再构造提交参数。
4. 写操作前默认确认；用户明确要求可直接执行。
5. 执行请求，解析 `{"status":"success","data":"..."}` 响应结构。
6. 以结构化结果输出（ID、标题、状态、责任人、时间、可点击链接）。

## 脚本清单（推荐）

| 脚本                                | 用途                                                             |
| ----------------------------------- | ---------------------------------------------------------------- |
| `scripts/get-token.sh`              | 统一获取/复用会话，并写入 `~/.zentao-v12-session.json`           |
| `scripts/query-my-assigned-bugs.sh` | 查询“我被指派的 Bug”，支持按项目名过滤                           |
| `scripts/query-bug-detail.sh`       | 查询单个 Bug 详情，输出 `steps_html`、`steps_rendered`，并自动展示所有“包含文字或图片”的回复记录 |

## 模块总览

接口以 `*.json` 路由为主，常见模式：

| 模块        | 常见接口模式         | 支持操作                                    |
| ----------- | -------------------- | ------------------------------------------- |
| Program     | `/program*.json`     | 列表/详情/增改删 + 关联产品/项目            |
| Product     | `/product*.json`     | 列表/详情/增改删 + 关联需求/Bug/用例/发布等 |
| Project     | `/project*.json`     | 列表/详情/增改删 + 关联执行/需求/Bug/测试   |
| Execution   | `/execution*.json`   | 列表/详情/增改删 + 关联需求/任务/Bug/测试   |
| Story       | `/story*.json`       | 增删改查 + change/close/activate            |
| Epic        | `/epic*.json`        | 增删改查 + change/close/activate            |
| Requirement | `/requirement*.json` | 增删改查 + change/close/activate            |
| Bug         | `/bug*.json`         | 增删改查 + resolve/close/activate           |
| Task        | `/task*.json`        | 增删改查 + start/finish/close/activate      |
| Testcase    | `/testcase*.json`    | 增删改查                                    |
| Productplan | `/productplan*.json` | 增删改查                                    |
| Build       | `/build*.json`       | 增删改查                                    |
| Release     | `/release*.json`     | 增删改查                                    |
| Testtask    | `/testtask*.json`    | 增删改查                                    |
| Feedback    | `/feedback*.json`    | 增删改查 + close/activate                   |
| Ticket      | `/ticket*.json`      | 增删改查 + close/activate                   |
| System      | `/system*.json`      | 增改查                                      |
| User        | `/user*.json`        | 增删改查                                    |
| File        | `/file*.json`        | 编辑名称 + 删除                             |

> 精确端点请以 [api-reference.md](api-reference.md) 与 [zentao-openapi.json](zentao-openapi.json) 为准。

## 分页与筛选

禅道12接口常见分页/筛选嵌入路径段，例如：

- `...-id_desc-0-20-1.json` 对应排序 + 总数 + 每页 + 页码
- `...-browseType-...json` 对应筛选类型

常见排序与分页含义：

| 路径段    | 说明                           |
| --------- | ------------------------------ |
| `id_desc` | 按 ID 倒序                     |
| `0`       | recTotal（由系统计算时常传 0） |
| `20`      | recPerPage                     |
| `1`       | pageID                         |

## 常用操作示例

### 查询“我被指派的 Bug”（支持项目过滤）

```bash
bash scripts/query-my-assigned-bugs.sh --project-name "冠盛项目" --limit 1
```

### 查询单个 Bug 详情（含重现步骤富文本渲染）

```bash
bash scripts/query-bug-detail.sh --bug-id 55635 --format markdown
```

### 直接请求接口查看我的 Bug（按 ID 倒序）

```bash
curl -s "$ZENTAO_URL/my-bug-assignedTo-id_desc-0-100-1.json?zentaosid=$ZENTAO_SESSION_ID"
```

### 查看项目 Bug 列表

```bash
curl -s "$ZENTAO_URL/bug-browse-{productID}-0-all-0-id_desc-0-20-1.json?zentaosid=$ZENTAO_SESSION_ID"
```

## 常用枚举值速查

| 字段                        | 可选值                                                                                                          |
| --------------------------- | --------------------------------------------------------------------------------------------------------------- |
| 项目模式 `model`            | `scrum`, `waterfall`, `kanban`, `agileplus`, `waterfallplus`                                                    |
| Bug 类型 `type`             | `codeerror`, `config`, `install`, `security`, `performance`, `standard`, `automation`, `designdefect`, `others` |
| Bug 解决方案 `resolution`   | `fixed`, `notrepro`, `bydesign`, `duplicate`, `external`, `postponed`, `willnotfix`, `tostory`                  |
| 需求关闭原因 `closedReason` | `done`, `subdivided`, `duplicate`, `postponed`, `willnotdo`, `cancel`, `bydesign`                               |
| 用例类型 `type`             | `unit`, `interface`, `feature`, `install`, `config`, `performance`, `security`, `other`                         |
| 测试单类型 `type`           | `integrate`, `system`, `acceptance`, `performance`, `safety`                                                    |

## 意图识别规则

| 用户意图关键词           | 对应操作                                                                            |
| ------------------------ | ----------------------------------------------------------------------------------- |
| 查我被指派的 Bug         | `scripts/query-my-assigned-bugs.sh`                                                 |
| 查单个 Bug 详情/重现步骤 | `scripts/query-bug-detail.sh --bug-id <id>`                                         |
| 查项目 Bug 列表          | `GET /bug-browse-{productID}-...json?zentaosid=...`                                 |
| 新增/修改/关闭/激活 Bug  | `/bug-create.json`、`/bug-edit-*.json`、`/bug-close-*.json`、`/bug-activate-*.json` |
| 新增/关闭/激活需求       | `/story-create.json`、`/story-close-*.json`、`/story-activate-*.json`               |
| 新增/启动/完成任务       | `/task-create.json`、`/task-start-*.json`、`/task-finish-*.json`                    |
| 获取产品/项目/项目集     | `/product*.json`、`/project*.json`、`/program*.json`                                |

## 注意事项

- 本技能优先使用禅道12二次开发 `*.json` 接口，不走 `api.php/v2`。
- 若返回 `{"status":"success","data":"{\"locate\":\"...user-login...\"}"}`，通常是会话失效或未携带 `zentaosid`。
- 若跳转 `user-deny-*`，说明账号权限不足（尤其是 `api` 模块权限）。
- 写操作前默认先确认；用户明确要求直接执行时可跳过确认。
- 单 Bug 查询需输出 `steps_html`、`steps_rendered`，以及 `reply_records`（保留包含文字或图片的回复）；若回复涉及指派变更，需显示 `assigned_from -> assigned_to`；每条回复必须展示 `comment_rendered`（即使同时包含图片也不得省略文字）；图片默认输出可点击链接。
- 如缓存会话异常，可删除 `~/.zentao-v12-session.json` 后重新执行 `get-token.sh`。

## 完整 API 参考

- 接口总览：[api-reference.md](api-reference.md)
- OpenAPI 描述：[zentao-openapi.json](zentao-openapi.json)

## 备用资源

- 禅道 API 1.0 文档（接口）：https://www.zentao.net/book/api/1397.html
