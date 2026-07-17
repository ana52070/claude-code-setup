# MCP 配置指南

> MCP（Model Context Protocol）是 Claude Code 连接外部工具的开放协议。

---

## 当前 MCP 配置

本仓库包含的 MCP 配置：

### mimo-mcp

位于 [`mcp-configs/mimo-mcp.json`](../mcp-configs/mimo-mcp.json)：

```json
{
  "name": "mimo",
  "command": "D:\\MCP_tools\\mimo-mcp\\.venv\\Scripts\\mimo-mcp.exe",
  "args": [],
  "env": {
    "MIMO_API_KEY": "YOUR_API_KEY"
  }
}
```

**⚠️ 注意：** 路径和 API Key 需要根据你的环境修改。

**安装方式：**
```bash
claude mcp add mimo -- D:\\MCP_tools\\mimo-mcp\\.venv\\Scripts\\mimo-mcp.exe
```

### tavily（需自行安装）

Tavily 搜索 MCP，用于网页搜索和内容提取：

```bash
claude mcp add tavily -- npx -y @tavily/tavily-mcp
```

需要 `TAVILY_API_KEY` 环境变量。

---

## 推荐的补充 MCP

来自社区高星仓库的推荐：

### GitHub MCP

```bash
claude mcp add github -- npx -y @modelcontextprotocol/server-github
```

需要 GitHub Personal Access Token（`repo` 权限）。

### Context7 — 实时文档

```bash
claude mcp add context7 -- npx -y @anthropic-ai/context7-mcp
```

获取最新的库文档，弥补训练数据截止问题。

### Playwright — 浏览器自动化

```bash
claude mcp add playwright -- npx -y @anthropic-ai/playwright-mcp
```

浏览器测试、截图、DOM 检查。

### Brave Search — 备选搜索

```bash
claude mcp add brave-search -- npx -y @anthropic-ai/brave-search-mcp
```

---

## 安全注意事项

1. **API Key 管理：** 使用 `env` 字段注入，勿硬编码
2. **settings.json 保护：** `~/.claude/settings.json` 不要提交到 git
3. **路径问题：** Filesystem MCP 的路径参数必须是绝对路径，`~` 不会自动展开
4. **工具名冲突：** 多 MCP 同名工具会冲突，可通过 `tools` 字段重命名
