# Windows 使用技巧与经验

> 本仓库的配置最初是为 Windows 10 环境设计的，但也兼容 WSL、macOS 和 Linux。

---

## 🪟 Windows 专属配置

### PowerShell 还是 WSL？

| 场景 | 推荐方案 |
|------|---------|
| 日常开发（Node/Python/Go）| WSL + 在 WSL 中运行 `claude` |
| .NET / C# 开发 | Windows 原生 PowerShell |
| 前端开发 | WSL 或 Windows 均可 |
| 运维脚本 | PowerShell |
| 远程开发 | Windows 原生（SSH 客户端更成熟）|

### 设置 Claude Code 在 Windows 上的路径

```powershell
# Claude Code 通常安装在：
# C:\Users\<用户名>\AppData\Local\claude\

# 确保它在 PATH 中
$env:Path += ";$env:USERPROFILE\AppData\Local\claude"
```

### 终端推荐

- **Windows Terminal**（微软官方） — 完美支持 WSL + PowerShell + CMD 分页
- **我们建议**：在 Windows Terminal 中使用 WSL 运行 `claude` 获得最佳体验

---

## 🖼️ 截图即用工作流

这是本仓库最酷的特性之一，全自动化：

```
1. 按下 Win+Shift+S 截图
2. 截图自动保存到剪贴板
   ↓  [UserPromptSubmit hook 触发]
3. PowerShell 脚本 save-clipboard-image.ps1 自动运行
4. 图片保存到 ~/.claude/paste-cache/ 目录
   ↓  [CLAUDE.md 规则指导]
5. Claude 调用 MiMo MCP 分析图片
6. 直接理解截图内容并回应
```

**整个流程无需任何手动操作**，截图 → 粘贴到对话 → Claude 自动分析。

---

## 🔄 代理与模型转发

如果你在使用第三方 API 代理来访问 Claude，可以在 `settings.json` 中配置：

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "http://127.0.0.1:15721",
    "ANTHROPIC_AUTH_TOKEN": "PROXY_MANAGED",
    "ANTHROPIC_DEFAULT_HAIKU_MODEL": "claude-haiku-4-5",
    "ANTHROPIC_DEFAULT_OPUS_MODEL": "claude-opus-4-8",
    "ANTHROPIC_DEFAULT_SONNET_MODEL": "claude-sonnet-4-6"
  }
}
```

**关键变量说明：**
- `ANTHROPIC_BASE_URL` — 代理地址
- `ANTHROPIC_AUTH_TOKEN` — 认证令牌
- `ANTHROPIC_DEFAULT_*_MODEL` — 各 tier 对应的模型 ID

> 这是需要**自己填密钥**的部分，仓库提供的 `settings.json` 是去敏模板。

---

## 🎯 Hook 生命周期指南

Hooks 是 Claude Code 的生命周期脚本，在特定事件触发时自动执行。

### 可用事件

| 事件 | 触发时机 | 典型用途 |
|------|---------|---------|
| `PreToolUse` | 任何工具执行前 | 阻止访问敏感文件、检查参数合法性 |
| `PostToolUse` | 工具执行完成后 | 运行 linter/formatter、自动编译检查 |
| `Stop` | Claude 完成一轮响应 | 质量门禁、运行测试、生成摘要 |
| `UserPromptSubmit` | 用户发送消息时 | 预处理用户输入、处理剪贴板内容 |
| `SessionStart` | 新会话开始 | 加载上下文、初始化环境 |

### Hook 的退出码语义

| 退出码 | 含义 |
|--------|------|
| `0` | 通过，继续执行 |
| `1` | 错误（仅显示给用户，不阻塞操作） |
| `2` | **阻塞操作**（将 stderr 反馈给 Claude，操作被取消） |

### 配置示例

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Read|Edit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "bash ~/.claude/hooks/block-secrets.sh",
            "timeout": 5000
          }
        ]
      }
    ],
    "Stop": [
      {
        "matcher": "*",
        "hooks": [
          {
            "type": "command",
            "command": "bash ~/.claude/hooks/quality-gate.sh",
            "timeout": 10000
          }
        ]
      }
    ]
  }
}
```

---

## 💡 更多技巧

### 1. 避免配置被覆盖

Claude Code 配置有三层，优先级从高到低：
1. **项目本地** (`./CLAUDE.local.md`) — 你私人的项目笔记，gitignored
2. **项目共享** (`./CLAUDE.md`) — 团队共享的项目约定，提交到 git
3. **全局用户** (`~/.claude/CLAUDE.md`) — 你的个人偏好

如果项目中有 `CLAUDE.md`，它会**补充而非覆盖**全局配置。

### 2. 多个 Claude 会话同时运行

在 Windows Terminal 中新建分页，每个分页运行一个 `claude` 实例。  
Claude Code 支持在同一台机器上多开会话，互不干扰。

### 3. /clear 的正确使用姿势

- 每完成一个独立任务 → `/clear` 刷新上下文
- 切换项目或技术栈 → `/clear`
- 对话超过 30 轮 → `/clear` 避免上下文碎片化

### 4. 禁用自动压缩（推荐）

```json
{
  "autoCompact": false
}
```

自动压缩会移除你认为"不重要"的上下文，但 Claude 的判断不一定准确。  
建议手动 `/clear` 管理上下文。

### 5. 首次安装后快速配置

```powershell
# 1. 创建 MCP 服务需要的 API key
$env:TAVILY_API_KEY = "your-tavily-key"
$env:OPENAI_API_KEY = "your-openai-key"  # 如果用到

# 2. 安装 MCP 服务器
claude mcp add tavily -- npx -y @tavily/tavily-mcp

# 3. 验证安装
claude mcp list
claude mcp status tavily

# 4. 启动 Claude
claude
```
