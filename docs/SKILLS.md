# Skills 目录与说明

> Claude Code Skills 是可复用的专业指令包，类似"斜杠命令 + 领域知识"的组合。  
> 通过安装 skill，Claude 能自动在相关场景下加载专业知识，无需你在每次对话中重复描述。

---

## 安装方式

### 从插件市场安装（推荐）

```bash
/plugin install <skill-name>
```

### 从 GitHub 手动安装

```bash
git clone https://github.com/<author>/<skill-repo> ~/.claude/skills/<skill-name>
```

### 验证安装

```bash
# 列出所有已安装的 skills
ls ~/.claude/skills/

# 在对话中使用
/<skill-name>
```

---

## 我的 Skill 清单

### 📄 办公文档

| Skill | 安装命令 | 功能 |
|-------|---------|------|
| **pptx** | `/plugin install pptx` | 创建、编辑、读取 PowerPoint 演示文稿。支持模板、布局、备注、评论 |
| **xlsx** | `/plugin install xlsx` | 创建、编辑、分析 Excel 电子表格。支持公式、图表、格式化、数据清洗 |
| **docx** | `/plugin install docx` | 创建、编辑 Word 文档。支持目录、页眉页脚、样式、图片插入 |

### 🛠️ 开发工具

| Skill | 安装命令 | 功能 |
|-------|---------|------|
| **ssh-remote-dev** | `/plugin install ssh-remote-dev` | 通过 SSH 远程开发，无需在远端安装任何 agent。透明地读写、编译、部署在远程设备上 |
| **old-code** | `/plugin install old-code` | 古法编程模式。强制执行复杂度分析、问题建模、执行流模拟。适用于高并发、底层系统、逆向工程 |
| **drawio** | `/plugin install drawio` | 创建和编辑 drawio 图表。支持流程图、架构图、ER 图、序列图、UML 类图，导出 PNG/SVG/PDF |

### 🎨 前端设计

| Skill | 安装命令 | 功能 |
|-------|---------|------|
| **web-design-engineer** | `/plugin install web-design-engineer` | 构建精美的前端 UI 原型：HTML/CSS/JavaScript/React 页面、仪表盘、动画、数据可视化 |

---

## 社区推荐 Skill

以下摘自 GitHub 高星仓库的常用 skill：

| Skill | 来源 | 用途 |
|-------|------|------|
| **commit-messages** | official | 约定式提交：从 git diff 生成规范化的 commit message |
| **code-review** | official | AI 代码审查：架构、质量、安全多维分析 |
| **security-audit** | community | 安全审计：扫描密钥泄露、依赖漏洞、配置风险 |
| **test-runner** | community | 测试工作流：运行测试、分析覆盖率、修复失败用例 |
| **debugging** | community | 调试方法论：系统化问题定位和修复 |
| **git-workflow** | community | Git 操作：分支管理、rebase、冲突解决 |
| **mcp-integration** | official | MCP 集成：连接外部服务和 API 作为 Claude 工具 |

```bash
# 安装社区推荐的 skill
/plugin install commit-messages
/plugin install code-review
/plugin install security-audit
```

---

## Skill 文件结构

如果你想自己编写 skill，规则如下：

```
~/.claude/skills/<skill-name>/
├── SKILL.md           # 必需：skill 定义和指令
├── templates.md       # 可选：参考模板
└── scripts/           # 可选：辅助脚本
```

`SKILL.md` 示例结构：

```markdown
---
name: my-skill
description: 一句话描述这个 skill 的用途
---

# Skill 名称

## 使用场景
在什么情况下调用这个 skill

## 执行步骤
1. 第一步
2. 第二步
3. 第三步

## 规则和约束
- 规则 1
- 规则 2
```
