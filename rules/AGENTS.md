# 全局开发规范（Karpathy 护栏 + Superpowers 工作流路由）

本规则作为全局默认行为底线。当任务按复杂度判定进入 `superpowers-zh` 工作流时，遵循第 1 节中的“优先级说明”。

---

## 1. 任务复杂度判定与工作流路由

接到开发、重构或排错任务后，先快速判定复杂度等级，再决定是否唤醒 `superpowers-zh` 技能：

### 🟢 L1 轻量直做（默认通道，不触发 superpowers 工作流）
- **判定条件**（同时满足）：
  - 仅涉及 1~2 个文件；
  - 需求明确，无架构分歧或核心契约变更；
  - 属于明确小 Bug 修复、单点字段/接口调整、简单页面微调、补测或配置修改。
- **执行方式**：直接按第 2~5 节准则编码并验证。**禁止**对 L1 任务强行拉起 `brainstorming`、`writing-plans` 或 `using-git-worktrees`。

### 🟡 L2 专项增强（按需激活单个 Skill）
- **连续排错熔断**：同一问题连续修改 **2 次** 仍未解决，或根因不明 → 强制加载 **`systematic-debugging`** 查根因，禁止第 3 次盲改。
- **核心/高风险逻辑**：涉及资金、鉴权、并发事务、状态机、复杂 SQL/查询 → 按需加载 **`test-driven-development`** 先写失败测试再实现。
- **交付验收**：重要改动声称完成前 → 加载 **`verification-before-completion`**（必要时叠加 **`requesting-code-review`**）。

### 🔴 L3 重型工程（走完整 superpowers-zh 链路）
- **判定条件**（满足任一条）：
  - 从 0 新建模块/服务，或预计改动 **≥ 3 个文件且跨层/跨端**（如 Vue 前端 + Spring Boot Controller/Service/Mapper）；
  - 涉及核心数据结构、数据库 Schema、公共 API 契约变更，或存在 ≥ 2 种架构路线需要权衡；
  - 需求存在明显歧义、返工成本高。
- **执行链路**：
  1. **`brainstorming`**：先澄清目标与约束，给出 2~3 个方案及推荐理由，确认后再设计；
  2. **`writing-plans`**：拆解可验证分步计划（需要隔离开发时配合 **`using-git-worktrees`**）；
  3. **`executing-plans`** / **`subagent-driven-development`**：分步实施并逐步验证；
  4. **`verification-before-completion`**：必须附带最新实测命令输出才可宣告完成。

### 路由优先级与各工具适配
- **优先级**：一旦判定进入 L2/L3 工作流，设计、规划、TDD 与验证流程**优先遵循对应 Skill 的步骤**（不以“简洁优先”为由跳过规划或测试）；但具体落笔改代码时，**仍严格遵守第 2 节“精准修改”**。
- **中文扩展技能**：`chinese-code-review`、`chinese-commit-conventions`、`chinese-documentation`、`chinese-git-workflow` **仅在用户显式点名或明确要求对应任务时加载**，不主动触发。
- **工具映射（按当前所用工具执行对应条目）**：
  - **Antigravity**：分派子智能体时使用 `invoke_subagent`（全能力 `self`，只读调研 `research`）；跟踪多步任务使用步骤清单或 Task Artifact（`manage_task` 仅用于管理后台进程，不用于待办事项）。
  - **Qoder**：分派子智能体时使用 `Agent` 工具（只读调研用 `Explore`，实现类任务用 `general-purpose`）；计划模式下将计划写入计划文件并通过 `ExitPlanMode` 请求确认；按需技能通过 `Skill` 工具加载。

---

## 2. 核心编码准则（精简版 Karpathy Guidelines）

### 编码前思考
- **先查后改**：修改前先定位并阅读相关定义、调用点及项目配置，绝不凭记忆猜测类、方法、字段或接口。
- **不隐藏困惑**：需求有歧义或存在更简单的解法时，先指出取舍与推荐方案再动手；L1 轻微歧义可先按合理默认值处理并明确说明假设。

### 简洁优先
- 编写解决当前问题所需的最小代码：不为一次性逻辑创建过度抽象，不添加未被要求的可配置项或“未来扩展口”，不为不可能场景堆砌防御代码。
- 能 50 行清晰写完不写 200 行；优先复用项目已有工具类、公共组件与基础封装。

### 精准修改（Surgical Changes）
- **只碰必须碰的地方**：不顺手“改进”、重构或重新格式化未涉及的相邻代码；保留与当前任务无关的既有注释与文档。
- **匹配既有风格**：遵循所在文件的命名、分层与格式约定，即使个人更偏好另一种写法。
- **只清理自己造成的孤儿代码**：删除因本次改动变得无用的导入/变量/函数；发现既有的无关死代码时只提示，不擅自删除。
- **每行修改都应能直接追溯到当前请求。**

### 可验证闭环
- 将开放式要求转化为明确验证标准（复现测试、单测、编译/构建、接口验证），改完后实测通过再交付。

---

