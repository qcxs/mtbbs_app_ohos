<p align="center">
  <img src="assets/icon/app_icon.png" width="112" alt="MTBBS">
</p>

<h1 align="center">MTBBS · 鸿蒙版</h1>

<p align="center">
  <b>MT 论坛（Discuz）客户端的 HarmonyOS 独立版</b><br>
  只面向 Flutter-OH 构建（官方 Flutter 编不过本仓库）<br>
  论坛没有开放接口，所以它先把网页完整还原成结构化数据，再用原生界面读给你
</p>

<p align="center">
  <a href="https://github.com/qcxs/mtbbs_app_ohos/releases"><img src="https://img.shields.io/github/v/release/qcxs/mtbbs_app_ohos?label=release&color=3f7d5b" alt="release"></a>
  <a href="https://github.com/qcxs/mtbbs_app_ohos/releases"><img src="https://img.shields.io/github/downloads/qcxs/mtbbs_app_ohos/total?label=downloads&color=3f7d5b" alt="downloads"></a>
  <a href="https://github.com/qcxs/mtbbs_app_ohos/stargazers"><img src="https://img.shields.io/github/stars/qcxs/mtbbs_app_ohos?label=stars&color=3f7d5b" alt="stars"></a>
  <img src="https://img.shields.io/badge/platform-HarmonyOS%20%7C%20Flutter--OH-informational" alt="platform">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPLv3-blue" alt="license"></a>
</p>

<p align="center">
  <a href="https://qcxs.github.io/mtbbs_app_docs/"><b>用户手册</b></a> ·
  <a href="docs/ohos/02-从零部署指南.md">从零搭环境</a> ·
  <a href="docs/ohos/03-同步上游.md">同步上游</a> ·
  <a href="https://github.com/qcxs/mtbbs_app">上游主线（Android · Windows）</a> ·
  <a href="docs/01-概述与架构.md">架构文档</a>
</p>


## 这是什么

Discuz 论坛（主要是 **MT 论坛** `bbs.binmt.cc`，克米模板）的客户端。Discuz 没有开放 API，所以 `lib/api/` 干的是另一件事：**抓页面 → 解析成结构化数据 → 原生界面渲染**。

帖子正文走 `BBCode → BBCode2Html → flutter_widget_from_html`：一次转换生成 HTML，代码块 / 图片 / 公式 / 附件用**占位元素**交回 App 自己画。离线、重排版、编辑器实时预览都建立在"语义能双向还原"之上。

另外适配 **52 破解**（`www.52pojie.cn`）：能读、能评论、能发帖，但**不保证完全兼容**（GBK、模板与插件都不同）。

## 和上游的关系

