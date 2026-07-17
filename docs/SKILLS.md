# Skills 详细说明

> 本仓库 [`skills/`](../skills/) 包含所有实际 Skill 源文件。  
> 安装时直接复制对应目录到 `~/.claude/skills/` 即可。

---

## 📄 办公文档

### pptx

PowerPoint 演示文稿创建和编辑 Skill。包含：

- **SKILL.md** — 核心指令，定义 PPT 创建流程
- **editing.md** — 编辑现有 PPT 的操作指南
- **pptxgenjs.md** — pptxgenjs 库使用参考
- **scripts/** — Python 脚本工具：
  - `add_slide.py` — 添加幻灯片
  - `clean.py` — 清理 PPT 文件
  - `thumbnail.py` — 生成缩略图
  - `office/` — Office 底层操作（pack/unpack/validate/redlining）

**安装：** `cp -r skills/pptx ~/.claude/skills/`

### xlsx

Excel 电子表格创建和编辑 Skill。包含 Office 底层打包、schema 验证等脚本。

### docx

Word 文档创建和编辑 Skill。包含审阅模式处理（accept_changes.py）、评论管理（comment.py）等。

---

## 🛠️ 自创 Skills

### ssh-remote-dev

**作者：** ana52070  
**类型：** 自创  
**层级架构：**

```
Capability Layer  (自然语言 → 开发操作)
    ↓
Primitive Layer  (6 个原子操作)
    ↓
Transport Layer  (ssh / rsync / scp)
    ↓
Security Layer   (黑名单 / 备份 / 路径白名单)
```

支持 4 层安全检查 + 6 种设备类型适配（generic-linux / embedded-busybox / minimal-iot）。

### old-code

**作者：** ana52070  
**类型：** 自创  

古法编程模式，在 AI 开发中强制执行：
- 问题建模与白盒分析
- 复杂度分析与架构控制
- 原理反问模式 / 代码临摹模式
- 防止认知空心化

---

## 🎨 设计与前端

### drawio

流程图/架构图/ER 图/序列图/UML 创建。两种创作模式：
- **Mermaid**（推荐，自动布局）
- **draw.io XML**（精确控制）

### web-design-engineer

前端 UI 设计 Skill，含 30+ 风格配方：
- Apple HIG、Linear、Bloomberg、Balenciaga
- 极简主义、包豪斯、新丑风等
- 设计批评指南、高级模式参考

---

## 🔌 mimo Skill（魔改版）

将 MiMo MCP 封装为 Skill，实现**上下文高效**的 MCP 调用：

### 设计原理

传统 MCP 方式会在启动时将所有工具定义加载到上下文（~5500 tokens），而本 Skill 只在需要时才加载：

| 场景 | MCP 预加载 | Skill 动态调用 |
|------|-----------|---------------|
| 空闲 | 5500 tokens | ~100 tokens |
| 使用中 | 5500 tokens | ~5k tokens |
| 执行 | 5500 tokens | 0 tokens |

### 可用工具

| 工具 | 功能 |
|------|------|
| `mimo.chat` | 多模态对话（OpenAI 兼容格式） |
| `mimo.image_understand` | 图像理解（url/path/base64） |
| `mimo.video_understand` | 视频理解（URL/平台链接/本地路径/DataURL） |
| `mimo.tts` | 文本合成语音（12+ 音色 + 导演模式） |
| `mimo.voice_clone_create` | 音色克隆 |
| `mimo.voice_design_create` | 文本描述生成自定义音色 |
| `mimo.voice_list` | 列出本地音色库 |
| `mimo.voice_delete` | 删除音色 |
| `mimo.asr` | 语音转写 |
| `mimo.health` | 健康检查 |
| `mimo.usage` | 用量查询 |

### 文件

| 文件 | 说明 |
|------|------|
| `SKILL.md` | Skill 定义与工具接口说明 |
| `executor.py` | Python MCP 客户端，负责动态调用 |
| `mcp-config.json` | MCP 服务配置 |
| `package.json` | 依赖声明 |

**注意：** `executor.py` 中硬编码了 MCP 服务的本地路径，clone 后需要根据你的环境修改。

---

## 安装方式

### 1. 选择性安装

```bash
# 只安装你需要的 skill
cp -r skills/ssh-remote-dev ~/.claude/skills/
cp -r skills/old-code ~/.claude/skills/
cp -r skills/drawio ~/.claude/skills/
```

### 2. 符号链接（推荐，方便后续 git pull 更新）

```bash
ln -s "$(pwd)/skills/ssh-remote-dev" ~/.claude/skills/ssh-remote-dev
ln -s "$(pwd)/skills/old-code" ~/.claude/skills/old-code
```

### 3. 使用安装脚本

```bash
# Windows
.\setup.ps1

# Bash
bash setup.sh
```
