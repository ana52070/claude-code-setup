# dive2pro/claude-code-setup

<div align="center">

![Claude Code](https://img.shields.io/badge/Claude%20Code-7837F2?style=for-the-badge) ![Windows](https://img.shields.io/badge/Windows-00A4EF?style=for-the-badge&logo=windows&logoColor=white) ![Shell](https://img.shields.io/badge/Shell-Bash%20%7C%20PowerShell-5391FE?style=for-the-badge&logo=gnubash)

**Windows 平台 Claude Code 完整配置方案 · 开箱即用**

[功能亮点](#-功能亮点) · [快速开始](#-快速开始) · [结构说明](#-结构说明) · [Skills](#-skills) · [MCP Servers](#-mcp-servers) · [自定义技巧](#-自定义技巧)

</div>

## 📖 这是什么

这是我的 **Claude Code 个人配置分享**。包含我日常使用的：

- **全局 CLAUDE.md** — 让 Claude 理解你的工作流
- **Hooks** — 自动化图片粘贴、安全门禁等生命周期脚本
- **Commands** — 可复用的斜杠命令（代码审查、提交、安全检查）
- **Skills** — 精选 skill 清单与推荐安装方式
- **MCP 配置** — 扩展 Claude 能力的工具链
- **项目模板** — 快速初始化新项目的 CLAUDE.md 模板

> 💡 **为什么用这套配置？** 我是 **Windows 开发者**，GitHub 上大多数 Claude Code 配置都是 macOS/Linux 专属。这个仓库为 Windows 环境做了特别优化，同时也兼容跨平台使用。

---

## ✨ 功能亮点

| 特性 | 说明 |
|------|------|
| 🖼️ **截图即用** | 快捷键截图后自动粘贴到剪贴板 → 自动保存 → Claude 直接分析 |
| 🔍 **智能搜索** | Tavily MCP 驱动，搜索结果优先走外部搜索引擎而非模型内置知识 |
| 📦 **多媒体理解** | MiMo MCP 实现图片/视频直接分析，无需额外操作 |
| 🛡️ **安全门禁** | hooks 自动化：防止泄露敏感文件、提交前自动检查 |
| 📋 **文档办公** | pptx / xlsx / docx skill 三件套，直接通过对话生成和编辑 Office 文档 |
| 🎨 **设计即代码** | drawio / web-design-engineer 一键输出图表和前端界面 |
| 🚀 **远程开发** | ssh-remote-dev + old-code 模式，轻松驾驭远程和底层开发 |

---

## 🚀 快速开始

### 前置要求

- 已安装 [Claude Code](https://docs.anthropic.com/en/docs/claude-code/overview)
- 已订阅 Claude Pro / Max 或使用 API

### 一键安装 (PowerShell - Windows)

```powershell
# 以管理员身份运行 PowerShell
iex ((New-Object System.Net.WebClient).DownloadString('https://raw.githubusercontent.com/dive2pro/claude-code-setup/main/setup.ps1'))
```

### 一键安装 (Bash - WSL / macOS / Linux)

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/dive2pro/claude-code-setup/main/setup.sh)"
```

### 手动安装

```bash
# 克隆仓库
git clone https://github.com/dive2pro/claude-code-setup.git ~/claude-code-setup

# 复制全局配置
cp ~/claude-code-setup/CLAUDE.md ~/.claude/CLAUDE.md

# 复制 hooks
cp -r ~/claude-code-setup/.claude/hooks/* ~/.claude/hooks/

# 复制 commands
cp -r ~/claude-code-setup/.claude/commands/* ~/.claude/commands/

# 合并 settings.json（注意不要覆盖你的 token/密钥）
# 手动合并 ~/claude-code-setup/.claude/settings.json 到 ~/.claude/settings.json
```

---

## 📂 结构说明

```
~/.claude/                        # Claude Code 配置目录
├── CLAUDE.md                     # ← 全局指令（本仓库的核心）
├── settings.json                 # 全局设置：hooks、权限、环境变量
├── hooks/
│   ├── save-clipboard-image.ps1  # 剪贴板图片自动保存
│   ├── block-secrets.sh          # 敏感文件访问拦截
│   └── quality-gate.sh           # 提交前质量检查
└── commands/
    ├── review.md                 # /review    代码审查
    ├── commit.md                 # /commit    智能提交
    └── security-check.md         # /security  安全检查
```

> ⚠️ **关于 settings.json**: 仓库提供的是**去敏模板**，需要你填入自己的 API token。`settings.json` 里的 `env` 字段和 MCP 配置中的密钥请自行替换。

---

## 🧠 Skills

我日常使用的 skill 清单，分为以下几类：

### 📄 办公文档
| Skill | 安装方式 | 用途 |
|-------|---------|------|
| **pptx** | `/plugin install pptx` | 创建/编辑 PowerPoint 演示文稿 |
| **xlsx** | `/plugin install xlsx` | 创建/编辑 Excel 电子表格 |
| **docx** | `/plugin install docx` | 创建/编辑 Word 文档 |

### 🛠️ 开发工具
| Skill | 安装方式 | 用途 |
|-------|---------|------|
| **ssh-remote-dev** | `/plugin install ssh-remote-dev` | 远程 SSH 开发——无需在远端安装任何 agent |
| **old-code** | `/plugin install old-code` | 古法编程模式——问题建模、复杂度分析 |
| **drawio** | `/plugin install drawio` | 绘制流程图、架构图、ER 图等 |

### 🎨 前端设计
| Skill | 安装方式 | 用途 |
|-------|---------|------|
| **web-design-engineer** | `/plugin install web-design-engineer` | 构建精美的前端 UI 原型和交互页面 |

> 所有 skill 均来自 **Claude Code 官方插件市场**，通过 `/plugin install <name>` 即可安装。详见 [docs/SKILLS.md](docs/SKILLS.md)。

---

## 🔌 MCP Servers

| MCP | 类型 | 用途 | 安装命令 |
|-----|------|------|---------|
| **mimo-mcp** | 🎯 多媒体 | 图片/视频理解分析 | `npx @mimo/mimo-mcp` |
| **tavily-mcp** | 🔍 搜索 | 网页搜索与内容提取 | `npx @tavily/tavily-mcp` |

### 安装 MCP 服务器

```bash
claude mcp add mimo-mcp -- npx -y @mimo/mimo-mcp
claude mcp add tavily -- npx -y @tavily/tavily-mcp
```

> 详细配置见 [docs/MCPS.md](docs/MCPS.md)，包含更多推荐 MCP 服务。

---

## 📋 推荐补充的 MCP & Skill

在调研了 GitHub 上大量高星仓库后，以下内容值得额外安装：

### 强烈推荐 MCP

```bash
# GitHub 集成 - 管理 Issue/PR/Code Review
claude mcp add github -- npx -y @modelcontextprotocol/server-github

# 实时文档查询 - 获取最新的库文档
claude mcp add context7 -- npx -y @anthropic-ai/context7-mcp

# 浏览器测试 - 自动化 UI 验证
claude mcp add playwright -- npx -y @anthropic-ai/playwright-mcp
```

### 社区高赞 Skill

```bash
# 约定式提交
/plugin install commit-messages

# 代码审查
/plugin install code-review

# 安全审计
/plugin install security-audit
```

---

## 💡 自定义技巧

详细技巧参见 [docs/TIPS.md](docs/TIPS.md)，内容包括：

- **Windows 环境适配** — PowerShell vs CMD vs WSL 的选择策略
- **代理/模型转发配置** — settings.json 的 env 字段妙用
- **Hook 编写指南** — PreToolUse / PostToolUse / Stop 等生命周期
- **多重 Claude 会话管理** — 同一台机器开多个 Claude 实例
- **剪贴板图片工作流** — 从截图到分析的全自动化

---

## 🤝 贡献

欢迎提 Issue 和 PR！如果你有更好的配置建议或发现了 Bug，直接开 issue 即可。

---

## 📜 许可

[MIT](LICENSE)

---

<div align="center">
<sub>Made with ❤️ by <a href="https://github.com/dive2pro">dive2pro</a> · Windows 10 · Claude Code · 2026</sub>
</div>
