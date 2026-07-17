# 使用技巧

---

## 🖼️ 截图即用工作流

本仓库最酷的特性，全自动化链路：

```
1. Win+Shift+S 截图
2. 截图自动存到剪贴板
   ↓  [UserPromptSubmit hook 触发]
3. save-clipboard-image.ps1 自动运行
4. 图片保存到 ~/.claude/paste-cache/
   ↓  [CLAUDE.md 规则指导]
5. Claude 调用 MiMo MCP 分析图片
6. 直接理解截图内容
```

**零操作**，截图 → 粘贴 ↔ Claude 自动分析。

---

## 🪟 Windows 特殊配置

### 终端推荐

- **Windows Terminal** + WSL，在 WSL 中运行 `claude`
- 或在 Windows Terminal 中直接运行 PowerShell 版 `claude`

### PATH 设置

```powershell
$env:Path += ";$env:USERPROFILE\AppData\Local\claude"
```

### 多会话

Windows Terminal 开分页，每个分页一个 `claude` 实例，互不干扰。

---

## ⚡ 使用技巧

### /clear 的正确姿势

- 每完成一个任务 → `/clear`
- 切换项目 → `/clear`
- 超过 30 轮对话 → `/clear`

### 禁用自动压缩

```json
{
  "autoCompact": false
}
```

手动 `/clear` 比让 AI 判断"什么不重要"更可靠。

### Hooks 生命周期

| 事件 | 时机 | 用途 |
|------|------|------|
| `PreToolUse` | 工具执行前 | 阻止访问敏感文件 |
| `PostToolUse` | 工具执行后 | 运行 linter |
| `Stop` | 响应完成 | 质量门禁 |
| `UserPromptSubmit` | 用户发送消息 | 处理剪贴板 |
| `SessionStart` | 新会话 | 初始化 |

### Hook 退出码

| 码 | 含义 |
|----|------|
| 0 | 通过 |
| 1 | 错误（仅显示） |
| 2 | **阻塞操作**（stderr 反馈给 Claude） |

---

## 🔄 代理配置

如果你使用第三方代理访问 Claude：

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

### 关键变量

- `ANTHROPIC_BASE_URL` — 代理地址
- `ANTHROPIC_AUTH_TOKEN` — 认证令牌
- `ANTHROPIC_DEFAULT_*_MODEL` — 各 tier 模型 ID

---

## ⚙️ mimo Skill 本地配置

如果你使用 `skills/mimo/`，需要修改 `executor.py` 中的 `SERVER_CONFIG`：

```python
SERVER_CONFIG = {
  "command": "你的\\mimo-mcp\\路径\\.venv\\Scripts\\mimo-mcp.exe",
  "env": {
    "MIMO_API_KEY": "你的API密钥"
  }
}
```

---

## 📋 配置优先级

```
项目本地 CLAUDE.local.md  ← 最高（你的私人笔记，gitignored）
项目共享 CLAUDE.md        ← 团队共享
全局 ~/.claude/CLAUDE.md  ← 最低（本仓库内容）
```

每个层级是**补充**关系，不是覆盖。
