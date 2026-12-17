<p align="center">
  <img src="assets/architecture.svg" alt="五层结构，以写入权限为边界：agent 只追加带日期的经验案例，人类负责晋升为知识、流程与纪律" width="920">
</p>

# Agent Harness Playbook

[![CI](https://github.com/mozunking/aiagent-harness-engineering/actions/workflows/ci.yml/badge.svg)](https://github.com/mozunking/aiagent-harness-engineering/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Docs: CC BY 4.0](https://img.shields.io/badge/docs-CC_BY_4.0-blue.svg)](https://creativecommons.org/licenses/by/4.0/)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](CONTRIBUTING.md)

[English](README.md) | **简体中文**

**一套以纪律为先的 Agent Harness 方法：让 AI Agent 跨会话持续变好——不微调、不用向量数据库、不让它自己给自己打分。**

多数「Agent 记忆」项目回答的是*东西存在哪儿*；这套方法回答*什么能往哪儿挪、每一步需要什么证据*。

> 属于 harness-engineering 家族：`Agent = Model + Harness`。本仓库只覆盖「记忆与治理」这一层。哪些是借用、哪些是原创，见 [`ATTRIBUTION.md`](ATTRIBUTION.md)。

## 解决什么问题

Agent 周一很聪明，周二就像失忆：约定要重讲，错误要重教。

- **上下文堆得再多也没用**——检索优于硬塞（LongMemEval, arXiv:2410.10813）。
- **自动摘要把问题放大**——递归摘要最先丢掉的正是"试过但失败的路"。
- **自己给自己打分的 Agent 会撒谎**——让检查脚本能写自己的证据文件，绿灯就毫无意义（[失败图鉴](docs/03-failure-atlas.md) 有两个生产案例）。
- **规则只增不减**——"AGENTS.md 要短"只是建议，没人执行。

本仓库就是执行层：有明确的观点、硬的数字、每条规则背后都有一次带日期的失败案例。

## 核心模型：五层，一条写入边界

分层依据不是内容类型，而是**谁能写、事实怎么流动**。

| 层 | 回答什么 | 谁写 | 增长策略 |
|---|---|---|---|
| **Session** | 我现在在做什么 | Agent 自由写 | 用完即弃 |
| **Experience** | 发生了什么、坏了什么、代价多少 | Agent 只能追加，必须带日期 | 不设上限，但须被引用才能晋升 |
| **Knowledge** | 什么是真的（值、路径、版本） | **只能人写** | 被 superseded，绝不静默覆盖 |
| **Procedure** | 怎么再做一次 | **只能人写**，且必须真跑过两次 | 幂等、可重放 |
| **Discipline** | 什么绝不允许 | **只能人写** | 145 行硬预算，CI 强制 |

两条规则撑起整套设计：

1. **Agent 只能写 Experience，不能写 Knowledge / Procedure / Discipline。** 晋升必须由人拍板——这一条就消灭了大部分"幻觉记忆"。
2. **Discipline 有行数预算。** 超了按顺序处理：拆分 → 合并 → 退役被证伪的 → 删除（最后手段）。CI 超预算直接红。

<p align="center">
  <img src="assets/promotion-flow.svg" alt="晋升流程：捕获、分诊、晋升、执行检查、退役" width="920">
</p>

## 快速开始（15 分钟）

```bash
git clone https://github.com/mozunking/aiagent-harness-engineering.git
cd aiagent-harness-engineering
./scripts/init.sh ~/my-agent-workspace
```

然后跑检查：

```bash
./scripts/lint-discipline.sh  ~/my-agent-workspace   # 行数预算、结构、敏感模式
./scripts/check-promotion.sh  ~/my-agent-workspace   # 未分诊案例、无过期条件的事实
./scripts/check-staleness.sh  ~/my-agent-workspace   # 让 lastReviewed 真正生效
./scripts/trace-ledger.sh stress /tmp/ledger.md 20  # 锁自测
```

不需要 API key，不调用模型。全部是纯 shell——需要 LLM 才能跑的治理检查，最后一定没人跑。

### 每个脚本防什么

| 脚本 | 防的问题 |
|---|---|
| `init.sh` | 白纸恐惧症；目标目录非空时拒绝覆盖 |
| `lint-discipline.sh` | 规则无限膨胀；公网仓库混入密钥与本机路径 |
| `check-promotion.sh` | 案例从不分诊；事实永不过期 |
| `check-staleness.sh` | `lastReviewed` 写了没人看 |
| `trace-ledger.sh` | 读-改-写竞态造成任务编号重复 |

每个检查都做**双向测试**——干净目录必须绿、注入违规必须红——由 [`tests/smoke.sh`](tests/smoke.sh) 在 CI 里跑。没见过它红的检查不算检查。

## 这套方法哪里不同

1. **硬预算 + 规定的处理顺序**：拆分 → 合并 → 退役被证伪的 → 删除。
2. **检查不许引用自己的产出**：判据读到的证据如果是被测动作自己写的，判据无效。
3. **每个结论都带留痕编号**：编号在文件锁内分配，并与独立清单对账。
4. **把腐化当默认**：没人读的字段是装饰，没人查的规则是偏好；每个机制都有脚本在失效时报警（[熵与垃圾回收](docs/06-entropy-and-gc.md)）。

这些是治理特性，不是记忆特性。对比详见 [`docs/02-why-not-just-memory.md`](docs/02-why-not-just-memory.md)。

## 按这个顺序读

| # | 文档 | 什么时候读 |
|---|---|---|
| 01 | [领域地图](docs/01-landscape.md) | 动手前想先看已有方案 |
| 02 | [为什么不用现成记忆工具](docs/02-why-not-just-memory.md) | 在它和 mem0/Zep 之间选型 |
| 03 | [失败图鉴](docs/03-failure-atlas.md) | 想看每条规则背后的证据 |
| 04 | [晋升流程](docs/04-promotion-workflow.md) | 准备天天用起来 |
| 05 | [脱敏说明](docs/05-sanitization.md) | 要发布自己的版本 |
| 06 | [熵与垃圾回收](docs/06-entropy-and-gc.md) | 库已经跑了几个月 |
| — | [完整示例](examples/worked-example.md) | 喜欢看具体前后对比 |

## 适合谁

- 每天用 Agent 干真活，受够了反复重教。
- `CLAUDE.md` / `AGENTS.md` 已经悄悄长到 800 行。
- 用过自动记忆工具，发现它自信地回忆从未发生过的事。
- 需要审计轨迹，因为迟早有人问"它为什么这么做"。

**不适合**想要开箱即用向量库的人——那用 [mem0](https://github.com/mem0ai/mem0) 或 [Zep](https://github.com/getzep/graphiti)。这里是更上一层：你的 Agent 被允许相信什么。

## 来源与许可

来自一套自 2025 年起每天在单机上运行的真实系统：50 份经验、1,399 份知识、162 条流程、11 个专家包，以及一份被 CI 卡住不许变长的 145 行纪律文件。

案例都真实发生；姓名、组织、路径与业务细节已移除，见 [`docs/05-sanitization.md`](docs/05-sanitization.md)。

- **代码与模板：** MIT（见 [`LICENSE`](LICENSE)）
- **文档：** CC BY 4.0
- **借用观点：** 全部来源与许可在 [`ATTRIBUTION.md`](ATTRIBUTION.md) 列清

## 参与贡献

最有价值的贡献是**失败案例**：你因为某件事出错而加的规则，附上证据与代价。先读 [`CONTRIBUTING.md`](CONTRIBUTING.md)。我们不收更多规则——纪律层的增长被刻意设得很难。
