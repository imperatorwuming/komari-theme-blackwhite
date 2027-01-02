# komari-theme-blackwhite

![黑·白。komari-theme-blackwhite 的亮色和暗色监控卡片](preview.png)

komari-theme-blackwhite 是 Komari 的服务器监控和资产管理主题。**晶透·亮色**与**晶透·暗色**共用同一套功能，包括节点巡检、负载与流量趋势、多 VPS 对比、资产与续费统计、网络观测、性能天梯和报告导出。

**主题 v2.4.0** · [下载 ZIP 和安装脚本](https://github.com/imperatorwuming/komari-theme-blackwhite/releases/latest) · [安装主题](#安装主题) · [配置网络观测](network-observatory/README.md) · [配置性能观测](docs/performance.md) · [后端兼容性](COMPATIBILITY.md)

| 晶透·亮色 | 晶透·暗色 |
| --- | --- |
| ![晶透亮色首页](docs/images/home-light.jpg) | ![晶透暗色首页](docs/images/home-dark.jpg) |

## 安装主题

已有用户请先升级网络观测插件，再更新主题和 VPS 探测器至 **v2.4.0**。已有网络方案和节点凭证继续有效。**升级前请先检查已有 HQ 方案。** 新版会用 root 运行检测、安装依赖并上传报告。不允许这些操作的节点请先暂停或移出方案。[查看执行权限和升级步骤](docs/performance.md)

1. 先部署 [Komari 服务端](https://www.komari.wiki/) 并登录后台。如果侧栏是英文，Theme Management 对应「主题管理」。要看到 CPU、内存、在线状态等基本数据，请先在「服务器列表」添加至少一个服务器，按后台生成的命令安装官方 [Komari Agent](https://github.com/komari-monitor/komari-agent)，等服务器显示在线。
2. 从 [v2.4.0 的 Assets](https://github.com/imperatorwuming/komari-theme-blackwhite/releases/latest) 下载 **`komari-theme-blackwhite-v2.4.0.zip`**。
3. 在后台打开 **主题 → 主题管理 → 上传主题**，选择 ZIP，页面会自动上传。直接上传完整 ZIP，解包后上传会缺少安装清单。Release 页面的自动生成源码包也无法安装。
4. 在已安装列表中找到 **komari-theme-blackwhite**，将其设为当前主题。点击左下角「主页」验证，已有节点和历史数据仍由同一个 Komari 服务端提供。

![Komari 主题管理，已安装并启用 komari-theme-blackwhite](docs/images/install-theme.jpg)

**更新同名主题**时可覆盖上传对应 Release ZIP。新安装时，如果面板已有其他主题，可先导出面板备份，再安装并切换；主题设置以主题标识存放，需要在 Blackwhite 工作室重新确认。

## 配置外观与首页

登录后进入 **Blackwhite 工作室**，或直接访问 `/?view=theme-manage`。在「外观与布局」选择站点默认的晶透亮色或暗色，并可分别设置桌面和手机的紧凑卡片、标准卡片或列表。背景支持按色调和设备设置，时区使用浏览器时区或指定 IANA 时区。先用「打开首页预览」确认草稿，再点击「保存设置」。首页右上角浮动菜单可保存个人外观选择，卡片布局切换仅影响当前会话。

「巡检与指标」可以设置首页总览、节点分组次序、离线节点排序、标签及保存视图。「资产与续费」可选成本统计范围、汇率来源和快捷入口。「网络观测」负责首页 Ping 绑定以及可选的网络探测。

![Blackwhite 工作室的两套外观、设备布局和预览](docs/images/studio.jpg)

## 巡检、实例与对比

- 首页可以按状态、地区和分组筛选，也支持关键词、收藏以及按保存视图筛选。顶部资源板块可打开在线、流量、带宽、到期或成本明细。使用列表查看及排序多列指标。
- 点击节点打开详情，在「负载」「Ping」「流量」「网络检测」「性能」间切换。桌面可拖动抽屉左侧调宽，手机使用全宽详情。上下台按钮沿用首页的筛选和排序。按图表提供的预设范围查询，或指定开始和结束时间。显示范围会受 Komari 的记录保留期约束。
- 点击最小化或按 Esc 返回总览，再从底部浮条恢复。层叠图标可管理最多 6 个标签，其中 4 个可固定。切换时保留时间范围和滚动位置，刷新页面或切换账号后清空。
- 打开「VPS 对比」或使用首页的对比入口，选择至少两个 VPS，按需切换负载、流量、Ping 延迟和丢包等指标。调整时间范围后可保存工作预设。
- 在实例页面点击「生成报告」，查看趋势、网络证据和检测历史。可导出独立 HTML、打印为 PDF，或下载支持的检测图片及 ZIP。检测配置和样例见 [网络报告使用指南](docs/network-reports.md)。

![工作区标签列表，可固定节点并切换性能天梯](docs/images/workspace-tabs.png)

| 单台实例的网络质量 | 多 VPS 对比 |
| --- | --- |
| ![VPS 实例的 Ping 趋势和线路统计](docs/images/instance.jpg) | ![多个 VPS 的监控指标对比](docs/images/compare.jpg) |

## 接入网络观测

1. **安装主题**。在 Komari 上传并启用主题，确认已通过 Komari Agent 接入 VPS。见[安装主题](#安装主题)。
2. **安装插件**。在 Komari 的「插件管理」上传并启用 **Blackwhite 网络观测插件**。见[安装面板插件](network-observatory/README.md#1-安装面板插件)。
3. **安装探测器**。在主题工作室的「探测器管理」选择 VPS，生成凭证，复制命令到该 VPS 的 SSH 终端执行。输入密钥后，分别确认每周 HQ 性能检测和默认网络检测，再选择省级 TCPing 测点、每周测速和立即首测。见[在 VPS 安装探测器](network-observatory/README.md#2-在-vps-安装探测器)。

向导按 VPS 实际可用的 IPv4／IPv6 自动配置三网线路、测速、IP 质量及流媒体／AI 解锁，并把选中的省级延迟任务绑定到首页卡片。安装完成后，检测会在后台按计划运行。打开首页卡片或「节点详情 → 网络检测」即可查看结果。

![网络观测工作室与探测器入口](docs/images/network-overview.jpg)

完整过程见[网络观测图文教程](network-observatory/README.md)，包括每个安装提示的含义、运行时间、发布范围及探测器维护。手工任务和完整报告可继续在工作室配置。截图中的监控指标和网络结果为示例数据。

## 性能观测与天梯

网络和性能观测共用一个 VPS 探测器。在「主题管理 → 探测器管理」可筛选节点、查看工具和版本、维护凭证或批量设置自动更新。

**安装时按 Enter 即同意每周 HQ 检测**，标准模式于北京时间每周日 04:00 执行，超时 120 分钟。输入 `n` 可跳过。HQ 以 root 运行，可能安装依赖、创建临时 Swap，会向 Geekbench 提交成绩并通过明文 HTTP 向 `upload.check.place` 上传硬件报告。请只在允许这些操作的 VPS 上启用。

首次硬件跑分等到下一个计划时间。如需提前查看结果，在「主题管理 → 性能观测」选择方案和节点，点击「运行 HQ」。已有探测器升级后可[重开向导](docs/performance.md#升级与首次运行)，已有方案和分组不会被重复添加。

勾选「在首页卡片显示性能」后，在「性能」中查看分项，点击分数进入节点详情。导航菜单的「性能天梯」可比较节点成绩。Spare Cores 的 CPU 型号单核参考单独展示。访客查看默认关闭。

## 构建与验证

安装 Node.js 22 或更高版本、Python 3 和 Chrome / Chromium，从仓库根目录运行以下命令。插件运行时另需 Go，Alpine 服务测试另需 Docker。

```sh
npm ci
npm run test:release-gates
npm run test:plugin-runtime
npm run package
npm run test:alpine-runner
```

![构建产物和检查结果](docs/images/build.jpg)

主题构建输出在 `dist/`。打包会在项目根目录生成主题 ZIP、网络观测 ZIP、安装脚本及探测器包校验文件。[Komari 文档](https://www.komari.wiki/dev/theme) · [Komari Monitor](https://github.com/komari-monitor/komari) · [Komari Agent](https://github.com/komari-monitor/komari-agent)

## 来源与致谢

主题基于 LuminaPlus 与 Lumina 的工作延续开发。感谢 shark、shanyang 及各上游贡献者，也感谢 Komari 社区主题提供的设计和实现参考。[LuminaPlus](https://github.com/shanyang242/Komari-Theme-LuminaPlus) · [Lumina](https://github.com/stqfdyr/komari-theme-Lumina)
