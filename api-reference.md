# 禅道12旧接口（*.json）参考

基础路径：`{ZENTAO_URL}`

认证方式（旧接口）：
1. `GET /api-getSessionID.json` 获取 `sessionID/rand`
2. `POST /user-login.json?zentaosid={sessionID}` 登录
3. 后续接口统一携带：`?zentaosid={sessionID}`

> 说明：本文件按禅道12旧 `*.json` 路由模板生成，并保留对应 v2 来源路径，便于迁移对照。

## 接口总览

| 方法 | 旧接口路径 | 对应 v2 路径 | 说明 |
|------|-----------|-------------|------|
| GET | `/api-getSessionID.json` | `(legacy)` | 获取会话ID与rand |
| DELETE | `/bug-delete-{bugID}.json` | `/bugs/{bugID}` | 删除 Bug |
| GET | `/bug-view-{bugID}.json` | `/bugs/{bugID}` | 获取 Bug 详情 |
| POST | `/bug-create.json` | `/bugs` | 创建 Bug |
| PUT | `/bug-activate-{bugID}.json` | `/bugs/{bugID}/activate` | 激活 Bug |
| PUT | `/bug-close-{bugID}.json` | `/bugs/{bugID}/close` | 关闭 Bug |
| PUT | `/bug-edit-{bugID}.json` | `/bugs/{bugID}` | 修改 Bug |
| PUT | `/bug-resolve-{bugID}.json` | `/bugs/{bugID}/resolve` | 解决 Bug |
| DELETE | `/build-delete-{buildID}.json` | `/builds/{buildID}` | 删除版本 |
| POST | `/build-create.json` | `/builds` | 创建版本 |
| PUT | `/build-edit-{buildID}.json` | `/builds/{buildID}` | 修改版本 |
| DELETE | `/epic-delete-{epicID}.json` | `/epics/{epicID}` | 删除业务需求 |
| GET | `/epic-view-{epicID}.json` | `/epics/{storyID}` | 获取业务需求详情 |
| POST | `/epic-create.json` | `/epics` | 创建业务需求 |
| PUT | `/epic-activate-{epicID}.json` | `/epics/{epicID}/activate` | 激活业务需求 |
| PUT | `/epic-change-{epicID}.json` | `/epics/{epicID}/change` | 变更业务需求 |
| PUT | `/epic-close-{epicID}.json` | `/epics/{epicID}/close` | 关闭业务需求 |
| PUT | `/epic-edit-{epicID}.json` | `/epics/{epicID}` | 修改业务需求 |
| DELETE | `/execution-delete-{executionID}.json` | `/executions/{executionID}` | 删除执行 |
| GET | `/execution-bugs-{executionID}.json` | `/executions/{id}/bugs` | Bug 列表 |
| GET | `/execution-builds-{executionID}.json` | `/executions/{id}/builds` | 版本列表 |
| GET | `/execution-stories-{executionID}.json` | `/executions/{id}/stories` | 需求列表 |
| GET | `/execution-tasks-{executionID}.json` | `/executions/{id}/tasks` | 任务列表 |
| GET | `/execution-testcases-{executionID}.json` | `/executions/{id}/testcases` | 测试用例列表 |
| GET | `/execution-testtasks-{executionID}.json` | `/executions/{id}/testtasks` | 测试单列表 |
| GET | `/execution-view-{executionID}.json` | `/executions/{executionID}` | 获取执行详情 |
| POST | `/execution-create.json` | `/executions` | 创建执行 |
| PUT | `/execution-edit-{executionID}.json` | `/executions/{executionID}` | 修改执行 |
| GET | `/execution.json` | `/executions` | 获取执行列表 |
| DELETE | `/feedback-delete-{feedbackID}.json` | `/feedbacks/{feedbackID}` | 删除反馈 |
| GET | `/feedback-view-{feedbackID}.json` | `/feedbacks/{feedbackID}` | 获取反馈详情 |
| POST | `/feedback-create.json` | `/feedbacks` | 创建反馈 |
| PUT | `/feedback-activate-{feedbackID}.json` | `/feedbacks/{feedbackID}/activate` | 激活反馈 |
| PUT | `/feedback-close-{feedbackID}.json` | `/feedbacks/{feedbackID}/close` | 关闭反馈 |
| PUT | `/feedback-edit-{feedbackID}.json` | `/feedbacks/{feedbackID}` | 修改反馈 |
| DELETE | `/file-delete-{fileID}.json` | `/files/{fileID}` | 删除附件 |
| POST | `/file-create.json` | `/files` | 编辑附件名称 |
| DELETE | `/product-delete-{productID}.json` | `/products/{productID}` | 删除产品 |
| GET | `/product-bugs-{productID}.json` | `/products/{id}/bugs` | Bug 列表 |
| GET | `/product-epics-{productID}.json` | `/products/{id}/epics` | 业务需求列表 |
| GET | `/product-feedbacks-{productID}.json` | `/products/{id}/feedbacks` | 反馈列表 |
| GET | `/product-productplans-{productID}.json` | `/products/{id}/productplans` | 产品计划列表 |
| GET | `/product-releases-{productID}.json` | `/products/{id}/releases` | 发布列表 |
| GET | `/product-requirements-{productID}.json` | `/products/{id}/requirements` | 用户需求列表 |
| GET | `/product-stories-{productID}.json` | `/products/{id}/stories` | 需求列表 |
| GET | `/product-systems-{productID}.json` | `/products/{id}/systems` | 应用列表 |
| GET | `/product-testcases-{productID}.json` | `/products/{id}/testcases` | 测试用例列表 |
| GET | `/product-testtasks-{productID}.json` | `/products/{id}/testtasks` | 测试单列表 |
| GET | `/product-tickets-{productID}.json` | `/products/{id}/tickets` | 工单列表 |
| GET | `/product-view-{productID}.json` | `/products/{productID}` | 获取产品详情 |
| POST | `/product-create.json` | `/products` | 创建产品 |
| PUT | `/product-edit-{productID}.json` | `/products/{productID}` | 修改产品 |
| GET | `/product.json` | `/products` | 获取产品列表 |
| DELETE | `/productplan-delete-{productplanID}.json` | `/productplans/{productplanID}` | 删除产品计划 |
| GET | `/productplan-view-{productplanID}.json` | `/productplans/{planID}` | 获取产品计划详情 |
| POST | `/productplan-create.json` | `/productplans` | 创建产品计划 |
| PUT | `/productplan-edit-{productplanID}.json` | `/productplans/{productplanID}` | 修改产品计划 |
| DELETE | `/program-delete-{programID}.json` | `/programs/{programID}` | 删除项目集 |
| GET | `/program-products-{programID}.json` | `/programs/{programID}/products` | 获取项目集的产品列表 |
| GET | `/program-projects-{programID}.json` | `/programs/{programID}/projects` | 获取项目集的项目列表 |
| GET | `/program-view-{programID}.json` | `/programs/{programID}` | 获取项目集详情 |
| POST | `/program-create.json` | `/programs` | 创建项目集 |
| PUT | `/program-edit-{programID}.json` | `/programs/{programID}` | 修改项目集 |
| GET | `/program.json` | `/programs` | 获取项目集列表 |
| DELETE | `/project-delete-{projectID}.json` | `/projects/{projectID}` | 删除项目 |
| GET | `/project-bugs-{projectID}.json` | `/projects/{id}/bugs` | Bug 列表 |
| GET | `/project-builds-{projectID}.json` | `/projects/{id}/builds` | 版本列表 |
| GET | `/project-executions-{projectID}.json` | `/projects/{id}/executions` | 执行列表 |
| GET | `/project-stories-{projectID}.json` | `/projects/{id}/stories` | 需求列表 |
| GET | `/project-testcases-{projectID}.json` | `/projects/{id}/testcases` | 测试用例列表 |
| GET | `/project-testtasks-{projectID}.json` | `/projects/{id}/testtasks` | 测试单列表 |
| POST | `/project-create.json` | `/projects` | 创建项目 |
| PUT | `/project-edit-{projectID}.json` | `/projects/{projectID}` | 修改项目 |
| GET | `/project.json` | `/projects` | 获取项目列表 |
| DELETE | `/release-delete-{releaseID}.json` | `/releases/{releasID}` | 删除发布 |
| POST | `/release-create.json` | `/releases` | 创建发布 |
| PUT | `/release-edit-{releaseID}.json` | `/releases/{releasID}` | 修改发布 |
| DELETE | `/requirement-delete-{requirementID}.json` | `/requirements/{requirementID}` | 删除用户需求 |
| GET | `/requirement-view-{requirementID}.json` | `/requirements/{storyID}` | 获取用户需求详情 |
| POST | `/requirement-create.json` | `/requirements` | 创建用户需求 |
| PUT | `/requirement-activate-{requirementID}.json` | `/requirements/{requirementID}/activate` | 激活用户需求 |
| PUT | `/requirement-change-{requirementID}.json` | `/requirements/{requirementID}/change` | 变更用户需求 |
| PUT | `/requirement-close-{requirementID}.json` | `/requirements/{requirementID}/close` | 关闭用户需求 |
| PUT | `/requirement-edit-{requirementID}.json` | `/requirements/{requirementID}` | 修改用户需求 |
| DELETE | `/story-delete-{storyID}.json` | `/stories/{storyID}` | 删除需求 |
| GET | `/story-view-{storyID}.json` | `/stories/{storyID}` | 获取需求详情 |
| POST | `/story-create.json` | `/stories` | 创建需求 |
| PUT | `/story-activate-{storyID}.json` | `/stories/{storyID}/activate` | 激活需求 |
| PUT | `/story-change-{storyID}.json` | `/stories/{storyID}/change` | 变更需求 |
| PUT | `/story-close-{storyID}.json` | `/stories/{storyID}/close` | 关闭需求 |
| PUT | `/story-edit-{storyID}.json` | `/stories/{storyID}` | 修改需求 |
| POST | `/system-create.json` | `/systems` | 创建应用 |
| PUT | `/system-edit-{systemID}.json` | `/systems/{systemID}` | 修改应用 |
| DELETE | `/task-delete-{taskID}.json` | `/tasks/{taskID}` | 删除任务 |
| GET | `/task-view-{taskID}.json` | `/tasks/{taskID}` | 获取任务详情 |
| POST | `/task-create.json` | `/tasks` | 创建任务 |
| PUT | `/task-activate-{taskID}.json` | `/tasks/{taskID}/activate` | 激活任务 |
| PUT | `/task-close-{taskID}.json` | `/tasks/{taskID}/close` | 关闭任务 |
| PUT | `/task-edit-{taskID}.json` | `/tasks/{taskID}` | 修改任务 |
| PUT | `/task-finish-{taskID}.json` | `/tasks/{taskID}/finish` | 完成任务 |
| PUT | `/task-start-{taskID}.json` | `/tasks/{taskID}/start` | 启动任务 |
| DELETE | `/testcase-delete-{testcaseID}.json` | `/testcases/{testcasID}` | 删除测试用例 |
| GET | `/testcase-view-{testcaseID}.json` | `/testcases/{caseID}` | 获取测试用例详情 |
| POST | `/testcase-create.json` | `/testcases` | 创建测试用例 |
| PUT | `/testcase-edit-{testcaseID}.json` | `/testcases/{testcasID}` | 修改测试用例 |
| DELETE | `/testtask-delete-{testtaskID}.json` | `/testtasks/{testtaskID}` | 删除测试单 |
| POST | `/testtask-create.json` | `/testtasks` | 创建测试单 |
| PUT | `/testtask-edit-{testtaskID}.json` | `/testtasks/{testtaskID}` | 修改测试单 |
| DELETE | `/ticket-delete-{ticketID}.json` | `/tickets/{ticketID}` | 删除工单 |
| GET | `/ticket-view-{ticketID}.json` | `/tickets/{ticketID}` | 获取工单详情 |
| POST | `/ticket-create.json` | `/tickets` | 创建工单 |
| PUT | `/ticket-activate-{ticketID}.json` | `/tickets/{ticketID}/activate` | 激活工单 |
| PUT | `/ticket-close-{ticketID}.json` | `/tickets/{ticketID}/close` | 关闭工单 |
| PUT | `/ticket-edit-{ticketID}.json` | `/tickets/{ticketID}` | 修改工单 |
| DELETE | `/user-delete-{userID}.json` | `/users/{userID}` | 删除用户 |
| GET | `/user-view-{userID}.json` | `/users/{userID}` | 获取用户详情 |
| POST | `/user-create.json` | `/users` | 创建用户 |
| POST | `/user-login.json` | `/users/login` | 登录获取 token |
| POST | `/user-login.json` | `(legacy)` | JSON登录（需zentaosid） |
| PUT | `/user-edit-{userID}.json` | `/users/{userID}` | 修改用户信息 |
| GET | `/user.json` | `/users` | 获取用户列表 |

## 常用精确模板（已在当前禅道12环境验证）

- `GET /my-bug-assignedTo-id_desc-0-{recPerPage}-1.json?zentaosid={sessionID}`
- `GET /bug-view-{bugID}.json?zentaosid={sessionID}`
- `GET /bug-browse-{productID}-0-all-0-id_desc-0-{recPerPage}-1.json?zentaosid={sessionID}`
- `GET /product.json?zentaosid={sessionID}`
