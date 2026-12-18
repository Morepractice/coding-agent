# pstack in Antigravity

`pstack` 技能原文面向 Cursor 编写。在 **Google Antigravity**（App / CLI / IDE）中运行任何 `pstack` 技能、Playbook 或子智能体时，请遵循下方映射表。若某项 Cursor 字段在 Antigravity 中不存在，直接忽略并简短说明，切勿向工具 schema 传递不合法的参数或模型 slug。

---

## 1. 工具映射（Tools）

| Cursor (`pstack` 原文) | Antigravity 等价工具 / 做法 |
| --- | --- |
| `Task`（派生子智能体） | `invoke_subagent`（传入 `TypeName`、`Role`、`Prompt`、`Workspace`、`Model`） |
| `AskQuestion` | `ask_question`（多选/方案确认）；简单是/否问题直接用纯文本提问 |
| `todolist` / Todo 工具 | `update_steps`（实时步骤清单）或 Task Artifact。**不要**使用 `manage_task`（仅用于管理后台命令/进程） |
| 运行其他 pstack 技能（`/name` 或 "the **name** skill"） | 用 `read_file` 读取 `<pstack>/skills/<name>/SKILL.md` 并执行（`<pstack>` 为当前插件或技能目录根路径） |
| `Grep` / `Glob` / 文件读取与编辑 | 使用当前会话实际暴露的文件工具或 `run_command`（Windows PowerShell 注意勿假设 POSIX `grep`/`head`） |
| `control-ui`（`cursor-team-kit`） | 使用 Antigravity 内置 `browser` 子智能体进行真实页面访问、交互与截图验证 |
| `control-cli`（`cursor-team-kit`） | 直接使用 `run_command` 驱动 CLI 并核验真实退出码与输出 |
| 并行扇出（`swarm` / `arena` 技能） | 并发调用多个 `invoke_subagent`，或使用 `run_workflow`（`parallel` / `pipeline`）；仅在用户显式输入 `/swarm` 时才使用 Antigravity 原生 `swarm` 工具 |

---

## 2. 子智能体参数映射（Subagent fields）

| Cursor (`pstack` 原文) | Antigravity 等价用法 |
| --- | --- |
| `subagent_type: "poteto-agent"` | `invoke_subagent` 中设 `TypeName: "poteto-agent"` |
| `subagent_type: "comment-sicko"` | `invoke_subagent` 中设 `TypeName: "comment-sicko"` |
| `subagent_type: "generalPurpose"` / `readonly: false` | `TypeName: "self"`（继承主智能体全部读写与 MCP 能力） |
| `readonly: true` | `TypeName: "research"`（只读调研沙盒） |
| `environment: "cloud"` | `Workspace: "branch"`（独立克隆隔离）或 `Workspace: "share"`（共享仓库存储隔离） |
| `environment: "local"` | `Workspace: "inherit"`（默认） |
| `cloud_base_branch: <b>` | 在 `Prompt` 中明确指示子智能体先切到 `<b>` 分支 |
| `run_in_background: true` | 省略；`invoke_subagent` 默认后台异步运行，完成后自动通知，无需轮询 |
| `resume` | 向已有子智能体调用 `send_message(Recipient=conversationId, ...)`；遵循 `poteto-mode` 默认原则：常规重试/新任务优先派发新子智能体 |
| `file_attachments` | 在 `Prompt` 中直接列出文件绝对路径（派给 `browser` 子智能体的参考/上传文件需按规范暂存到 `browser_sandbox/`） |

---

## 3. 模型映射（Models）

Antigravity `invoke_subagent` 的 `Model` 参数仅接受以下枚举值：**`inherit`**、**`flash_lite`**、**`flash`**、**`pro`**。

| Cursor (`pstack` 模型写法) | Antigravity `invoke_subagent` 的 `Model` 映射 |
| --- | --- |
| `claude-opus-5-5-xhigh-fast` / `claude-fable-5-2-high` / `gemini-4-neon-xhigh` 等高难度推理角色 | 使用 `inherit`（推荐，继承当前主模型）或 `pro`；**绝不**将 Cursor slug 传给 `Model` |
| `swarm workers` / 轻量机械修改与批量扫描 | 使用 `flash` 或 `flash_lite` |
| `auto` / `inherit-parent` | 使用 `inherit`（或省略 `Model`） |
| `~/.cursor/rules/pstack-models.mdc` | Antigravity 中无需写 `.mdc` 模型路由文件；模型策略通过全局 `~/.gemini/GEMINI.md` 或调用时的 `Model` 档位控制 |

---

## 4. 路径映射（Paths）

| Cursor (`pstack` 原文) | Antigravity 实际路径 |
| --- | --- |
| `~/.cursor/plugins/` | `~/.gemini/config/plugins/`（例如 `~/.gemini/config/plugins/pstack/` 或 `~/.gemini/config/plugins/coding-agent/`） |
| `.cursor/skills/`、`~/.cursor/skills/` | `.agents/skills/`、`~/.gemini/config/skills/`、`~/.agents/skills/` |
| `.cursor/rules/*.mdc` | 全局 `~/.gemini/GEMINI.md`（或 `~/.gemini/config/rules/*.md`）；项目级 `AGENTS.md` / `.agents/rules/*.md` |
| 会话记录 `~/.cursor/projects/.../agent-transcripts/` | `<appDataDir>/brain/<conversation-id>/.system_generated/logs/transcript.jsonl` |

---

## 5. Cursor 专属能力降级策略

Antigravity 不内置 Cursor Automations、Bugbot、Cursor Cloud Agents 或 `cursor-team-kit`。当某个 playbook 步骤明确依赖这些专属能力时，在回复中单行说明：

`Skipped in Antigravity: <step>. <reason>.`

然后继续下一步，不要因此中断或反复重试。

| Cursor 专属功能 | Antigravity 处理方式 |
| --- | --- |
| Cursor Automations（`automations/benny`、`update_state`、webhooks） | 跳过并单行说明；如需定时巡检，可改用 Antigravity 内置 `schedule` 工具或 `/automation` 技能 |
| Bugbot | GitHub PR 上的 Bugbot 评论按普通 PR Review Thread 处理（通过 `github` MCP 或 `gh`）；无 Bugbot 检查时跳过等待步骤 |
| `cursor-team-kit` 的 `/deslop` | 跳过或按本插件内置 `unslop` + `no-comments` 技能人工/子智能体把关 |
| Built-in PR tool | 使用已连接的 `github` MCP 工具或本地 `git` / `gh` 命令 |
