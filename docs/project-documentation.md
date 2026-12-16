# 开发与验证

## 入口和依赖

`src/Main.as` 建立 1080 × 680、30 帧的舞台。`GameEngine` 持有当前页面、场景管理器、游戏状态、存档、音乐和可选的本地对话客户端。使用原生显示列表、BitmapData、TextField、Sound 和 SharedObject。

`scripts/build.py` 用 Java 直接调用 `lib/mxmlc.jar`，目标为 SWF 14。SDK 至少需要 `frameworks/libs/air/airglobal.swc`。在本地 `.tools/package/lib/flex_sdk` 下放置 SDK 也可构建。Windows 打包脚本只加入白名单文件，开发工具、存档、原图、凭据和播放器配置不会进入发行包。

## 页面与输入

- 标题读档或开新故事。重开已有进度需要二次确认，进入校园才写新档。
- `SchoolCampus` 通过 `MapInterface` 展示 `GridWorld`。`WalkStage` 和字符地图共用同一格坐标、四邻域碰撞与广度优先寻路。点击对象会在相邻格停下并触发互动。多个对象相邻时，朝某个对象走一步可指定它。
- `DialogueBox` 消化剧本中的选择。进入自由输入后，除回车、Esc 和 F2 外，快捷键交给输入框。自由聊天不会推进主线。
- `EchoDuel` 每帧更新位置、碰撞、无敌时间和收集判定。`EchoScene` 只显示模型状态。回合、倾听、回应、静音游标、暂停、失败与完成分别处理。实时阶段失去窗口焦点时暂停。
- `RadioDial` 使用整数表示十分之一兆赫，避免浮点比较误差。`Chiptune` 用采样回调合成旋律、低音、干扰声、按键声与受击声。
- 第六次选择后，`Broadcast` 根据 `available()` 显示节目单。结局册保存已收听的节目，即使重开故事也可回看。

## 数据与存档

`StoryData` 嵌入 `assets/data` 的三个 UTF-8 JSON。每个地点的 `tiles` 和 `points` 同时定义键盘交互与鼠标目标。每行等宽，出生点可通行。角色事件按见面顺序读取，选项依次给出显示文字、回应、好感增量、信赖增量、性格标签。

`SaveBook` 将单个故事、已解锁的结局 ID 和音乐开关写入 `FallenStellar_v1`。恢复时从初始人物数值重放最多六次选择，再检查位置、星迹、来信及回声结果。旧存档可省略 `tapes` 与 `echoes`。当旧位置恰好被新增的回声占用时回到房间入口。无法写盘时仅保留本次运行内的副本，手动保存会提示这个状态。存档不保存聊天原文、模型参数或进行中的弹幕。

## 验证步骤

1. 在根目录运行 `python scripts/build.py --test`，用 Ruffle Desktop 打开 `build/TestGame.swf`。测试覆盖房间可达性、碰撞和朝向、人物选择、回声拾取与失败重试、调频、结局、存档校验与离线聊天隔离。首次失败会在画面上给出检查名称。
2. 运行 `python -m unittest discover -s tests -v`。模拟模型和转接服务都使用回环地址的动态端口，不依赖订阅或密钥。
3. 运行 `python scripts/build.py`，打开游戏，进入中庭、试走、与铃互动、收录来信并存档。退出后重进，确认地点、来信和回声状态。按 Q 切换地图后，确认人物位置和碰撞未改变。
4. 走完六次行动，选择一个节目。重选后回到结局册，检查两个标题是否均可重读。重开并确认后，检查故事进度已重置且结局册保留。
5. 打包时运行 `python scripts/package_windows.py`。脚本重新编译、创建 ZIP、检验 CRC 并显示 SHA-256。仅验证已有影片时可加 `--no-build`。

## 运行环境边界

Windows 便携版使用 Ruffle Desktop。文字依赖系统中文字体，建议保留微软雅黑、宋体和 Consolas。若桌面播放器没有相应字体，中文或特殊符号可能缺字。AIR 描述文件用于本地调试，不包含已签名的安装包。外部模型需要自行提供兼容的端点，测试服务只验证本机协议。