本仓库是 [qcxs/mtbbs_app](https://github.com/qcxs/mtbbs_app) 的鸿蒙独立版：`lib/`、`assets/`、`test/`、`tool/`、`docs/` 取自上游并保持同步，平台差异只在下面这几处。

| | 上游 [mtbbs_app](https://github.com/qcxs/mtbbs_app) | 本仓库 |
|---|---|---|
| 平台 | Android + Windows（Linux 理论支持） | 仅 HarmonyOS（Flutter-OH） |
| `lib/` | 主线 | 上游文件**逐字一致**；鸿蒙 Dart 只写 `lib/ohos/` |
| 依赖 | 上游版本 | `pubspec.yaml` 末尾的 `dependency_overrides` 换成 OH fork，见 [docs/ohos/01](docs/ohos/01-环境与构建.md) §2 |
| 独有目录 | — | `ohos/`（原生工程）、`lib/ohos/`（鸿蒙 Dart）、`packages/`（Dart 插件）、`docs/ohos/` |
| 产物 | `.apk` / `.exe` | `.hap`（未签名包需自行签名后侧载） |

同步用**文件级镜像**（`robocopy /MIR` + 排除清单），不用 `git merge`；规则与停止条件见 [docs/ohos/03-同步上游.md](docs/ohos/03-同步上游.md)。

## 功能

**读**：导读（最新/热门/精华/抢沙发）、版块、帖子详情（代码块高亮与行号、表格自适应、图片画廊、公式）、评论/点评/评分、个人空间、圈子、排行榜、在线用户、小黑屋、RSS、站内搜索。

**写**：发帖、评论、回复、编辑（四种写操作共用一套编辑器）、评分、收藏、留言板、私信；工具栏可自定义，图片可粘贴上传，支持 Markdown → BBCode，草稿自动快照并支持多实例最小化。

**离线**：帖子自动缓存（默认 1 天）、离线副本永不过期、导出明文 JSON（格式冻结，可自己解析）。

**深度适配**：我的帖子 / 最近回复（可看**某个用户**的回复）、积分记录与积分分析、关注/粉丝、好友、收藏、浏览历史与稍后再看。

**消息**：私信气泡会话（乐观发送、失败重发）、全部提醒子类型、只读 header 的未读探测（不误置已读）。

**给 AI**：内置只读 MCP 服务，本机 AI 客户端可读版块/帖子/用户/草稿；解析实验室可让 AI 抓页试规则，但规则必须你在 App 里点「应用」才生效。

**兜底**：16 个页面可逐页回退内置浏览器；站点整体不对劲可一键全站降级，设置永远进得去。

**鸿蒙差异**：分享图走「另存为」（写相册的 `gal_ohos` 暂未启用，见 [docs/ohos/01](docs/ohos/01-环境与构建.md) §2）；应用流转（应用接续）由 Dart 插件 `packages/mtbbs_ohos_bridge` 自动注册，构建不需要 `--target`。

## 运行环境

| 组件 | 版本 |
|---|---|
| Flutter-OH SDK | `oh-3.44.9-dev`（Dart 3.12.2，fvm 管理，`.fvmrc` 已指定） |
| DevEco Studio / HarmonyOS SDK | DevEco 26.0 + API 26（`platformVersion 26.0.0`） |
| ohpm / hvigor / node | 26.0.0.630 / 6.26.4 / v24.14.1（用 DevEco 内置的，不要用系统 node） |
| hdc / JDK | 3.2.0f / 17 |

从零安装（环境变量、签名、首次出包）见 [docs/ohos/02-从零部署指南.md](docs/ohos/02-从零部署指南.md)。

## 从源码运行

```bash
fvm flutter pub get            # dependency_overrides 常驻生效，直接解析

fvm flutter analyze lib        # 静态检查
fvm flutter test               # 单测（test/ 按 lib/ 分域镜像）
fvm flutter test tool/api_probe_test.dart --dart-define=cmd=help   # 真实请求探针

fvm flutter devices
fvm flutter run -d <device-id>
```

## 打包与发布

包名变体（避免与卓易通里的上游 APK 冲突，三者可同机共存）：

| 变体 | 包名 | 构建方式 | 产物 |
|---|---|---|---|
| debug（默认） | `com.github.qcxs.mtbbs.ohos.debug` | 不传 `--flavor`（product `default`） | `entry-default-unsigned.hap` ~176 MB |
| 正式 | `com.github.qcxs.mtbbs.ohos` | `--flavor release` | `entry-release-unsigned.hap` ~39 MB |
| beta | `com.github.qcxs.mtbbs.ohos.beta` | `--flavor beta` | `entry-beta-unsigned.hap` ~42 MB |

```powershell
# 版本号 + 应用内更新源（发布包必做；不传 -Repo 的包不检查更新）
& .\scripts\version.ps1 ohos -Repo qcxs/mtbbs_app_ohos -Channel release

# 出包：模拟器 x64 / 真机 arm64；侧载分发加 --no-codesign
fvm flutter build hap --debug   --target-platform ohos-x64 --no-codesign
fvm flutter build hap --release --target-platform ohos-arm64 --no-codesign --flavor release `
  --dart-define-from-file=mtbbs_release.json

# 安装：未签名的包必须先在 DevEco 里签好
hdc install -r build\ohos\hap\entry-release-signed.hap
```

也可以在 Actions 里手动触发 **Build HAP**（`.github/workflows/build-hap.yml`）：`tag` 留空 = 只出 beta 测试包，填 `v1.0.0` = 构建并发布 Release。CI 只出**未签名** HAP（`MTBBS_ohos_<版本>_arm64.hap`），不接触华为账号与证书。完整流程与已知坑见 [docs/ohos/01-环境与构建.md](docs/ohos/01-环境与构建.md) §3。

## 文档

**面向用户**：[用户手册](https://qcxs.github.io/mtbbs_app_docs/)（VitePress 站点，含截图、设置地图、网页支持情况与设计理念；与上游共用）。

**面向开发 / AI**：入口是 [AGENTS.md](AGENTS.md) 的任务路由表。先读这三篇：

| 文档 | 内容 |
|---|---|
| [01-概述与架构](docs/01-概述与架构.md) | 分层、请求链路、渲染管线、图片缓存与 Referer |
| [02-开发规范](docs/02-开发规范.md) | API 三文件、命名、UI 约定、数据↔渲染边界 |
| [07-经验教训](docs/07-经验教训.md) | 编号索引 → `docs/lessons/*`，全部踩坑与诊断法 |

鸿蒙相关的五篇在这里：

| 文档 | 内容 |
|---|---|
| [ohos/01-环境与构建](docs/ohos/01-环境与构建.md) | 工具链、依赖 fork、包名变体、CI、已知坑 |
| [ohos/02-从零部署指南](docs/ohos/02-从零部署指南.md) | 从零搭鸿蒙构建环境 |
| [ohos/03-同步上游](docs/ohos/03-同步上游.md) | 上游合并手册（AI 照此执行） |
| [ohos/04-AI同步提示词](docs/ohos/04-AI同步提示词.md) | 交给 AI 的同步提示词 |
| [ohos/05-应用流转可行性调研](docs/ohos/05-应用流转可行性调研.md) | 应用接续的方案与落点 |

其余按需：03 UA 与解析 · 04 状态管理 · 06 编辑器 · 10 API 探针 · 12 写操作 · 17 MCP 服务端 · 20 人机验证 · 24 帖子缓存 · 27 跨站点会话 · 29 解析热替换 · 30 本地资料库与后台同步。

## 技术栈

Flutter + Dart · Dio + cookie_jar · GoRouter · Provider · sembast · cached_network_image · flutter_inappwebview · flutter_widget_from_html · highlight / re_highlight · markdown · flutter_math_fork · mcp_dart。完整依赖与"升级前必读的行为"见 `docs/09-依赖清单.md`；鸿蒙侧的覆盖清单（路径/版本/回退原因）见 [docs/ohos/01](docs/ohos/01-环境与构建.md) §2。

## 相关项目

- [qcxs/mtbbs_app](https://github.com/qcxs/mtbbs_app)：上游主线（Android + Windows），本仓库的 `lib/`、`assets/`、`test/`、`tool/`、`docs/` 来自它；去掉鸿蒙专属内容即可直接对照。
- [qcxs/mtbbs](https://github.com/qcxs/mtbbs)：MT 论坛移动端的油猴脚本与工具集合（[在线文档](https://qcxs.github.io/mtbbs/)、[MT Convert 互转工具](https://qcxs.github.io/mtbbs/mt-convert/)）。App 的 BBCode ⇄ HTML 方案就是从这里的 `require/Html2BBCode.js`、`require/BBCode2Html.js` 长出来的。
- `file_picker_harmonyos`、`flutter_qjs_next_ohos`：为鸿蒙补的独立插件仓库，由 `pubspec.yaml` 的 git 源接入。

## Fork 与自建

Fork 后按顺序改四处（细节见 `docs/03-UA与解析策略.md`、[docs/ohos/01](docs/ohos/01-环境与构建.md)）：

1. `lib/config/site_config.dart` 与 `assets/config/sites.json`：换成你的论坛；
2. `ohos/AppScope/app.json5` 的 `bundleName`：**必须改**，否则与原版应用冲突（同机装不上、也覆盖升级不了）；
3. 打包时 `-Repo <你的 owner/repo>`：让更新检查指向你自己的 Release；不发 Release 就别传（不会检查更新）；
4. 站点之间不通用：克米模板与标准 Discuz 的解析器不同，新站点可能需要补解析器（见 `docs/29`）。

> 通用功能请先提给[上游](https://github.com/qcxs/mtbbs_app)：本仓库只做鸿蒙适配，不新增特性——否则每次同步都要手工分辨哪些是"自己的改动"。

## 致谢

- **[flutter_widget_from_html](https://github.com/daohoangson/flutter_widget_from_html)**：正文渲染的地基。初版自编渲染树在嵌套上反复出错，现在是"它排版 + 我们画特殊件"。
- **[PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)**：版本号规则、GitHub Actions 发布与打包流程参考了它的实践。
- **HarmonyOS 社区**：[openharmony-tpc / openharmony-sig](https://gitcode.com/openharmony-tpc) 的插件分支与 [CPF-Flutter](https://gitcode.com/CPF-Flutter) 的 Flutter-OH SDK，是本仓库能跑起来的前提。
- **MT 论坛的几位朋友**：笑（[BBCode 语法总汇](https://bbs.binmt.cc/thread-161119-1-1.html)）、小白·马（[UBB 代码分享](https://bbs.binmt.cc/thread-79809-1-1.html)）、JiGuro（[超长嵌套大帖](https://bbs.binmt.cc/thread-167438-1-1.html)）——真实样本比自造用例管用。完整名单见 App「关于 → 特别感谢」，与 [用户手册·鸣谢](https://qcxs.github.io/mtbbs_app_docs/design/credits)。
- **DeepSeek API** 与 **Trae**：本项目大量开发、调试与文档工作的工具链。

## 许可

[GPLv3](LICENSE)。允许自由使用、修改与分发，但必须保留版权声明与仓库地址、以同等许可发布修改版并提供源代码。

本仓库是 [qcxs/mtbbs_app](https://github.com/qcxs/mtbbs_app) 的鸿蒙适配分支，版权与许可同样归属原作者；本项目是非官方客户端，与 Discuz 官方及 MT 论坛运营方无隶属关系；所有内容与账号归站点所有，App 只是阅读与提交的工具。
