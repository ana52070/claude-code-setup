##  图片处理规则

当对话中出现 [Unsupported Image] 标记，或用户提到粘贴了图片/截图时：

1. 不要尝试直接读取或理解图片
2. 优先检查 `~/.claude/paste-cache/` 目录下最新的 `.png` 文件，将其作为图片路径传给 `mimo.image_understand` 进行分析，不要问用户保存位置
3. 如果用户粘贴图片后遇到 400 报错，告诉用户只需再说"看截图"或"分析这张图"，我会自动从剪切板缓存中找到图片分析
4. 如果 paste-cache 目录没有找到匹配的图片文件，再询问用户文件保存位置

##  搜索与网页抓取规则

当需要搜索网络信息或抓取网页内容时，优先使用 tavily MCP 工具，而非 WebSearch 或 WebFetch：

- **搜索类任务**（查询信息、查找资料等）→ 使用 `tavily_search`，对需要深度调研的场景使用 `tavily_research`
- **网页内容提取**（读取指定 URL 的内容）→ 使用 `tavily_extract`，对需要递归抓取站点结构的使用 `tavily_crawl`
- 根据具体场景自行判断最合适的 tavily 工具

##  文档与办公

当用户需要创建/编辑 Office 文档时：

- **PowerPoint (.pptx)** → 调用 `pptx` skill
- **Excel (.xlsx)** → 调用 `xlsx` skill
- **Word (.docx)** → 调用 `docx` skill

##  图表与设计

- **流程图/架构图/ER图** → 调用 `drawio` skill
- **前端 UI 原型/交互页面** → 调用 `web-design-engineer` skill

##  远程开发

- **远程设备开发/编译/部署** → 调用 `ssh-remote-dev` skill
- **底层系统/高并发/逆向工程** → 调用 `old-code` skill（古法编程模式）

##  安全规则

### NEVER DO
- 绝不提交 `.env` 文件或 API token 到 git
- 绝不硬编码密钥、密码、token 在代码中
- 绝不绕过 `.gitignore` 的规则提交文件
- 提交前务必检查是否有敏感信息泄露

### ALWAYS DO
- 代码遵循当前项目的架构约定和编码风格
- 提交前运行测试确保不破坏现有功能
- 涉及文件系统操作时，先确认文件路径和内容
- 不确定的命令先问用户确认再执行
