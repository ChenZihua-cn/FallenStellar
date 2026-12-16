# 游戏接口与可选的对话服务

## 本机启动

默认情况下，按 T 打开的人物对话只由游戏中的规则和台词处理。有兼容 Chat Completions 的服务时，可以在 PowerShell 中设置当前进程的环境变量。下面使用本地模型示例，端口与模型名需要匹配实际服务。

```powershell
$env:FALLEN_ENDPOINT = 'http://127.0.0.1:8000/v1/chat/completions'
$env:FALLEN_MODEL = 'your-model'
python scripts/chat_bridge.py
```

使用远程服务时，端点必须是完整的 HTTPS 请求地址。若需要鉴权，从自己的密钥管理工具向进程注入 `FALLEN_KEY`。不要把密钥写进 AS3、存档或仓库。转接服务只监听 `127.0.0.1:39107`。按 Ctrl+C 可停止。

在人物的剧情选项中按 T，再按 F2 切到 AI。输入框保留当前草稿。发送前请检查模式。开启后会将本句、同一人物最近最多四轮联网对话、人物信息、剧情选项记忆、当前台词、游戏天数、情绪、关系和性格交给配置的服务。离线自由输入历史不会加入联网请求。网络服务可能有自己的数据保留政策和费用。

按 Esc 可以放弃等待，但已发出的请求可能继续在服务端执行。网络、模型格式或播放器限制导致失败时，客户端切回离线对话。游戏存档不包含聊天记录。

## HTTP 约定

- `POST http://127.0.0.1:39107/chat`，正文为 UTF-8 JSON，最大 8192 字节。只供本机桌面客户端使用。拒绝带 Origin 的网页请求、非预期 Host 和非 JSON 内容类型。
- `actor` 是 `emilia` 或 `lin`，`text` 最长 32 字。`history` 为按时序排列的 `{ask, answer}` 数组，`memory` 是已选择的台词数组。`day` 为 1 至 3 的整数。`mood`、`bond`、`style` 和 `scene` 均为短文本。
- 成功时返回 `{"reply":"我在听。"}`，只显示最多 84 个字符。错误码包含 400、403、404、413、429 和 502。转接服务一次处理一个上游请求，HTTP 操作超时 10 秒，游戏等待上限 14 秒。
- 上游仅允许本地 HTTP 或 HTTPS，不跟随重定向。可选密钥仅由 Python 服务写入 Bearer 请求头。服务不写对话日志。请勿将端口转发到公网。

## AS3 核心接口

| 调用 | 结果 |
| --- | --- |
| `GridWorld.pathTo(x, y)` | 返回可走的格序列。相邻时可为空数组，不可达返回 null |
| `NarrativeEngine.scene(id)` | 读取当前人物事件或活动，不改变进度 |
| `choose(id, index)` | 按从零开始的选项索引推进一次，返回回应 |
| `investigate()`、`receive(frequency)` | 调查房间、按整数十分之一兆赫收录，不重复计数 |
| `EchoDuel.select(i)`、`tick(dx, dy, slow)` | 选择当前命令，每个逻辑帧推进一次，可指定慢移 |
| `resolveEcho(outcome)` | 只接受当前地点首次出现的 kind 或 mute |
| `available()` | 六次选择结束后按节目单顺序列出可用结局 |
| `save()`、`NarrativeEngine.restore(raw)` | 导出 JSON、验证并重放动作。损坏或越界的进度返回 null |
