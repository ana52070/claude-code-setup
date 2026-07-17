---
name: mimo
description: Dynamic access to mimo MCP server (11 tools)
version: 1.0.0
---

# mimo Skill

This skill provides dynamic access to the mimo MCP server without loading all tool definitions into context.

## Context Efficiency

Traditional MCP approach:
- All 11 tools loaded at startup
- Estimated context: 5500 tokens

This skill approach:
- Metadata only: ~100 tokens
- Full instructions (when used): ~5k tokens
- Tool execution: 0 tokens (runs externally)

## How This Works

Instead of loading all MCP tool definitions upfront, this skill:
1. Tells you what tools are available (just names and brief descriptions)
2. You decide which tool to call based on the user's request
3. Generate a JSON command to invoke the tool
4. The executor handles the actual MCP communication

## Available Tools

- `mimo.chat`: 多模态对话。messages 兼容 OpenAI 格式,可混入图像/视频。
- `mimo.image_understand`: 图像理解。images 数组每项可选 url/path/base64。
- `mimo.video_understand`: 视频理解。video 参数支持 4 种形式自动识别:(a) 直链 mp4 URL;(b) B 站/YouTube/抖音/小红书等视频站链接(yt-dlp 自动下载);(c) 本地路径(绝对/相对/~);(d) data:video/mp4;base64,... DataURL。
- `mimo.tts`: 文本合成语音。voice 选预置(mimo_default/冰糖/茉莉/苏打/白桦/Mia/Chloe/Milo/Dean)或自建 voice_id;instructions 可传自然语言风格指令(v2.5 导演模式:角色/场景/指导);文本里也可嵌 (风格)/[音频标签]/(唱歌) 标签。返回本地 wav 路径。
- `mimo.voice_clone_create`: 上传参考音频创建克隆音色。立即跑一次试听验证。返回 voice_id 后,在 mimo.tts 里直接传 voice_id=<返回值> 即可用克隆音色朗读任意文本。
- `mimo.voice_design_create`: 文字描述生成自定义音色 + 试听。MiMo voicedesign 是 stateless 的,本工具会把 prompt 入库以便复用,但每次朗读会基于 prompt 重新合成。
- `mimo.voice_list`: 列出本地音色库(默认 + 克隆 + 设计)。
- `mimo.voice_delete`: 从本地音色库删除。
- `mimo.asr`: 语音转写(F7)。传 audio_path(本地文件)或 audio_url(直链)之一,language 可选 auto / zh / en。默认走 mimo-v2.5-asr,返回纯文本。
- `mimo.health`: 健康检查:配置 / 网络 / 鉴权 / ASR 云端可用性。
- `mimo.usage`: 本地 audit_log 聚合的最近用量。

## Usage Pattern

When the user's request matches this skill's capabilities:

**Step 1: Identify the right tool** from the list above

**Step 2: Generate a tool call** in this JSON format:

```json
{
  "tool": "tool_name",
  "arguments": {
    "param1": "value1",
    "param2": "value2"
  }
}
```

**Step 3: Execute via bash:**

```bash
cd $SKILL_DIR
python executor.py --call 'YOUR_JSON_HERE'
```

IMPORTANT: Replace $SKILL_DIR with the actual discovered path of this skill directory.

## Getting Tool Details

If you need detailed information about a specific tool's parameters:

```bash
cd $SKILL_DIR
python executor.py --describe tool_name
```

This loads ONLY that tool's schema, not all tools.

## Examples

### Example 1: Simple tool call

User: "Use mimo to do X"

Your workflow:
1. Identify the right tool from the list
2. Generate call JSON
3. Execute:

```bash
cd $SKILL_DIR
python executor.py --call '{"tool": "tool_name", "arguments": {"param1": "value"}}'
```

### Example 2: Get tool details first

```bash
cd $SKILL_DIR
python executor.py --describe tool_name
```

Returns the full schema, then you can generate the appropriate call.

## Error Handling

If the executor returns an error:
- Check the tool name is correct
- Verify required arguments are provided
- Ensure the MCP server is accessible

## Performance Notes

Context usage comparison for this skill:

| Scenario | MCP (preload) | Skill (dynamic) |
|----------|---------------|-----------------|
| Idle | 5500 tokens | 100 tokens |
| Active | 5500 tokens | 5k tokens |
| Executing | 5500 tokens | 0 tokens |

Savings: ~9% reduction in typical usage

---

*This skill was auto-generated from an MCP server configuration.*
*Generator: mcp_to_skill.py*
