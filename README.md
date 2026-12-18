# coding-agent

一套面向 **Google Antigravity**（并兼容 **Gemini CLI / Claude Code / Cursor / Codex / OpenCode**）的个人 AI 编程规范与工程工作流套件。

本仓库将 [`cursor/plugins/pstack`](https://github.com/cursor/plugins/tree/main/pstack) 的全部 **2 个自定义子智能体 + 60 个工程 Skills** 完整适配到 Antigravity，并与精简版 **Karpathy Guidelines**、**L1/L2/L3 任务复杂度分级** 以及 **Java / Spring Boot / MyBatis-Plus / Maven / JS / Vue 版本对齐红线** 融为一体。

---

## 一、仓库结构

```text
coding-agent/
├── plugin.json                      # Antigravity 原生插件清单（含 logo 与快捷提示词）
├── rules/AGENTS.md                  # Antigravity 插件常驻全局规则
├── agents/                          # 2 个 Antigravity 适配版自定义子智能体
│   ├── poteto-agent.md              #   /poteto-mode 委托执行子智能体
│   └── comment-sicko.md             #   只读注释审查子智能体（配合 /no-comments）
├── skills/                          # 60 个 pstack 技能（36 个工作流/工具技能 + 24 条工程原则）
├── docs/
│   ├── harness/
│   │   ├── antigravity.md           # Antigravity 工具/模型/路径完整适配对照表
│   │   └── claude-code.md           # Claude Code 适配对照表（源自上游）
│   └── guide/                       # pstack 官方 10 篇进阶指南（01-setup ~ 10-recipes）
├── AGENTS.md                        # 通用规则入口（Antigravity 工作区 / Codex / OpenCode；Qoder 插件经 Hook 注入）
├── CLAUDE.md                        # Claude Code 规则入口
├── .claude-plugin/
│   ├── plugin.json                  # Claude Code 插件清单
│   └── marketplace.json             # Claude Code 插件市场清单
├── .cursor/
│   └── rules/coding-agent.mdc       # Cursor 常驻规则（alwaysApply: true）
├── .qoder-plugin/
│   └── plugin.json                  # Qoder 原生插件清单
├── hooks/
│   ├── hooks.json                   # Qoder SessionStart Hook：会话启动注入 AGENTS.md
│   └── inject-rules.sh              # Hook 脚本
├── assets/logo.png
└── LICENSE                          # MIT
```

---

## 二、快速安装

### 1. Antigravity（推荐：整包全局插件）

**Windows (PowerShell)：**
```powershell
git clone https://github.com/Morepractice/coding-agent.git "$HOME\.gemini\config\plugins\coding-agent"
```

**macOS / Linux：**
```bash
git clone https://github.com/Morepractice/coding-agent.git ~/.gemini/config/plugins/coding-agent
```

> **提示（避免重复加载规则）**：如果你已经在 `~/.gemini/GEMINI.md` 放了一份同名全局规则（例如为了同时兼容 Gemini CLI），建议只在插件目录保留 `agents/` + `skills/`，或直接删除重复的那一份规则文件。安装后无需重启，下一轮对话起自动生效，并可在 Antigravity 左侧 **Customizations** 面板随时启停。

### 2. Antigravity + Gemini CLI 共用全局规则

如果只想把常驻规则同步给 Gemini CLI 与 Antigravity 共用：
```powershell
# Windows (PowerShell)
curl.exe -fsSL https://raw.githubusercontent.com/Morepractice/coding-agent/main/AGENTS.md -o "$HOME\.gemini\GEMINI.md"
```
```bash
# macOS / Linux
curl -fsSL https://raw.githubusercontent.com/Morepractice/coding-agent/main/AGENTS.md -o ~/.gemini/GEMINI.md
```

### 3. Claude Code

```text
/plugin marketplace add Morepractice/coding-agent
/plugin install coding-agent@coding-agent-marketplace
```
如需同时使用常驻规范，可将 `CLAUDE.md` 复制到 `~/.claude/CLAUDE.md` 或项目根目录。

### 4. Codex / OpenCode / 其他支持 Agent Skills 的工具

```bash
npx skills add Morepractice/coding-agent
```
并按对应工具约定把 `AGENTS.md` 复制到全局或项目规则目录（例如 Codex 放 `~/.codex/AGENTS.md`）。

### 5. Cursor

将 `.cursor/rules/coding-agent.mdc` 复制到项目 `.cursor/rules/`，并按需复制 `skills/` 与 `agents/`。

### 6. Qoder（插件：常驻规则 + 按需技能）

Qoder 原生插件清单为 `.qoder-plugin/plugin.json`。安装后 60 个技能按需加载，仓库根 `AGENTS.md` 由 `hooks/hooks.json` 注册的 SessionStart hook 在每次会话启动时自动注入为常驻规则，无需手动复制规则文件（规则始终读取插件内的 `AGENTS.md`，改一处即生效）。Hook 在 Qoder 中统一通过 bash 执行，Windows 需已安装 Git Bash；Hook 配置变更后需重启 Qoder 才生效。

**方式 A：ZIP 导入（推荐）**

将仓库根目录打包为 ZIP（ZIP 根目录须直接包含 `.qoder-plugin/plugin.json`，不含 `.git`）：
```bash
# macOS / Linux
git clone https://github.com/Morepractice/coding-agent.git
cd coding-agent
zip -r ../coding-agent.zip . -x ".git/*" -x ".DS_Store" -x "__MACOSX/*"
```
```bash
# Windows（Git Bash）
git clone https://github.com/Morepractice/coding-agent.git
cd coding-agent
shopt -s dotglob
/c/Windows/System32/tar.exe -a -c -f ../coding-agent.zip --exclude=.git --exclude=.claude-plugin --exclude=.cursor *
```
> Windows 注意：不要用 PowerShell 的 `Compress-Archive` 打包——它默认不包含 `.qoder-plugin` 等隐藏目录；且压缩包内路径不能带 `./` 前缀，否则导入会报 `EXTENSION_PACKAGE_PATH_INVALID`。

在 Qoder 的插件管理界面导入该 ZIP 并启用，然后重启 Qoder。

**方式 B：手动注册**

```bash
# macOS / Linux
git clone https://github.com/Morepractice/coding-agent.git ~/.qoder/plugins/cache/local/coding-agent/1.1.0
```
```powershell
# Windows (PowerShell)
git clone https://github.com/Morepractice/coding-agent.git "$HOME\.qoder\plugins\cache\local\coding-agent\1.1.0"
```

在 `~/.qoder/plugins/installed_plugins_v2.json` 的 `plugins` 中合并追加（保留已有条目）：
```json
{
  "version": 2,
  "plugins": {
    "coding-agent@local": [
      {
        "scope": "user",
        "installPath": "<用户主目录>/.qoder/plugins/cache/local/coding-agent/1.1.0",
        "version": "1.1.0"
      }
    ]
  }
}
```

在 `~/.qoder/settings.json` 的 `enabledPlugins` 中合并追加 `"coding-agent@local": true`，然后重启 Qoder。

---

## 三、如何使用 Skills 与 Agents

### 1. Skills 的三种触发方式

本仓库中的 60 个 `pstack` Skills 保留了上游的 `disable-model-invocation: true` 设计——**好处是不会把 60 个技能的说明塞爆日常对话的上下文预算，也不会在简单修改时乱触发**。使用方式非常灵活：

1. **斜杠命令显式调用（最常用，推荐）**
   在 Antigravity 对话框直接输入 `/<skill-name>` 后跟你的需求，例如：
   - `/poteto-mode 复现并修复订单分页偶发重复数据的问题，先查根因再验证`
   - `/architect 设计多租户数据隔离中间件，先给两种数据结构方案对比`
   - `/how 梳理用户登录到 JWT 鉴权拦截器的完整执行链路`
   - `/why 这个定时任务为什么加了分布式锁却没有设置重试？`
   - `/blast-radius 我准备改 OrderStatusEnum，帮我查清楚会影响哪些上下游并实测验证`
   - `/interrogate 对抗审查我当前的 git diff，只报实测可证实的问题`
   - `/tdd 先写一个失败单测复现金额精度丢失 Bug，再修复并跑通`
   - `/no-comments 清理当前改动里多余的流水账注释`
   - `/unslop 把这份技术方案和 PR 描述里的 AI 腔去掉`
   - `/poteto-help 我不知道该用哪个 skill，帮我挑一个`

2. **全局规则自动分级协同（L1 / L2 / L3）**
   配合本仓库的 `AGENTS.md` / `GEMINI.md` 全局规则：
   - **L1（1~2 文件明确小改动）**：直接轻量编码并验证，不强拉重型工作流。
   - **L2（连续修 2 次未果 / 高风险逻辑 / 影响面评估）**：主智能体自动按路径读取 `tdd`、`blast-radius`、`interrogate`、`how`、`why` 或 `principle-attack-the-premise` 等技能执行。
   - **L3（新建模块 / 跨层跨端 ≥ 3 文件 / 契约变更）**：自动衔接 `architect` / `arena` / `poteto-mode` 先对齐数据结构与方案，再分步实施与实测验收。

3. **总控入口：`/poteto-mode` 自动编排 Playbooks**
   遇到需要高严谨度的工程任务时，直接用 **`/poteto-mode`** 开头。它会自动：
   1. 匹配最合适的 **Playbook**（内置 22 套标准剧本，见下方列表）并列出步骤清单；
   2. 在关键节点自动串联 `architect`、`tdd`、`interrogate`、`no-comments`、`unslop` 等技能与 `principle-*` 原则；
   3. 必要时通过 `invoke_subagent` 派发 `poteto-agent` / `comment-sicko` 协同完成并实测验收。

---

### 2. 高频场景速查（照抄提示词就能用）

| 你想做什么 | 推荐 Skill | 示例用法 |
| --- | --- | --- |
| 严谨完成任意复杂开发/排错 | `/poteto-mode` | `/poteto-mode 接口在高并发下偶发超卖，先复现再定位根因并验证修复` |
| 不知道该用哪个技能 | `/poteto-help` | `/poteto-help 我想重构导出模块但怕改坏老接口，该用什么组合？` |
| 摸清陌生模块是怎么跑的 | `/how` | `/how 这个项目的权限校验和动态路由是怎么串联起来的？` |
| 查历史：为什么当初这样设计 | `/why` | `/why 这里为什么手写 SQL 而不是用 MyBatis-Plus Wrapper？` |
| 彻底讲懂一个子系统（how + why） | `/teach` | `/teach 用图和通俗语言帮我彻底讲懂这里的消息重试机制` |
| 改前评估“会改坏哪里” | `/blast-radius` | `/blast-radius 如果修改全局异常处理器返回码，会影响哪些前端页面？` |
| 写代码前先定接口/类型/模块边界 | `/architect` | `/architect 先设计一下优惠券核销的状态机与核心表结构，先别写实现` |
| 让多路方案同台 PK 再取精华 | `/arena` | `/arena 用两种不同架构实现大文件分片上传，对比后融合最优方案` |
| 批量并行扫多个模块/文件 | `/swarm` | `/swarm 并行检查所有 Controller 是否有缺失参数校验的接口，汇总一份报告` |
| 对抗式 Review 找出真问题 | `/interrogate` | `/interrogate 严格审查我当前分支的改动，只保留能实锤的漏洞和边界问题` |
| 写最小失败测试驱动修 Bug | `/tdd` | `/tdd 复现分页查询 count 为 0 时的空指针异常并修复` |
| 清理废话注释与临时补丁 | `/no-comments` | `/no-comments 审查并清理本次 diff 中无意义的注释` |
| 让 AI 复述你的需求再开工 | `/in-your-own-words` | `/in-your-own-words 先用你的话复述一遍我的需求和验收标准，确认后再动工` |
| 把模糊想法提炼成高质量 Prompt | `/sharpen` / `/reframe` | `/sharpen 帮我把“做个通用审批流引擎”这个提示词打磨得更深、更可执行` |
| 给项目生成自动化验收 Skill | `/create-verification-skill` | `/create-verification-skill 为当前 Spring Boot + Vue 项目生成一套端到端验证技能` |
| 把踩过的坑固化成架构/Lint 护栏 | `/correct` / `/reflect` | `/correct 总结这周 AI 反复犯的错，尽量用编译/Lint/单测把它们锁死` |
| 去掉回复或文档里的“AI 腔” | `/unslop` / `/bro` | `/bro 用大白话重新解释一遍你刚才说的方案` |

---

### 3. 全部 60 个 Skills 分类一览

<details>
<summary><strong>A. 36 个工作流与工程工具 Skills（展开查看全部）</strong></summary>

#### 主入口、求助与需求澄清
| Skill | 用途 |
| --- | --- |
| `poteto-mode` | 严谨工程总入口，按任务自动匹配 22 个 Playbook 并联动原则与子智能体 |
| `poteto-help` | 导航助手：根据你的目标推荐最合适的 skill / playbook / principle 及提示词 |
| `setup-pstack` | 按角色配置模型与推理预算（在 Antigravity 中由 `docs/harness/antigravity.md` 映射档位） |
| `in-your-own-words` | 动手前让 Agent 用自己的话复述目标与问题，确认对齐 |
| `sharpen` | 只改写并深化提示词（补齐专业视角、原材料、验证方法），不直接执行任务 |
| `reframe` | 需求难以命名时，从跨领域术语重新界定问题并重写描述 |
| `figure-it-out` | 当内置 Playbook 都不适用时，现场设计一套可审计的严谨执行方案 |

#### 代码理解、上下文恢复与影响评估
| Skill | 用途 |
| --- | --- |
| `how` | 梳理某个子系统/链路的真实运行机制 |
| `why` | 基于 Git 提交、PR 讨论与记录考古“当初为什么这样设计”，严格区分实证与推断 |
| `teach` | 组合 `how` + `why`，循序渐进画图讲透复杂模块 |
| `blast-radius` | 针对看似微小的改动排查跨模块潜在破坏面，并通过真实运行证明安全性 |
| `recall` | 从近期会话记录与仓库上下文中快速重建某个主题的当前状态简报 |
| `ketchup` | 用通俗语言与简图总结本轮长对话中的最新进展和待你拍板的决策项 |
| `ketchup-video` | 将 `/ketchup` 的进展摘要制作成带字幕的简短幻灯片视频 |

#### 架构设计、多代理协作与审查
| Skill | 用途 |
| --- | --- |
| `architect` | 写跨边界代码前，先设计类型、接口签名与模块边界并比较两套形态 |
| `arena` | 并行生成 N 份候选实现，交叉评审后择优并嫁接其他方案的亮点 |
| `swarm` | 并行扇出 N 个独立子任务，最后汇总为一份统一报告 |
| `interrogate` | 多视角对抗审查 diff，只保留通过实际运行或严格推导证实的问题 |
| `no-comments` | 派发 `comment-sicko` 清理无意义注释与坏味道抑制标记，暴露需重构符号 |
| `tdd` | 在存在低成本本地测试路径时，先写必败回归测试再修复 |
| `typescript-best-practices` | 编辑 `.ts` / `.tsx` 时应用类型系统纪律的落地规范 |

#### 验证、基准与形式化方法
| Skill | 用途 |
| --- | --- |
| `benchmark-checklist` | 汇报性能提速/回退数据前的 7 项严苛核查清单（限流、预热、重复性、相关性等） |
| `create-verification-skill` | 为当前项目生成可复用的端到端功能验证技能与 Feature Map |
| `maintain-verification-skill` | 当项目演进导致既有验证技能漂移时，扫描并修正 Feature Map |
| `create-formal-verification-skill` | 针对并发竞态、重试、状态机、解析器等难测边界，生成形式化验证技能（如 TLA+ / Lean 4） |
| `maintain-formal-verification-skill` | 维护与同步已有的形式化验证模型与性质断言 |
| `statechart` | 用 TLC（TLA+）或 Lean 4 检验模型/证明并生成 Mermaid 状态图与最短反例路径 |

#### 写作、润色与团队沉淀
| Skill | 用途 |
| --- | --- |
| `unslop` | 扫描并清除文本中的 AI 套话与模板腔 |
| `bro` | 把上一条回复翻成无行话的直白人话 |
| `technical-writing` | 分层技术文档标准（Diátaxis + Google Developer Style + STE），适用于 README / RFC / PR |
| `show-me-your-work` | 将长任务的决策过程记录到可提交的 TSV 审计日志中 |
| `reflect` | 长任务收尾后复盘，把有效经验沉淀为 Skill 修改 |
| `correct` | 挖掘历史重复犯错模式，按“架构 > 类型 > Lint/CI > 测试 > 文档”层级根治 |
| `no-prose` | 清理冗余的 Agent 规则/Markdown，用代码、类型、Lint、测试替代无效说教 |
| `automate-me` | 提炼你的个人开发习惯，草拟一套专属的 `<your-name>-mode` 技能 |
| `make-bot-ui` | 构建带 webhook 唤醒能力的控制页面/仪表盘（特定工具场景） |

</details>

<details>
<summary><strong>B. 22 个 <code>poteto-mode</code> 内置 Playbooks（展开查看）</strong></summary>

`poteto-mode` 会根据你的任务自动匹配并加载 `skills/poteto-mode/playbooks/` 下的对应剧本：

| Playbook | 适用场景 |
| --- | --- |
| `investigation` | 只读调研：搞清代码怎么跑、为什么这么设计 |
| `bug-fix` | 先复现、查根因、带运行证据修复缺陷 |
| `perf-issue` | 针对实测慢点做追踪分析并在基线上优化 |
| `hillclimb` | 面向单一指标的科学迭代优化（假设 → 前后实测 → 每步可验证提交） |
| `runtime-forensics` | 通过埋点与实测排查内存泄漏、空转 CPU、偶发抖动 |
| `trace-forensics` | 分析已采集的 cpuprofile / trace / heap snapshot 性能剖析文件 |
| `feature` | 从明确数据结构出发实现新功能或行为变更 |
| `refactoring` | 严格保持外部行为不变的结构重构 |
| `prototype` | 用低成本一次性原型验证设计分歧或实证假设 |
| `visual-parity` | 像素级 UI 对齐与视觉一致性修复 |
| `authoring-a-skill` | 编写或修改 `SKILL.md` |
| `eval` | 盲测评估 Skill 或 Prompt 改动对 Agent 行为的影响 |
| `babysit` | 盯紧 PR/分支直到满足合并条件（解冲突、处理 Review、修 CI） |
| `shipping` | 对绿灯栈做独立验收并按序合入 |
| `autonomous-run` | 无人值守持续推进长任务直到达成验收条件 |
| `autopilot-full` | 多 PR 独立推进、验证并合并 |
| `autopilot-stack` | 多 PR 堆叠开发与验证（留给人工最终合并） |
| `session-pickup` | 接手并续跑前序会话未完成的工作 |
| `pause-safely` | 干净挂起进行中的任务以便后续无缝恢复 |
| `multi-phase-plan` | 跨阶段或堆叠 PR 的大型计划拆分与执行 |
| `worktree-cleanup` | 安全清理已合并/废弃的 Git Worktree 与冗余临时环境 |
| `opening-a-pr` | 整理小步有序提交并生成规范的 PR 标题与简报式正文 |

</details>

<details>
<summary><strong>C. 24 条工程原则 Skills（<code>principle-*</code>，展开查看）</strong></summary>

- **Core（核心）**：`principle-laziness-protocol`、`principle-foundational-thinking`、`principle-redesign-from-first-principles`、`principle-attack-the-premise`、`principle-subtract-before-you-add`、`principle-minimize-reader-load`、`principle-outcome-oriented-execution`、`principle-experience-first`、`principle-exhaust-the-design-space`、`principle-build-the-lever`
- **Architecture（架构）**：`principle-model-the-domain`、`principle-boundary-discipline`、`principle-type-system-discipline`、`principle-make-operations-idempotent`、`principle-migrate-callers-then-delete-legacy-apis`、`principle-separate-before-serializing-shared-state`
- **Verification（验证）**：`principle-prove-it-works`、`principle-fix-root-causes`、`principle-sequence-verifiable-units`、`principle-test-behavior-not-implementation`、`principle-explain-the-number`
- **Delegation & Meta（委派与沉淀）**：`principle-guard-the-context-window`、`principle-never-block-on-the-human`、`principle-encode-lessons-in-structure`

</details>

---

### 4. 内置自定义 Subagents 说明

本仓库在 `agents/` 目录下提供两个已完成 Antigravity YAML frontmatter 适配的自定义子智能体（`subagent: true`，`mainAgent: false`，`model: inherit`）：

| Agent | 职责与触发方式 |
| --- | --- |
| **`poteto-agent`** | `poteto-mode` 派生委托编码/调研任务时使用的子智能体，启动前自动通读本地 `poteto-mode/worker.md` 与 `SKILL.md` 及原则索引，确保多代理协作不偏航。**不作为顶层主入口直接运行 Playbook**，由主智能体通过 `invoke_subagent(TypeName="poteto-agent", ...)` 调用。 |
| **`comment-sicko`** | 只读注释审查子智能体，通常由 **`/no-comments`** 技能派生（`invoke_subagent(TypeName="comment-sicko", ...)`），专杀流水账注释、废弃注释代码与坏味道 Lint 抑制，仅保留公共 API 契约文档和外部约束说明，绝不直接改业务代码。 |

---

### 5. Antigravity 专属适配要点

由于上游 `pstack` 面向 Cursor 编写，本仓库额外提供了 [`docs/harness/antigravity.md`](./docs/harness/antigravity.md) 并在全局规则中内置了自动映射：
- **工具映射**：`Task` → `invoke_subagent`、`AskQuestion` → `ask_question`、`todolist` → `update_steps` / Task Artifact（绝不误用管理后台进程的 `manage_task`）、`control-ui` → Antigravity 内置 `browser` 子智能体、`control-cli` → `run_command`。
- **模型映射**：`invoke_subagent` 的 `Model` 仅传递 Antigravity 合法枚举（`inherit` / `flash_lite` / `flash` / `pro`），绝不透传 Cursor 的模型 slug。
- **Cursor 专属能力降级**：遇到 Cursor Automations（`benny`）、Bugbot 或 `cursor-team-kit`（`/deslop`）时单行说明跳过并继续，不阻断流程。

---

## 四、常驻全局规范亮点（`AGENTS.md` / `rules/AGENTS.md`）

1. **L1 / L2 / L3 任务复杂度分级**：小改动轻量直做不啰嗦；连错 2 次强制质疑前提查根因；跨层/跨端 ≥ 3 文件先用 `architect` 对齐再落地。
2. **修剪版 Karpathy 护栏**：编码前先查后改、最小简洁实现、精准修改（不动无关代码与注释）、实测通过再宣告完成。
3. **Java / Spring Boot / MyBatis-Plus / Maven / JS / Vue 版本红线**：
   - 写代码前强制先查 `pom.xml`、`application*.yml|properties`、`package.json`、`vite.config.*` / `vue.config.*` / `tsconfig.json`，严禁使用超出项目版本的语法或跨代 API（如 JDK 8 禁用 `var`/Record、Spring Boot 2.x `javax.*` vs 3.x `jakarta.*`、Vue 2 Options API/Vuex vs Vue 3 `<script setup>`/Pinia）；
   - Java `List` / 数组操作尽量使用 **Stream API**（按 JDK 版本选终结操作）并优先复用项目既有集合/数组工具类（`CollUtil`、`CollectionUtils`、`ArrayUtil`、`Arrays` 等）。

---

## 五、上游致谢

- [`cursor/plugins/pstack`](https://github.com/cursor/plugins/tree/main/pstack)（Lauren Tan / poteto，MIT License）
- [`forrestchang/andrej-karpathy-skills`](https://github.com/forrestchang/andrej-karpathy-skills)（MIT License）