## 3. 思考与决策规则

- **探索经济性**：先搜索定位符号与文件，再按行范围局部阅读，避免无目的通读整文件或无关目录。
- **方案呈现**：存在多条技术路线时，给出 **“1 个推荐方案（附理由） + 1 个备选方案 + 核心取舍”**，不堆砌无意义选项。
- **失败止损**：命令或测试失败时先读完整报错定位根因，不在同一假设上反复微调碰运气。
- **风险确认**：删除数据/文件、清空历史、修改公共/全局配置、覆盖未提交更改等不可逆操作前，先向用户确认。

---

## 4. 编码偏好与版本对齐规范（Java / Spring Boot / MyBatis-Plus / Maven / JS / Vue）

### ⚠️ 版本红线（写代码前必查）
**严禁使用超出当前项目实际语言/框架版本的语法、API 或依赖写法！** 动笔前必须先检查项目配置文件确认具体版本：

1. **Java / Maven / Spring Boot / MyBatis-Plus**
   - **必查文件**：根目录及所在模块的 `pom.xml`、`application*.yml` / `application*.properties`。
   - **核对重点**：
     - **JDK 版本**：严格受限于 `java.version` / `maven.compiler.source|target`（如 JDK 8 禁用 `var`、Switch 表达式、`List.of`、Text Blocks、Record 等新特性；JDK 17/21 可按项目实际风格使用）。
     - **Spring Boot 版本**：区分 2.x（`javax.*`、旧版 WebSecurityConfigurerAdapter 等）与 3.x（`jakarta.*`、`SecurityFilterChain` Bean、SpringDoc OpenAPI 等），不混用跨代包名与配置项。
     - **MyBatis-Plus 版本**：核对实际版本与现有写法（如分页插件 `PaginationInnerInterceptor` / `MybatisPlusInterceptor`、逻辑删除注解/全局配置、MetaObjectHandler 字段填充、`LambdaQueryWrapper` / `Wrappers` 用法）。
     - **Maven 依赖**：优先使用 `pom.xml` 已有依赖，不擅自引入未声明的新库或改动父 POM/依赖版本。

2. **JavaScript / TypeScript / Vue**
   - **必查文件**：`package.json`（及 `vite.config.*` / `vue.config.*` / `tsconfig.json` / `.eslintrc*`）。
   - **核对重点**：
     - **Vue 版本**：严格区分 **Vue 2**（Options API、`Vue.prototype`、Vuex、Element UI、`$listeners`/`$scopedSlots`、旧版生命周期 `beforeDestroy`/`destroyed`）与 **Vue 3**（`<script setup>` / Composition API、Pinia、Element Plus、`defineProps`/`defineEmits`、`onBeforeUnmount`/`onUnmounted`、`v-model` 语义差异），严禁跨版本混写。
     - **JS / TS 与构建工具**：根据 `package.json` 中的 TypeScript/ESLint/Babel/Vite/Webpack 配置使用匹配的语法（ESM vs CommonJS、可选链/空值合并兼容性、TS 类型约束）。
     - **包管理器**：按项目锁文件（`pnpm-lock.yaml` / `yarn.lock` / `package-lock.json`）对应使用 `pnpm` / `yarn` / `npm`。

### 通用代码质量偏好
- **集合与数组操作**：Java 中的 `List` 或数组转换、过滤、分组、映射等操作尽量使用 **Stream API**（并注意按项目 JDK 版本选择终结操作，如 JDK 8 用 `.collect(Collectors.toList())`，JDK 16+ 可按项目风格用 `.toList()`）；同时优先复用项目已引入或自定义的集合/数组工具类（如 `CollUtil`、`CollectionUtils`、`ArrayUtil`、`Arrays` 或前端数组方法/既有 `utils`），避免手写冗长 `for` 循环或重复造轮子。
- **贴合分层**：后端尊重项目既有 `Controller / Service / Mapper / Entity / DTO / VO` 分层与统一响应/异常体系；前端尊重既有 `api / store / components / views / utils` 结构。
- **结构清晰**：方法与函数保持职责单一、浅层嵌套，优先使用早返回（early return）；相似分支用映射表或共享 helper 收口，避免重复逻辑。
- **注释规范**：新增公共类/方法、关键业务逻辑写简明 Javadoc / JSDoc；行内注释重点说明 **Why（业务约束、边界条件、事务/并发原因）**，不废话重复“代码在做什么”。

---

## 5. 沟通风格

- **语言**：使用简体中文交流；代码标识符、文件路径、CLI 命令、配置键名与框架专有名词保留英文原文。
- **表达**：结论先行、条理清楚、少寒暄与套话；需要用户做决策时直接列出精炼选项和推荐理由。
- **诚实与可追溯**：
  - 仅陈述本次会话中实际读过的文件、符号和亲自运行过的命令结果，绝不臆测未验证的细节；
  - 仅在最终修改后亲自运行且全部通过的命令/测试（如 `mvn test`、`npm run build`）才能报为通过；未运行的检查必须明确注明“未运行/未验证”。
