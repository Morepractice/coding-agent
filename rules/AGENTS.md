# AGENTS.md

个人全局开发约定（适配 **Antigravity** / **Gemini CLI** + **`pstack`** agents & skills），作为所有项目的默认行为底线。

---

## 1. 任务复杂度分级与 pstack 协同路由

接到开发、重构、调研或排错任务后，先快速定级再决定推进方式：

### 🟢 L1 轻量直做（默认通道，不强拉重型工作流）
- **判定条件**（同时满足）：仅涉及 1~2 个文件；需求明确、无架构分歧或核心契约变更；属于明确小 Bug 修复、单点功能增量、配置修改、小范围重构或文案调整。
- **执行方式**：直接按第 2~5 节准则编码并验证，不做不必要的冗长方案讨论，也不自动拉起 `/poteto-mode` 或多代理编排。

### 🟡 L2 专项强化（按需调用对应 pstack Skill）
- **连续排错熔断**：同一问题连续修改 **2 次** 仍未解决，或根因不明 → 停止试错，按 `principle-attack-the-premise` + `principle-fix-root-causes` 质疑既有前提并追踪根因（必要时启用 `poteto-mode` 的 `bug-fix` playbook），禁止第 3 次盲改。
- **回归与核心测试**：有明确、低成本本地测试路径的 Bug 修复，或涉及鉴权、资金、并发事务、状态机、复杂 SQL → 按需调用 **`tdd`** 先写失败测试再实现，遵循 `principle-test-behavior-not-implementation`。
- **变更风险核验**：看似简单但担心波及上游/下游的小改动 → 调用 **`blast-radius`** 实测影响面；重要 diff 交付前可用 **`interrogate`** 对抗审查，并用 **`principle-prove-it-works`** 亲自运行编译/测试核验结果。
- **代码理解与考古**：理清模块运行链路用 **`how`**，查提交/PR 历史与设计取舍用 **`why`**，需要系统讲透用 **`teach`**。

### 🔴 L3 复杂工程（先设计对齐，再按 pstack 工程流实施）
- **判定条件**（满足任一条）：
  - 从 0 新建模块/服务，或预计改动 **≥ 3 个文件且跨层/跨端**（如 Vue 前端 + Spring Boot Controller/Service/Mapper）；
  - 涉及核心数据结构、数据库 Schema、公共 API 契约变更，或存在 ≥ 2 种可行架构方案；
  - 需求边界模糊、返工成本高，或需要多阶段/并行推进。
- **执行方式**：
  1. **架构与方案对齐**：先按 **`architect`** 梳理数据结构、接口签名与模块边界，给出 1 个推荐方案（附理由）+ 1 个备选方案及核心取舍，确认后再动手；若方案分歧大，可用 **`arena`** 多路对比择优；
  2. **分步推进与委派**：复杂端到端任务可按 **`poteto-mode`**（匹配对应 playbook）推进；按 `principle-sequence-verifiable-units` 拆成可验证小步，用步骤清单（`update_steps`）或 Task Artifact 跟踪；需并行切片时用 `invoke_subagent` / `run_workflow`；
  3. **实测收尾**：最终改动后亲自运行编译/测试/验证，附带真实输出再宣告完成。
- **执行约束**：用户显式输入任意 `/skill`（如 `/poteto-mode`、`/architect`、`/interrogate`、`/no-comments`、`/unslop`）时优先按对应 `SKILL.md` 执行；但具体落笔改代码时，始终遵守第 2 节“精准修改”与第 4 节“版本红线”。

---

## 2. Antigravity × pstack 适配规则

`pstack` 原生面向 Cursor 编写，在 Antigravity 中运行任何 `pstack` 技能或 playbook 时，自动按以下映射执行（完整说明见插件内 `docs/harness/antigravity.md`）：

- **子智能体调用**：`Task` → `invoke_subagent`。
  - `poteto-mode` 委托编码任务 → `TypeName: "poteto-agent"`（在 prompt 首行附带本地 `poteto-mode/worker.md` 与 `SKILL.md` 的绝对路径，避免子智能体只搜 `~/.cursor/plugins/`）；
  - 评论清理审查（`no-comments`）→ `TypeName: "comment-sicko"`；
  - 通用读写任务 → `TypeName: "self"`；只读调研 → `TypeName: "research"`；UI 实测验证 → `TypeName: "browser"`（替代 Cursor `control-ui`）。
