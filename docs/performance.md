# VPS 性能观测

主题 **2.4.0**、网络观测插件 **2.4.0**、探测器 **2.4.0** 直接调用 [xykt/HardwareQuality](https://github.com/xykt/HardwareQuality)（HQ）。方案、队列和成绩独立于网络观测。探测器沿用已有节点凭证。

## 升级与首次运行

1. **先检查已有方案。** HQ 以 root 运行，按需安装依赖、创建临时 Swap，并向第三方上传报告。若某台机器不允许这些操作，请先暂停对应方案或从中移除该节点。
2. **依次更新插件、主题、探测器。** 在「主题管理 → 探测器管理」复制安装或升级命令。保留 `--enable-tcpquality-full`，并确认性能观测栏显示 HardwareQuality。节点需要 Bash、curl，并能访问 GitHub、发行版软件源、Geekbench 和 Check.Place。
3. **确认每周检测。** 新安装时，看到「为此 VPS 启用每周 HQ 性能检测？」按 Enter 或输入 `y` 即加入「HQ 硬件质量检测（默认）」。输入 `n` 可跳过，网络检测仍可单独配置。首次建立方案会开启首页入口，访客展示默认关闭。
4. **检查运行时间。** 打开「主题管理 → 性能观测」（`/?view=theme-manage&section=performance`）。默认标准模式，每周日北京时间 04:00 执行一次，超时 120 分钟。安装时的首轮网络检测不包含跑分。要立即实测，请避开业务高峰，选择一台节点点击「运行 HQ」。
5. **按需调整。** 同意的 VPS 共用一个方案。改动其时间会影响所有成员。要单独调整，可移出节点后新建方案，按 VPS 或分组选择范围，再保存。深度模式使用 `-V` 增加磁盘测试和日志，超时可设为 30 至 180 分钟。

![探测器向导中的每周 HQ 提示和双栈网络检测示例](images/runner-wizard.png)

保留凭证升级不会替你选择 HQ。升级后可以在 VPS 重新打开向导，回车保留地址、UUID 与密钥。

```sh
sudo python3 /usr/local/libexec/blackwhite-network-observatory/agent.py configure
```

若已有方案按节点或分组覆盖该 VPS，向导保留原配置。管理员关闭性能观测、暂停或自定义默认方案时，请到面板手动检查，向导不会重新启用或改写这些设置。已有站点的卡片和公开设置保持不变。

![HQ 方案的模式、每周定时和节点选择](images/performance-plan.jpg)

## 原生执行与资源使用

- 普通探测器继续以服务账户运行。独立的完整执行器通过 HTTPS 下载[固定版本的 HQ 脚本](https://github.com/xykt/HardwareQuality/blob/55af322f1f2c0b4f2aac15b7c473748f4a036d80/hardware.sh)，校验 SHA-256 后在专用目录执行。只接受预设模式和超时，不接受面板传入的脚本、命令、下载地址或路径。
- 标准模式执行 `bash hardware.sh -y -d <任务目录> -o <报告.json>`。HQ 自行检查并按需安装跑分工具，安装的软件会保留。无需开启探测器自动更新，也不再等待每小时维护任务。Blackwhite 不再根据内存门槛跳过 Geekbench 5、Sysbench 或 fio。
- 内存紧张时，HQ 会根据虚拟化类型、现有 Swap 和磁盘空间判断能否创建临时 Swap，并负责清理。容器不支持 Swap、磁盘空间不足或外部服务不可达时仍可能只有部分结果。请避开高峰期，尤其是小内存和共享磁盘节点。
- 同一节点同时只领取一份 HQ 任务。重叠触发会合并，手动队列有效期 10 分钟。禁用方案会停止派发，探测器收到取消通知后终止任务。
- HQ 会向 Geekbench 提交跑分，并通过 HTTP 向 `upload.check.place` 上传硬件报告。报告可能包含设备和网络信息。关闭 Blackwhite 访客展示无法关闭上游上传。

## 查看和保存报告

管理员可从首页卡片「完整报告」、节点详情「性能 → HQ 原始报告」或管理页「最近一次 HQ 检测 → 查看报告」进入。支持选择轮次、点击图片缩放、打开上游原报告、浏览及下载终端文本和 JSON。旧版已存成绩保留，从新版首次运行开始保存原始报告。

每台节点单独保存最近 32 份报告，最多展示 90 天，写入新报告时清理过期文件。终端文本保留最后 32,000 个字符，原始 JSON 和 SVG 快照分别限制在 128 KiB 和 192 KiB。上游图片不可用时仍可查看本地文本和 JSON。报告入口和原文仅对管理员开放，首页不加载原始文件。

## 成绩和访问范围

- 每台节点最多保留 256 份有效成绩，首页和详情读取近 90 天的数据。没有有效成绩时明确显示暂无评分。检测失败会更新管理页诊断，仍可查看上次有效成绩和时间。
- 综合分、CPU、GPU、内存、磁盘的分数及分位直接读取 HQ 的 `Benchmark` 字段。详情展示 Geekbench 5 单核与多核、内存读写与延迟、fio 吞吐与 IOPS 等。趋势按脚本版本和模式隔离，综合分还按参与评分的分项区分。缺少 CPU、内存或磁盘的报告标记为部分实测，不进入综合榜，保留已有分项成绩。
- 访客展示默认关闭。公开后仅可读取方案范围内、在 Komari 中公开的节点摘要和趋势。插件不会通过这些公开接口返回原始日志、设备序列号、IP 或单台设备的 Geekbench 链接。
- `/performance` 提供节点 HQ 天梯。Spare Cores 独立提供 CPU 型号单核参考，使用匹配型号的 Gzip 1 中位数，不参与 HQ 评分，也不会触发 VPS 执行其他测试。

![性能天梯中的演示数据和 CPU 型号参考入口](images/performance-ranking.jpg)

## 参考库更新与署名

插件随包提供本地快照。启用观测且打开自动更新后，面板每 24 小时检查一次。插件核对 GitHub Actions 发布提交的验证状态、内容摘要、结构和覆盖范围，再替换缓存。检查失败时保留可用版本，约一小时后重试。面板需要能访问 `api.github.com` 和 `raw.githubusercontent.com`。各 VPS 无需下载参考库。

数据来自 [Spare Cores Inspector Data](https://github.com/SpareCores/sc-inspector-data)，经过筛选、去重、归一化和汇总。原始数据与本项目派生的参考库均依 [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) 许可分发，见 [Spare Cores 数据说明](https://docs.sparecores.com/data/)。快照记录源提交和日期，天梯显示参考库日期。每个提供商、实例规格和已识别型号的组合在每项基准中计一次，重复记录取中位数。缺少可信型号的云实例可贡献有效跑分，不计入型号榜。

[自动构建任务](https://github.com/imperatorwuming/komari-theme-blackwhite/actions/workflows/performance-data.yml)每天 UTC 04:37 检查上游。构建器只读取 Git 数据，按成功状态、任务定义和基准版本筛选。上游更换工作负载时须先审核新定义，避免把新旧数据混排。维护者可以用下面的命令重建快照。

```sh
git clone --depth=1 --no-checkout https://github.com/SpareCores/sc-inspector-data.git .cache/inspector
python3 scripts/build-spare-cores.py .cache/inspector network-observatory/plugin/src/spare-cores.json
```
