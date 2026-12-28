# 桥头楼上

![雨夜，水面上方的一扇亮窗](docs/media/01-cover.jpg)

> 我在楼上，看他们一页一页地读我。  
> 没有人抬头。

你以一只水鬼的视角游进一间卧室，看到书桌上压着一张黄纸。再翻一页，房间退远，你成了《当鬼》读者群里的一员。群里的人忙着找一个失联的女孩，其中一条不起眼的回复，似乎接错了上文。

**双篇 · 1.1.0**　《移动应用开发基础》主题一「交互式剧情探索与多分支决策系统」。HarmonyOS 横屏离线应用。故事涉及家庭伤害、死亡和危机情境，可以随时暂停。群聊、账号、定位和工作室都在故事里，不访问真实通信记录或位置。

## 第一次玩

点「开始故事」，跟随门缝里的水纹。看见红线时可以按住线头，也可以直接点选。看照片时移动放大镜，松手标记。街图能退回，回话能改选。右上角的书本可以重读手记和已出现的群聊。灯泡先给观察方向，主动点「查看解法」才给完整提示。

| 书桌上的物件 | 只有半张的旧报纸 |
|---|---|
| ![卧室](docs/media/02-room.jpg) | ![对读](docs/media/03-clues.jpg) |
| **辨认古城街道** | **还原回复关系** |
| ![照片](docs/media/06-street.jpg) | ![消息引文](docs/media/09-bind.jpg) |

两篇从同一晚开始，分别保留各自的篇末。两篇都可以选「先问安全」或「先回应她写的文字」，下一屏的回复和现场消息来源随之变化。第一次读完可以点「另一种收尾」，从最后一段群聊接读，也可以回到书封，从头体验另一个篇目。每篇独立存档，已收藏的回放不会覆盖进度。

「设置」可以控制背景音乐、音效与低语、消息直接显示、减弱动效与手动切镜。手机返回键先关闭浮层，再暂停阅读。进度留在本机。同一台设备上，离线网页和原生应用各自保存。

## 看运行画面

以下演示与文档包含剧情结果。画面来自本机 HarmonyOS API 17 手机模拟器。HDC 发送点按和滑动，系统截屏按设备时间连续采样。视频另加触点圆环，音轨按游戏事件从内置素材同步混合。短片还有独立的讲解字幕条。

[两分钟课堂演示](docs/media/showcase.mp4) · [连续操作，两篇连读](docs/media/walkthrough.mp4) · [录屏时间表](docs/game-studio/walkthrough.md) · [街图走错后回退](docs/media/detour.mp4) · [录屏节选索引](docs/game-studio/showcase.md)  
[项目与运行手册 PDF](docs/guide.pdf) · [手册排版源文件](docs/guide.html) · [分支实测截图](docs/verification/分支验收.md)

**录像定位**　01:26 翻校报，02:01 看街口照片，03:24 理清回话，04:25 核对收件人，04:42 进入第 306 页对话，06:03 池塘，07:24 锁文，07:53 窗口。完整实录像玩家第一次拿到游戏那样，从书封开始，一次走完两个篇末。

## 构建与启动

验证环境为 Windows、DevEco Studio 5.0.13.240、HarmonyOS SDK 5.0.5 API 17、Stage、ArkTS 与 ArkUI。模块为 `entry`，应用包名为 `com.qiaotou.lantern`。运行资源全部内置。

1. 用 DevEco Studio 打开含 `AppScope`、`entry`、`build-profile.json5` 的 `Windowlight` 目录。若工具链限制目录名，可解压到 `D:\Games\Windowlight`。
2. 在 Device Manager 启动 API 17 手机模拟器，等待桌面就绪，选择 `entry` 运行。真机另需开发者签名和设备验证。本项目不含私人签名。
3. Windows 也可在工程根目录从 PowerShell 构建。构建脚本在临时目录复制编译所需文件，产物写回 `entry\build\release\entry-default-unsigned.hap`。

```powershell
.\build-local.ps1 -Release -DevEcoRoot 'D:\DevEco Studio'
.\launch-emulator.ps1 -Release -Update -Visible -DevEcoRoot 'D:\DevEco Studio' -HarmonyRoot 'D:\HarmonyOS'
```

启动脚本适用于本机 `Huawei_Phone` 虚拟设备，默认连接 `127.0.0.1:5555`，安装前核验型号。其他设备可直接用 IDE。`-Update` 更新此应用，保留它的本地数据。

## 复现规则和离线试玩

使用 Node.js 及 DevEco Studio 随附的 TypeScript。`DEVECO_ROOT` 指向安装目录。下面的命令不连接网络。

```powershell
$env:DEVECO_ROOT='D:\DevEco Studio'
node tests/modules.cjs --report
node tests/paths.cjs --report
node tests/edition.cjs --report
node tests/continuity.cjs --report
node tools/preview/compile.cjs
```

最后一条生成 `build\桥头楼上_离线试玩.html`，用 Edge 或 Chrome 打开即可。试玩版转译同一套 ArkTS 规则和布局。浏览器处理本地存储、媒体播放和输入。原生端用 Preferences、AVPlayer、SoundPool 和 ArkUI。两端均可离线完成。

有 Python、Playwright 和 Edge 的环境还能执行以下交互回归。自动测试使用隔离浏览器上下文。

```powershell
python tests/browser.py
python tests/mobile.py
python tests/reader.py
python tests/immersion.py
```

## 代码与证据索引

- [软件需求和验收条件](Software_Requirements.md) · [保留的主线和补写的线索](docs/改编与设计.md) · [素材与授权](docs/素材说明.md)
- [模块接口、数据流、模拟器测试命令和课程对照](docs/工程与课程对照.md)
- [测试范围与限制](docs/game-studio/quality-report.md) · [正常、边界与异常用例](docs/verification/模块实测.md) · [状态遍历](docs/verification/paths.json) · [线索首次出现与回退](docs/verification/continuity.json)

工程供课程和私人交流。个人提交记录、账号、报告分工和发布授权由实际参与者据实确认。