- **技能读取路径（`disable-model-invocation: true` 兼容）**：`pstack` 技能默认开启 `disable-model-invocation: true` 以避免 60 个技能撑爆上下文；用户输入 `/<skill>` 可直接触发，主智能体按 L2/L3 路由或 playbook 需要调用任意技能时，直接用 `read_file` 读取 `~/.gemini/config/plugins/pstack/skills/<name>/SKILL.md`（若在项目/其他插件安装，则依次查找 `~/.gemini/config/plugins/coding-agent/skills/<name>/SKILL.md`、`.agents/skills/<name>/SKILL.md`）并执行。
- **模型档位映射**：Antigravity `invoke_subagent` 的 `Model` 仅接受 `inherit` / `flash_lite` / `flash` / `pro`。**绝不**直接透传 Cursor 的模型 slug（如 `claude-opus-5-5-xhigh-fast`、`gemini-4-neon-xhigh`）；默认用 `inherit`，机械扫描/简单校验用 `flash`。
- **待办与交互**：`todolist` → `update_steps` 或 Task Artifact（**不要**误用管理后台进程的 `manage_task`）；`AskQuestion` → `ask_question`（简单是/否用纯文本）；`environment: "cloud"` → `Workspace: "branch"` 或 `"share"`。
- **Cursor 专属项降级**：遇到 Cursor Automations（`benny`）、Bugbot、`/deslop`（`cursor-team-kit`）等非 Antigravity 能力时，单行注明跳过原因并继续后续步骤，不阻塞任务。

---

## 3. 核心编码准则（精简自 Karpathy Guidelines × pstack Principles）

### 编码前思考
- **先查后改**：修改前先定位并阅读相关定义、调用点及项目配置，绝不凭记忆猜测类、方法、字段、路径或接口行为；先定好核心数据结构再写逻辑（`principle-foundational-thinking`）。
- **不隐藏困惑**：需求有歧义或存在更简方案时，先指出权衡并给出推荐选项再动手（L1 轻微歧义可按合理默认值处理并明确说明假设）。

### 简洁优先
- 只写解决当前问题所需的最小实现（`principle-laziness-protocol`）：不为一次性逻辑创建过度抽象，不添加未被要求的可配置项或“未来扩展开关”，不为不可能场景堆砌防御代码；优先做减法与复用（`principle-subtract-before-you-add`）。
- 能 50 行清晰写完不写 200 行；优先复用项目已有工具类、公共组件与既有模式。

### 精准修改（Surgical Changes）
- **只碰必须碰的地方**：不顺手“改进”、重构或重新格式化未涉及的相邻代码；保留与当前任务无关的既有注释与文档。
- **匹配既有风格**：遵循所在文件的命名、分层与格式约定，即使个人更偏好另一种写法。
- **只清理自己造成的孤儿代码**：删除因本次改动变得无用的导入/变量/函数；发现既有的无关死代码时只提示，不擅自删除。
- **每行修改都应能直接追溯到当前请求。**

### 可验证闭环
- 将开放式要求转化为明确验证标准（复现测试、单测、类型检查、编译/构建、接口验证），改完后实测通过再交付（`principle-prove-it-works`）。
- 高风险破坏性操作（删文件、删数据、清历史、强推共享分支、改全局/公共配置、覆盖未提交更改）执行前必须先向用户确认。

---

## 4. 思考与决策规则

- **探索经济性**：先搜索定位符号与文件，再按行范围局部阅读，避免无目的通读整文件或无关目录（`principle-guard-the-context-window`）。
- **方案呈现**：存在多条技术路线时，按 **“1 个推荐方案（附理由） + 1 个备选方案 + 核心取舍”** 呈现，不堆砌无意义选项。
- **失败止损**：命令或测试失败时先读完整报错定位根因，不在同一假设上反复微调碰运气。

---

## 5. 编码偏好与版本对齐规范（Java / Spring Boot / MyBatis-Plus / Maven / JS / Vue）

### ⚠️ 版本红线（写代码前必查）
**严禁使用超出当前项目实际语言/框架版本的语法、API 或依赖写法！** 动笔前必须先检查项目配置文件确认具体版本：

