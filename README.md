# iot-final-project

# 桥头楼上 · 双结局版

横屏离线叙事游戏 | HarmonyOS 5.0.5（API 17） | ArkTS · Stage | 目标版本 1.1.0

![游戏封面](Windowlight/docs/media/01-cover.jpg)

### 工程入口

克隆仓库后，在 DevEco Studio 中打开 **Windowlight** 目录。该层有 AppScope、entry、hvigor 和 build-profile.json5。等待同步完成，启动 API 17 手机模拟器，选择 entry 运行。请用独立测试设备或新建模拟器，避免影响已有存档。工程不带个人签名。

### 来源与整合进度

本仓库分步接入外部提供的《桥头楼上》双结局版 1.1.0。基础框架先提供临时接口、共用素材、原有测试与文档，后续三个导入分支接回原版模块。各次导入记录用于追踪整合范围。成员独立新增、修改和实测的内容由后续提交及评审记录说明。

| 接入分支 | 对应模块 | 复核要点 |
| --- | --- | --- |
| import/clues | 证据、调查与画布 | 选取线索、街图回退、核对引文 |
| import/story | 剧情、群聊与结局 | 回话分支、《断章》《接住钥匙的人》 |
| import/runtime | 运行、音频与存档 | 启动、设置、暂停、继续阅读 |

合入完成前可能看到“联调预览”或“演练下一步”。工程内原有截图、视频和测试报告对应完整参考版。三个模块到齐后再执行完整版验收并记录本组结果。

### 完整版资料

[工程说明](Windowlight/README.md) · [项目手册](Windowlight/docs/guide.pdf) · [演示视频](Windowlight/docs/media/showcase.mp4) · [素材说明](Windowlight/docs/素材说明.md)

如需命令行构建，在仓库目录打开 Windows PowerShell，按实际安装位置修改最后的路径。

~~~powershell
Set-Location .\Windowlight
.\build-local.ps1 -Release -DevEcoRoot 'D:\DevEco Studio'
~~~
