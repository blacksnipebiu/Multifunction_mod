# Multifunction Mod（Dyson Sphere Program）

一个为《戴森球计划》提供“OP 面板”和大量质量生活增强的综合功能 Mod。集成机甲强化、建筑与电力调整、矿脉与海洋管理、物流站扩展、量子传输站、戴森云/壳增强等功能，支持中英双语界面。

## 功能概览

- 人物/机甲
  - 走路、跳跃、采矿、制造、研究速度调节
  - 小飞机数量/速度/任务点调整；可设为不耗能
  - 机甲能量无限、无需翘曲器曲速飞行
  - 快速手搓、快速采矿、快速制造、直接获取物品
  - 锁血、假死、玩家攻速 Max、战斗相关倍率（战机耐久/速度/射速等）

- 建筑与电力
  - 建筑秒完成、蓝图建造无需材料、操作范围不受限制
  - 设备不耗电、物流站永久满电、物流站内置喷涂/发电
  - 风力涡轮机无限能源/覆盖全球/超长连接
  - 建造无需条件、强制粘贴蓝图

- 物流站与储液站
  - 额外存储倍率、堆叠倍率、增产点数上限
  - 储液站：无限容量、任意内容存储、无限增产
  - 机甲物流：需求/回收支持仓库与物流站；建筑/物品优先进入玩家背包
  - 传送带信号功能（BeltSignal）

- 量子传输站（星球/星系级）
  - 星球级/星系级翘曲全面供应
  - 星球级材料供应与拿取：物流站、矿机、发射井/弹射器、研究站、电力设备、组装机
  - 自定义量子耗能（每件物品）
  - 自动改名为“星球量子传输站”“星系量子传输站”

- 矿脉与海洋管理
  - 生成/移动单矿与整堆、整理/切割为指定行数、删除/掩埋全部矿
  - 获取所有矿并批量调整；添加油井速率/矿脉数量
  - 铺平星球（含地基/自定义颜色），改变/还原海洋类型，恢复所有星球海洋类型

- 戴森云/壳
  - 跳过太阳帆吸收/子弹阶段、每帧吸收、全球打帆、间隔发射
  - 打开戴森壳半径上下限、初始化/保存/导入蓝图
  - 注意：涉及戴森壳/云半径与跳过阶段的操作可能不可逆，使用前请务必备份存档

- 其它
  - 成就重新检测、传送、夜灯、垃圾站/丢垃圾速率、窗口显示与缩放

> 以上为核心类别与常见项，完整开关与数值请在游戏内 OP 面板查看。

## 使用方式

- 打开 OP 面板：默认快捷键 `LeftAlt + 1`
  - 面板标题会显示版本号，支持拖动与缩放
  - 面板内可勾选“改变窗口快捷键”，按提示录入新热键
- 面板分类：`人物`、`建筑`、`星球`、`戴森球`、`其它功能`、`机甲物流`
- 高危操作提示：
  - “极速弹射器/发射井”“跳过太阳帆阶段”“开放壳半径上下限”等，均可能造成异常，请先备份存档

## 安装

- 前置：需要 BepInEx（Harmony）环境，适用于《戴森球计划》的插件加载
- 手动安装：
  1. 构建生成 `Multifunction_mod.dll`
  2. 将 `Multifunction_mod.dll` 置于 `Dyson Sphere Program/BepInEx/plugins/Multifunction_mod/`
  3. 启动游戏，进入存档后按 `LeftAlt + 1` 打开 OP 面板
- 配置文件：`BepInEx/config/cn.blacksnipe.dsp.Multfuntion_mod.cfg`
  - 所有开关与数值均可在游戏中通过 OP 面板调整；必要时也可直接编辑该配置文件

## 构建与调试