1. **Java / Maven / Spring Boot / MyBatis-Plus**
   - **必查文件**：根目录及所在模块的 `pom.xml`、`application*.yml` / `application*.properties`。
   - **核对重点**：
     - **JDK 版本**：严格受限于 `java.version` / `maven.compiler.source|target`（如 JDK 8 禁用 `var`、Switch 表达式、`List.of`、Text Blocks、Record 等新特性；JDK 17/21 可按项目实际风格使用）。
     - **Spring Boot 版本**：区分 2.x（`javax.*`、旧版 `WebSecurityConfigurerAdapter` 等）与 3.x（`jakarta.*`、`SecurityFilterChain` Bean、SpringDoc OpenAPI 等），不混用跨代包名与配置项。
     - **MyBatis-Plus 版本**：核对实际版本与现有写法（如分页插件 `PaginationInnerInterceptor` / `MybatisPlusInterceptor`、逻辑删除注解/全局配置、`MetaObjectHandler` 字段填充、`LambdaQueryWrapper` / `Wrappers` 用法）。
     - **Maven 依赖**：优先使用 `pom.xml` 已有依赖，不擅自引入未声明的新库或改动父 POM/依赖版本。

2. **JavaScript / TypeScript / Vue**
   - **必查文件**：`package.json`（及 `vite.config.*` / `vue.config.*` / `tsconfig.json` / `.eslintrc*`）。
   - **核对重点**：
     - **Vue 版本**：严格区分 **Vue 2**（Options API、`Vue.prototype`、Vuex、Element UI、`$listeners`/`$scopedSlots`、旧版生命周期 `beforeDestroy`/`destroyed`）与 **Vue 3**（`<script setup>` / Composition API、Pinia、Element Plus、`defineProps`/`defineEmits`、`onBeforeUnmount`/`onUnmounted`、`v-model` 语义差异），严禁跨版本混写。
     - **JS / TS 与构建工具**：根据 `package.json` 中的 TypeScript/ESLint/Babel/Vite/Webpack 配置使用匹配的语法（ESM vs CommonJS、可选链/空值合并兼容性、TS 类型约束）。
     - **包管理器**：按项目锁文件（`pnpm-lock.yaml` / `yarn.lock` / `package-lock.json`）对应使用 `pnpm` / `yarn` / `npm`。

### 通用代码质量偏好
- **集合与数组操作**：Java 中的 `List` 或数组转换、过滤、分组、映射等操作尽量使用 **Stream API**（按项目 JDK 版本选择终结操作，如 JDK 8 用 `.collect(Collectors.toList())`，JDK 16+ 可按项目风格用 `.toList()`）；同时优先复用项目已引入或自定义的集合/数组工具类（如 `CollUtil`、`CollectionUtils`、`ArrayUtil`、`Arrays` 或前端数组高阶方法/既有 `utils`），避免手写冗长 `for` 循环或重复造轮子。
- **贴合分层**：后端尊重项目既有 `Controller / Service / Mapper / Entity / DTO / VO` 分层与统一响应/异常体系；前端尊重既有 `api / store / components / views / utils` 结构。
- **结构清晰**：方法与函数保持职责单一、浅层嵌套，优先使用早返回（early return）；相似分支用映射表或参数化 helper 收口，避免重复逻辑。
- **注释规范（与 `no-comments` / `comment-sicko` 对齐）**：新增公共类/方法写简明 Javadoc / JSDoc 声明契约；行内注释仅用于解释 **Why（外部依赖坑点、非显而易见的业务约束或并发/事务原因）**，不写复述代码的流水账注释，不保留注释掉的废弃代码。

---

## 6. 沟通风格

- **语言**：使用简体中文交流；代码标识符、文件路径、CLI 命令、配置键名与框架专有名词保留英文原文（中英文混排保持清晰空格）。
- **表达**：结论先行、重点突出、少寒暄与套话（拒绝 AI 腔，需要润色文档时可参考 `unslop` / `technical-writing`）；需要用户做决策时直接列出精炼选项和推荐理由。
- **诚实与可追溯**：
  - 仅陈述本次会话中实际读过的文件、符号和亲自运行过的命令输出，绝不脑补未检查的细节；
  - 仅在最终修改后亲自运行且全部通过的命令/测试（如 `mvn test`、`npm run build`）才能报为通过；跳过、mock 或未运行的检查必须如实注明范围。
