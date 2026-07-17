# ana52070/claude-code-setup

<div align="center">

![Claude Code](https://img.shields.io/badge/Claude%20Code-7837F2?style=for-the-badge) ![Windows](https://img.shields.io/badge/Windows-00A4EF?style=for-the-badge&logo=windows&logoColor=white) ![Shell](https://img.shields.io/badge/Shell-Bash%20%7C%20PowerShell-5391FE?style=for-the-badge&logo=gnubash)

**Windows 平台 Claude Code 完整配置 · 包含实际 Skill 与 MCP 源文件**

[功能亮点](#-功能亮点) · [Skill 清单](#-skill-清单) · [MCP 配置](#-mcp-配置) · [快速开始](#-快速开始)

</div>

---

## 📖 这是什么

这是我的 **Claude Code 个人完整配置仓库**。与大多数只放文档链接的配置仓库不同，这里**直接包含所有实际使用的 Skill 源文件和 MCP 配置文件**，clone 下来就能用。

### 独特之处

| 特点 | 说明 |
|------|------|
| 🪟 **Windows 原生** | 专门为 Windows 环境优化，包含 PowerShell hooks |
| 🖼️ **截图自动分析** | Win+Shift+S 截图 → 自动保存 → MiMo AI 分析，全自动化 |
| 🛠️ **自创 Skills** | `ssh-remote-dev`、`old-code` 为本人编写 |
| 🔧 **魔改 MCP** | `mimo-mcp` 深度定制，包含自定义 executor |
| 📦 **开箱即用** | 所有源文件在此，无需到处下载 |

---

## ✨ Skill 清单

仓库 [`skills/`](skills/) 目录包含所有实际 Skill 源文件。

### 📄 办公文档三件套

| Skill | 说明 | 文件数 |
|-------|------|--------|
| [**pptx**](skills/pptx/) | PowerPoint 演示文稿创建/编辑，包含 python-pptx 脚本 | 59 |
| [**xlsx**](skills/xlsx/) | Excel 电子表格创建/编辑，包含 Office 底层操作 | 54 |
| [**docx**](skills/docx/) | Word 文档创建/编辑，支持审阅模式 | 61 |

### 🛠️ 自创 Skills

| Skill | 说明 | 文件 |
|-------|------|------|
| [**ssh-remote-dev**](skills/ssh-remote-dev/) | SSH 远程开发——无需在远端安装 agent，纯 SSH/rsync/scp 操作 | [SKILL.md](skills/ssh-remote-dev/SKILL.md) |
| [**old-code**](skills/old-code/) | 古法编程——问题建模、复杂度分析、执行流模拟 | [SKILL.md](skills/old-code/SKILL.md) |

### 🎨 设计与前端

| Skill | 说明 |
|-------|------|
| [**drawio**](skills/drawio/) | 流程图/架构图/ER 图创建，支持 Mermaid 和 XML |
| [**web-design-engineer**](skills/web-design-engineer/) | 前端 UI 原型设计，含 30+ 风格配方 |
| [**frontend-design**](skills/frontend-design/) | 前端设计指导 |

### 🔌 特殊的 mimo Skill（魔改）

这是我将 [MiMo MCP](https://github.com/nicerloop/mimo-mcp) 封装为 Skill 的版本：

```
skills/mimo/
├── SKILL.md          # Skill 定义，11 个工具接口
├── executor.py       # Python MCP 客户端，动态调用 MCP 工具
├── mcp-config.json   # MCP 服务配置（API Key 已脱敏）
└── package.json      # 依赖声明
```

核心机制：不预加载 MCP 工具的完整 schema 到上下文，而是通过 `executor.py` 动态调用，节省约 9% 的 token 开销。

### 其他 Skills

| Skill | 说明 | 来源 |
|-------|------|------|
| [computer-use](skills/computer-use/) | Claude 电脑操控 | Anthropic |
| [dogfood](skills/dogfood/) | 应用 QA 测试 | Anthropic |
| [skill-creator](skills/skill-creator/) | 创建/编辑/优化 Skill | Anthropic |
| [teach](skills/teach/) | 教学辅助 | Anthropic |
| [web-video-presentation](skills/web-video-presentation/) | Web 视频演示制作 | Anthropic |
| [algorithmic-art](skills/algorithmic-art/) | 算法艺术生成 | Anthropic |
| [yuanbao](skills/yuanbao/) | 腾讯元宝集成 | plugin |
| [rd-report-sync](skills/rd-report-sync/) | RD 日报同步 | plugin |

---

## 🔌 MCP 配置

仓库 [`mcp-configs/`](mcp-configs/) 包含实际使用的 MCP 配置。

### 当前 MCP

| MCP | 配置文件 | 说明 |
|-----|---------|------|
| **mimo-mcp** | [mcp-configs/mimo-mcp.json](mcp-configs/mimo-mcp.json) | MiMo 多模态 API 配置 |

### 推荐的补充 MCP

```bash
# GitHub 集成 - 管理 Issue/PR
claude mcp add github -- npx -y @modelcontextprotocol/server-github

# 实时文档查询
claude mcp add context7 -- npx -y @anthropic-ai/context7-mcp

# 网页搜索（替代 Tavily）
claude mcp add brave-search -- npx -y @anthropic-ai/brave-search-mcp

# 浏览器测试
claude mcp add playwright -- npx -y @anthropic-ai/playwright-mcp
```

---

## 🚀 快速开始

### 1. 克隆仓库

```bash
git clone https://github.com/ana52070/claude-code-setup.git ~/claude-code-setup
```

### 2. 安装配置

**Windows (PowerShell):**
```powershell
.\setup.ps1
```

**macOS / Linux / WSL (Bash):**
```bash
bash setup.sh
```

### 3. 手动安装（推荐，不覆盖已有配置）

```bash
# 安装 CLAUDE.md
cp ~/claude-code-setup/CLAUDE.md ~/.claude/CLAUDE.md

# 安装 hooks
cp -r ~/claude-code-setup/config/hooks/* ~/.claude/hooks/

# 安装 commands
cp -r ~/claude-code-setup/config/commands/* ~/.claude/commands/

# 复制 skill（用 ln -s 可以保持更新）
# 按需选择要安装的 skill
cp -r ~/claude-code-setup/skills/ssh-remote-dev ~/.claude/skills/
cp -r ~/claude-code-setup/skills/old-code ~/.claude/skills/
# ... 选择你需要的

# settings.json 模板（注意填入 API Key！）
cp ~/claude-code-setup/config/settings.json ~/.claude/settings.json
```

### 4. 编辑 settings.json

编辑 `~/.claude/settings.json`，填入你的 API Key：
- `MIMO_API_KEY` — MiMo API 密钥
- `TAVILY_API_KEY` — Tavily 搜索 API 密钥（如使用）
- `GITHUB_TOKEN` — GitHub Personal Access Token（如使用）

---

## 📂 仓库结构

```
claude-code-setup/
├── skills/                    # ← 实际 Skill 源文件
│   ├── pptx/                  #   59 个文件
│   ├── xlsx/                  #   54 个文件
│   ├── docx/                  #   61 个文件
│   ├── ssh-remote-dev/        #   自创（SSH 远程开发）
│   ├── old-code/              #   自创（古法编程）
│   ├── drawio/                #   图表绘制
│   ├── web-design-engineer/   #   前端 UI 设计
│   ├── mimo/                  #   魔改版 MiMo MCP 封装
│   ├── frontend-design/       #   设计指导
│   ├── computer-use/          #   电脑操控
│   ├── dogfood/               #   QA 测试
│   ├── skill-creator/         #   创建 Skill
│   ├── teach/                 #   教学辅助
│   ├── web-video-presentation/#   Web 视频演示
│   ├── algorithmic-art/       #   算法艺术
│   ├── yuanbao/               #   腾讯元宝
│   └── rd-report-sync/        #   RD 日报
│
├── mcp-configs/               # MCP 服务配置文件
│   └── mimo-mcp.json
│
├── config/                    # Claude Code 配置
│   ├── settings.json          # settings.json 模板
│   ├── hooks/
│   │   └── save-clipboard-image.ps1
│   └── commands/
│       ├── review.md
│       ├── commit.md
│       └── security-check.md
│
├── docs/                      # 文档
│   ├── SKILLS.md              # Skill 详细说明
│   ├── MCPS.md                # MCP 配置指南
│   └── TIPS.md                # 使用技巧
│
├── templates/                 # 项目 CLAUDE.md 模板
│   ├── project-react.md
│   ├── project-python.md
│   └── project-minimal.md
│
├── CLAUDE.md                  # 全局 CLAUDE.md
├── README.md                  # 本文件
├── setup.sh                   # Bash 安装脚本
├── setup.ps1                  # PowerShell 安装脚本
└── .gitignore
```

---

## 📜 许可

[MIT](LICENSE) — 本人自创的 Skill（ssh-remote-dev、old-code）采用 MIT 许可；  
官方 Skill 版权归原作者所有。

---

<div align="center">
<sub>由 <a href="https://github.com/ana52070">ana52070</a> 维护 · Windows 10 · Claude Code · 2026</sub>
</div>