- 打开 `Multifunction_mod.sln`（建议使用 Visual Studio 2022 / MSBuild 17+）
- 项目引用的是游戏自带的 `Assembly-CSharp.dll`、`UnityEngine*.dll` 与 BepInEx 的 `BepInEx.dll`、`0Harmony.dll`
  - 默认游戏路径为 `E:\Game\Steam\steamapps\common\Dyson Sphere Program`，路径不同时用属性覆盖，不必改工程：
    `MSBuild Multifunction_mod.sln -t:Rebuild -p:Configuration=Release "-p:DSPGameDir=D:\SteamLibrary\steamapps\common\Dyson Sphere Program"`
- `Multifunction_mod.csproj` 包含构建后事件（仅本地构建执行）：
  - 结束游戏进程、将生成的 `Multifunction_mod.dll` 与 `Meta/` 下的 `manifest.json`/`README.md`/`icon.png` 拷贝到 `BepInEx/plugins/Multifunction_mod/`、通过 Steam 启动游戏
  - 不想触发时加 `-p:SkipGameDeploy=true`（CI 就是这么做的，不会杀掉正在运行的游戏）

### 发布

- 版本号三处必须一致：`Meta/ModInfo.cs` 的 `VERSION`、`Meta/manifest.json` 的 `version_number`、`Meta/README.md` 的标题与更新日志
- 本机编译打包（Actions 里不编译：它拿不到游戏自带的 `Assembly-CSharp.dll` / `UnityEngine.dll`）：
  `MSBuild Multifunction_mod.sln -t:Rebuild -p:Configuration=Release -p:SkipGameDeploy=true`
  产物 `Multifunction_mod/bin/Release/Multifunction_mod.dll`，与 `Meta/` 下的 `manifest.json`、`README.md`、`icon.png` 一起压成 `Multifunction_mod-<版本号>.zip`
- 建 Release：`gh release create v<版本号> Multifunction_mod-<版本号>.zip --title <版本号> --notes-file <说明>`
- `.github/workflows/release.yml` 在 **Release 发布时自动触发**（也可在 Actions 页面手动 Run workflow 指定版本号）：
  从该 Release 下载 `Multifunction_mod-<版本号>.zip` → 校验包内版本号 → 上传 **Thunderstore**（`blacksnipebiu/Multfuntion_mod`，社区 `dyson-sphere-program`）
- 前置条件：仓库 Secrets 里配置 `THUNDERSTORE`（thunderstore.io 团队的 API token）；上传 job 跑在 GitHub 托管 `ubuntu-latest`，不需要自托管 runner
- 可选：同时传到**自建 DysonTools 模组站**（`POST {站点根}/File/AdminUploadFile`，`X-Admin-Token`，`type=Mod`，`modInfo` 取自包内 manifest）
  - 工作流里是 Thunderstore 之后的最后一步，配置仓库 Variables `DYSONTOOLS_URL` 与 Secret `MY_DYSONWEB` 后才执行，没配就跳过
  - 当前部署 `http://43.143.73.172:27105`（**没有 PathBase**，写成 `.../dyson` 会落到 SPA 兜底返回 405）
  - 补传/验证：Actions 页面 Run workflow 勾选 `dysontools_only`（跳过 Thunderstore，只把对应 Release 的包传到模组站）
  - 站点不在公网（GitHub runner 连不上）时不要配 `DYSONTOOLS_URL`，改在本机发布时用：
    `./scripts/publish-dysontools.ps1 -Version <版本号>`（地址/凭据读环境变量 `DYSONTOOLS_URL`、`MY_DYSONWEB`，`-DryRun` 只打印不发送）

## 本地化

- 自动根据游戏语言显示中英文（见 `MultifunctionTranslate.cs`）
- 面板与提示文本提供中英双语翻译

## 元信息

- 命名空间：`Multifunction_mod`
- 入口类：`Multifunction`（继承 `BaseUnityPlugin`，含 `[BepInPlugin]` 注解）
- 主面板资源：嵌入式 `multifunctionpanel` 资产

## 反馈

- 若遇到兼容性或异常行为，请提供日志与复现步骤（建议附带存档备份），并说明你启用的具体开关/数值与使用场景

