# MCP 配置指南

> MCP（Model Context Protocol）是 Claude Code 连接外部工具的开放协议。  
> 每个 MCP 服务器暴露一组工具，Claude 可以在对话中自动调用。

---

## 配置方式

MCP 服务器可以在两个层级配置：

| 层级 | 配置文件 | 作用范围 |
|------|---------|---------|
| 用户级 | `~/.claude/settings.json` | 所有项目可用 |
| 项目级 | `.mcp.json` 或 `.claude/settings.json` | 仅当前项目 |

### 推荐：使用 CLI 命令安装

```bash
claude mcp add <server-name> -- <command>
```

### 或手动编辑 settings.json

```json
{
  "mcpServers": {
    "server-name": {
      "command": "npx",
      "args": ["-y", "@scope/server-package"],
      "env": {
        "API_KEY": "${YOUR_API_KEY}"
      }
    }
  }
}
```

---

## 我的 MCP 配置

### 🎯 mimo-mcp — 多媒体理解

图片和视频分析，支持 URL / 本地路径 / base64 三种输入。

```bash
claude mcp add mimo-mcp -- npx -y @mimo/mimo-mcp
```

```json
{
  "mimo-mcp": {
    "command": "npx",
    "args": ["-y", "@mimo/mimo-mcp"]
  }
}
```

**典型用例：**
- 分析截图、UI 设计稿、流程图图片
- 理解视频内容（直链、B站/YouTube/抖音等平台链接）
- 读取本地路径的图片文件

### 🔍 tavily-mcp — 搜索与网页抓取

搜索互联网、提取网页内容、爬取站点结构。

```bash
claude mcp add tavily -- npx -y @tavily/tavily-mcp
```

```json
{
  "tavily": {
    "command": "npx",
    "args": ["-y", "@tavily/tavily-mcp"],
    "env": {
      "TAVILY_API_KEY": "${TAVILY_API_KEY}"
    }
  }
}
```

**提供工具：**
| 工具 | 用途 |
|------|------|
| `tavily_search` | 网页搜索，返回摘要和来源 URL |
| `tavily_extract` | 从指定 URL 提取完整内容 |
| `tavily_crawl` | 从根 URL 递归爬取站点结构 |
| `tavily_research` | 深度调研：多来源综合分析 |
| `tavily_map` | 网站结构映射 |

---

## 推荐的补充 MCP

以下 MCP 来自社区调研，是 GitHub 高星仓库中最常用的：

### 🔵 GitHub MCP — 仓库管理

```bash
claude mcp add github -- npx -y @modelcontextprotocol/server-github
```

功能：管理 Issue/PR、搜索代码、创建分支、Code Review、文件操作  
需要：GitHub Personal Access Token（`repo` 权限）

```json
{
  "github": {
    "command": "npx",
    "args": ["-y", "@modelcontextprotocol/server-github"],
    "env": {
      "GITHUB_PERSONAL_ACCESS_TOKEN": "ghp_你的token"
    }
  }
}
```

### 📚 Context7 — 实时文档

```bash
claude mcp add context7 -- npx -y @anthropic-ai/context7-mcp
```

功能：获取最新的库文档和 API 参考，弥补模型训练数据截止的问题。

### 🎭 Playwright — 浏览器自动化

```bash
claude mcp add playwright -- npx -y @anthropic-ai/playwright-mcp
```

功能：浏览器测试、截图、DOM 检查、网络请求拦截。

### 🌐 Brave Search — 备选搜索引擎

```bash
claude mcp add brave-search -- npx -y @anthropic-ai/brave-search-mcp
```

功能：独立搜索能力，作为 Tavily 的补充。

### 🗄️ Filesystem — 扩展文件访问

```bash
claude mcp add filesystem -- npx -y @modelcontextprotocol/server-filesystem /path/to/allowed/dir
```

功能：允许 Claude 访问项目目录之外的文件系统路径。

---

## 安全注意事项

1. **API 密钥管理**：使用 `env` 字段注入密钥，勿硬编码在配置文件中
2. **最小权限原则**：只给予 MCP 服务器完成任务所需的最小权限
3. **配置文件保护**：`settings.json` 加入 `.gitignore`，或使用 `settings.local.json` 存放密钥
4. **监听 MCP 日志**：如有异常行为，用 `claude mcp logs <server>` 查看日志
5. **工具名冲突**：多个 MCP 暴露同名工具时，Claude 可能优先使用其中一个，可通过 `tools` 字段重命名
