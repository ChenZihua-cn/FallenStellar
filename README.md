# FallenStellar · 星落时分

秋津大学的广播室三天后就要拆了。每天傍晚，钟楼敲六下。收音机里总会多出一声。

你是最后一期节目的主持人。去图书馆找艾米莉亚读信，去旧教室陪林弦修复录音，或者顺着那第七声钟，找出三个没能说完话的听众。

用 ActionScript 3.0 制作的一部短篇校园角色扮演游戏。人物立绘和场景用字符显像，俯视地图使用手绘的点阵精灵。主线含三天、六次行动、两条人物线、三场回声遭遇和八个可重读的结局。全程可以离线游玩。

## Windows 便携版

将整个压缩包解压到可写目录，双击 **开始游戏.cmd**。请保留包内的 `.tools` 和 `build` 目录。便携包已包含 Ruffle Desktop 和编译后的 SWF，无需安装浏览器插件、Java 或 Python。

第一次按 **Z** 开始。到中庭后再按 **Z**，就能听见迟到的铃。要找搭档，按 **M** 后选图书馆或旧教室，从入口往上走一步再按 **Z**。

| 场景 | 操作 |
| --- | --- |
| 校园 | 方向键或 WASD 走路，Shift 快走。靠近目标按 Z 或回车，也可以点击地图自动走近 |
| 导览 | M 打开导览，1 至 3 前往地点。Q 切换像素与字符地图，字符地图的 @ 是你 |
| 对话 | 方向键选择，Z 或回车确认，数字键直选，空格显示全文，X 或 Esc 返回 |
| 回声 | J 接触本地回声。移动金星碰到绿色音符，躲开杂音，Shift 慢移。X 暂停 |
| 收音机 | R 打开调频，左右键调节，Z 收录来信。没有对准时按 Z 获取提示 |
| 手记 | C 或 E 查看记录，F 保存。探索时 X 暂停，暂停时 Q 保存并回标题 |
| 标题 | N 重开故事，R 查看结局册，H 查看操作。结局画面按 R 可重选节目 |
| 画面与声音 | G 在彩色、琥珀和描边之间切换，I 隐藏界面，V 在标题或校园切换音乐 |

午休和放学各有一次行动。剧情选择、自习和录音会推进时间，调查星迹、调频、回声遭遇和悄悄话不耗时。第六次选择后进入直播。先收集想带进直播间的声音。

倾听时需要坚持到进度条结束，并收齐绿色音符。听清请求后，选「回应」再决定怎么帮它。选「静音」需要在游标经过中央时确认。一旦和解或静音，本轮不会再改变，重新开始仍保留结局册。

游戏在剧情选择、收集和解决回声时自动保存。便携版的本地进度写在 `saves/`。播放器会按影片路径区分存档，移动文件夹后可能需要找回原路径。自由输入的文字不会写入游戏存档。

## 可选的 AI 悄悄话

与人物交谈时按 T，默认由本地台词回应。需要模型时，使用 Python 3.9 或更新版本，在游戏根目录启动 [本机转接服务](docs/API-reference.md)，然后在输入框按 F2 开启。请先了解会发送哪些信息。主线、数值及结局始终由游戏逻辑决定。

## 从源码构建

仓库不包含播放器和编译器。可用 Java 8、带有 `mxmlc.jar` 和 `airglobal.swc` 的 Flex 4.6 SDK 及 Python 3.9+ 构建。编译只读入已提交的 JSON 和字符数据，不依赖 Node.js 或原画。

```powershell
$env:JAVA_HOME = 'C:\path\to\jdk8'
$env:FLEX_HOME = 'C:\path\to\flex_sdk'
python scripts/build.py
python scripts/build.py --test
python -m unittest discover -s tests -v
```

`AIR_HOME` 若已设置会优先于 `FLEX_HOME`。输出分别为 `build/FallenStellar.swf` 和 `build/TestGame.swf`。用桌面播放器打开测试影片，成功时会显示 `PASS` 和检查数。若使用完整 AIR SDK，可尝试 `adl FallenStellar-app.xml build`。

Windows 开发者可从 [Ruffle Desktop 0.8.0 发布页](https://github.com/ruffle-rs/ruffle/releases/tag/v0.8.0) 取 Windows x86_64 ZIP，解压到 `.tools/ruffle/`，保留其中的 `ruffle.exe`、`LICENSE.md` 和 `README.md`。然后双击启动脚本或运行 `python scripts/package_windows.py` 生成便携包。播放器的许可说明随包保留。

- [项目结构、存档与测试](docs/project-documentation.md)
- [角色、回声和结局设计](docs/design-philosophy.md)
- [点阵与字符画制作](docs/asset-creation-guide.md)
- [游戏接口与本机对话服务](docs/API-reference.md)
