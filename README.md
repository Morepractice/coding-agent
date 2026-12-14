# coding-agent

一套把 **修剪版 Karpathy Guidelines** 与 **`superpowers-zh` 中文工作流** 结合起来的多工具 AI 编程规范与技能仓库。

> **核心设计**：用精简 `AGENTS.md` 作为常驻护栏与任务复杂度路由器（L1/L2/L3），日常小改轻量直做；遇到复杂需求或疑难 Bug 再按需唤醒 `superpowers-zh` 流程技能（已主动排除强拦截型的 `using-superpowers`，避免小任务被拖慢）。

---

## 仓库结构

```text
coding-agent/
├── plugin.json                      # Antigravity 原生插件清单
├── rules/AGENTS.md                  # Antigravity 插件常驻规则
├── skills/                          # 20 个 superpowers-zh 按需工作流技能（已排除 using-superpowers）
├── AGENTS.md                        # 通用规则入口（Antigravity 工作区 / Codex / OpenCode）
├── CLAUDE.md                        # Claude Code 规则入口
├── .claude-plugin/
│   ├── plugin.json                  # Claude Code 插件清单
│   └── marketplace.json             # Claude Code 插件市场清单
└── .cursor/
    └── rules/coding-agent.mdc       # Cursor 规则文件（alwaysApply: true）
```

---

## 规则亮点

1. **L1 / L2 / L3 任务复杂度路由**
   - **L1 轻量直做**：1~2 个文件、需求明确 → 直接编码并验证，禁止拉起重型流程。
   - **L2 专项增强**：连续修 2 次未果强制 `systematic-debugging`；高风险逻辑按需 `test-driven-development`；收尾前跑 `verification-before-completion`。
   - **L3 重型工程**：新建模块、跨层/跨端 ≥ 3 个文件、Schema/契约变更 → `brainstorming` → `writing-plans` → `executing-plans` / `subagent-driven-development` → `verification-before-completion`。
   - 4 个国产参考技能（`chinese-code-review`、`chinese-commit-conventions`、`chinese-documentation`、`chinese-git-workflow`）仅在显式点名时加载。
2. **修剪版 Karpathy 护栏**：编码前先查后改、简洁优先、精准修改（不改无关代码与注释）、目标驱动实测闭环。
3. **版本对齐红线（Java / Spring Boot / MyBatis-Plus / Maven / JS / Vue）**：
   - 动笔前必须核对 `pom.xml`、`application*.yml|properties`、`package.json`、`vite.config.*` / `vue.config.*` / `tsconfig.json`，严格禁止使用超出项目实际版本的语法或跨代 API；
   - Java `List` / 数组操作尽量使用 **Stream API**（按 JDK 版本选收集方式）及项目既有集合/数组工具类。

---

## 各工具安装方式

### 1. Antigravity（推荐全局插件安装）

**Windows (PowerShell)：**
```powershell
git clone https://github.com/Morepractice/coding-agent.git "$HOME\.gemini\config\plugins\coding-agent"
```

**macOS / Linux：**
```bash
git clone https://github.com/Morepractice/coding-agent.git ~/.gemini/config/plugins/coding-agent
```

安装后无需重启，Antigravity 会自动发现 `plugin.json`、`rules/AGENTS.md` 与 `skills/`，也可在 Customizations 页面一键启停。

> 若仅需单项目生效：将本仓库的 `AGENTS.md` 和 `skills/` 复制到项目根目录与 `.agents/skills/`。

---

### 2. Claude Code

**方式 A：插件市场安装（推荐）**
```text
/plugin marketplace add Morepractice/coding-agent
/plugin install coding-agent@coding-agent-marketplace
```

**方式 B：仅全局引入核心规则（`CLAUDE.md`）**
```bash
mkdir -p ~/.claude
curl -fsSL https://raw.githubusercontent.com/Morepractice/coding-agent/main/CLAUDE.md -o ~/.claude/CLAUDE.md
```

---

### 3. 通用 Skills CLI（Codex / OpenCode / Gemini CLI / Trae / Qoder 等）

安装 20 个按需技能：
```bash
npx skills add Morepractice/coding-agent
```

并按所用工具将 `AGENTS.md` 复制到对应全局/项目规则位置（例如 Codex：`~/.codex/AGENTS.md`；Gemini CLI：项目根目录 `GEMINI.md` 或 `AGENTS.md`）。

---

### 4. Cursor

将 `.cursor/rules/coding-agent.mdc` 复制到项目的 `.cursor/rules/` 目录（默认 `alwaysApply: true`）；如需配合工作流技能，可一并复制 `skills/` 目录或使用 `npx skills add Morepractice/coding-agent`。

---

## 上游致谢

- [`Morepractice/andrej-karpathy-skills`](https://github.com/Morepractice/andrej-karpathy-skills)（源自 `forrestchang/andrej-karpathy-skills`）
- [`Morepractice/superpowers-zh`](https://github.com/Morepractice/superpowers-zh)（源自 `jnMetaCode/superpowers-zh` / `obra/superpowers`）
