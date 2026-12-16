# 字符、地图与声音

## 角色和地图

`src/ui/PixelType.as` 将逐行编写的字符矩阵映射到点阵。点号表示透明，`a` 取运行时强调色，其他字母使用 `INKS` 调色板。走路时改变腿部的行偏移，转身时使用背面图案。回声在地图与遭遇中使用同一字形，以不同倍数显示。

房间在 `assets/data/events.json` 的 `places` 里。每个逻辑格由 18 × 16 个显示点构成，放大三倍。`TileArt` 从场景碰撞数据生成地面、树木、水池、桌椅、书架和窗光。新增热点时同步修改 `points`、`WalkStage`、`GameEngine.interact` 和可达性测试。`@` 与 `.` 可站立，其他符号均占用一个格子。

## 字符画生成

已有六份 `assets/ascii/*.bin` 可以直接构建游戏。背景与人物使用本项目生成的概念图分析得到的亮度、色相和边缘数据。源 PNG 单独留存，不是编译依赖，也没有嵌入 SWF。

若要替换原画，将自己有权使用的 PNG 放入 `art-source/`，文件名为 campus、library、classroom、studio、emilia 或 lin。优先使用横向构图，约 27 比 17。对话人物主体靠左，标题钟楼靠右。项目根目录执行以下命令可单独再生成两张图。

```powershell
npm install --prefix .tools/ascii --no-save pngjs@7.0.0
$env:NODE_PATH = (Resolve-Path '.tools/ascii/node_modules').Path
node scripts/engrave.cjs campus emilia
python scripts/build.py
```

没有文件名参数时会处理全部六张图。生成脚本参考了 [Acerola 对字符化显像的演示](https://www.youtube.com/watch?v=gg40RWiaHRY)。本作按 1080 × 680 中心裁切分析，每个 5 × 5 区域对应一格。双尺度高斯差分后用 Sobel 计算方向，按梯度幅值累加四个方向的票数。每格占两个字节，第一字节记录三位色相与五位亮度，第二字节记录六位边缘强度与两位方向。压缩前的长度为 216 × 136 × 2。

`GlyphScreen` 在运行时选择 8 × 8 点阵字符，把亮部缩小后模糊并叠加光晕。按 I 可以检查无遮挡画面，按 G 可轮换彩色、琥珀和描边三种模式。

## 配乐

`Chiptune` 在 44.1 kHz 双声道采样回调里合成两段原创循环。`melody` 和 `solo` 存放半音编号，零表示休止。`bass` 与 `riff` 每八步给出一个低音。调频时叠加噪声，锁定频道时噪声消退。`V` 同时控制音乐和提示声。
