# CYTV

> 蓝白清爽风格 · 免费开源 · 本地一键部署的在线视频聚合播放器

[![License: AGPL-3.0](https://img.shields.io/badge/License-AGPL--3.0-blue.svg)](./LICENSE)
[![Next.js 15](https://img.shields.io/badge/Next.js-15-1e60af.svg)](https://nextjs.org)
[![TypeScript](https://img.shields.io/badge/TypeScript-5.x-1e60af.svg)](https://www.typescriptlang.org)
[![Windows 一键部署](https://img.shields.io/badge/Windows-One--Click-1e60af.svg)](#windows-一键部署)

基于开源项目 [LibreSpark/LibreTV](https://github.com/LibreSpark/LibreTV)（AGPL-3.0）定制的本地视频聚合搜索与观看平台：多源聚合、HLS 播放、直播 IPTV、观看历史本地存储，蓝白主题 + 定制 CY 图标，装在自己电脑上就能用。

---

## 一键部署到你的电脑

### 用 WorkBuddy 一句话部署（推荐）

把下面这段复制发给 WorkBuddy，它会自动从 GitHub 拉下 CYTV、装好依赖并生成桌面快捷方式：

```text
请帮我把 GitHub 上的 CYTV（https://github.com/Ws7adc/CYTV）部署到我这台电脑，并生成桌面快捷方式。
用 PowerShell 运行：irm https://raw.githubusercontent.com/Ws7adc/CYTV/main/install.ps1 | iex
若提示脚本被禁止执行，先运行 Set-ExecutionPolicy -Scope Process Bypass -Force；若 raw 链接连不上，就从仓库页面下载 install.ps1 或源码 zip 本地运行。
装完后验证 http://127.0.0.1:8080 可用（密码 123456），告诉我如何启动。CYTV 是空壳版，不要自行添加第三方片源。
```

### Windows 一键部署

按 `Win + R` 输入 `powershell` 回车，把下面这一行复制进去回车，等它自动装完即可（会自动下载源码、Node.js、装依赖、构建、生成桌面快捷方式 `CYTV.lnk` 并打开浏览器）：

```powershell
irm https://raw.githubusercontent.com/Ws7adc/CYTV/main/install.ps1 | iex
```

> 想改密码或端口：装完后编辑安装目录下的 `start-cytv.bat`，把 `set "PASSWORD=123456"` 和 `set "PORT=8080"` 改掉，再双击桌面图标。
>
> 如果提示脚本被禁止执行，先用这条：`Set-ExecutionPolicy -Scope Process Bypass -Force; irm https://raw.githubusercontent.com/Ws7adc/CYTV/main/install.ps1 | iex`
>
> 网络访问 raw.githubusercontent.com 不通时，先手动下载 [install.ps1](./install.ps1)，右键「使用 PowerShell 运行」。

部署完成后：

- 桌面图标：**CYTV.lnk**（以后双击它就能启动，不用敲命令）
- 访问地址：`http://127.0.0.1:8080`
- 默认密码：`123456`（改密码：编辑安装目录下的 `start-cytv.bat` 里的 `set "PASSWORD=123456"`）
- 安装目录：默认 `%USERPROFILE%\CYTV`

### macOS / Linux 一键部署

```bash
curl -fsSL https://raw.githubusercontent.com/Ws7adc/CYTV/main/install.sh | bash
```

需要本机已安装 Node.js 18+；装完后执行 `~/CYTV/start-cytv.sh` 启动。

---

## 功能亮点

- **蓝白定制外观**：浅冰蓝 + 纯白 + 品牌蓝，专属 CY 图标，支持亮色 / 深色主题切换与 PWA 安装
- **聚合搜索**：多个数据源服务端并行搜索，同名影片自动合并为一张卡片
- **流畅播放**：ArtPlayer + hls.js，支持换源测速、跳过片头片尾、自动连播、倍速与快捷键
- **直播 / IPTV**：M3U 订阅解析、EPG 节目单、频道收藏
- **隐私友好**：历史记录与播放进度存在浏览器本地，不上传任何服务器；无内嵌广告、无需注册
- **安全**：访问密码鉴权、服务端代理转发、SSRF 防护

> **空壳版声明**：本仓库**不内置、不预置任何采集站、频道源或视频文件**。使用者需自行添加合法公开的数据源，内容合法性由对应数据源负责。

## 首次使用：添加片源

打开「**设置 → 源管理 → 点播源 → 添加 API**」，填一个名称，API 地址填 Apple CMS 采集接口（格式 `https://example.com/api.php/provide/vod`），保存并勾选启用即可搜索；也可以在「数据源订阅」里填入源列表 JSON 链接批量导入。

## 手动部署

需要 Node.js 18+：

```bash
npm install
PASSWORD=你的密码 npm run build
PASSWORD=你的密码 npm start    # 默认监听 8080
```

Docker 部署：先在 `.env` 中设置 `PASSWORD`，再执行 `docker compose up -d --build`。

## 常用环境变量

| 变量 | 说明 |
| --- | --- |
| `PASSWORD` | 必填，访问密码 |
| `PROXY_SECRET` | 会话/代理签名密钥，多实例部署建议设置 |
| `PORT` | 监听端口，默认 8080 |
| `DEFAULT_SOURCES` | 预置点播源（JSON 数组），默认留空 |
| `DEFAULT_SUBSCRIPTIONS` | 预置数据源订阅（JSON 数组），默认留空 |

完整变量说明见 [上游配置文档](https://libretv.is-an.org/wiki/Configuration.html) 与 [README.upstream.md](./README.upstream.md)。

## 开源协议与致谢

本项目采用 **AGPL-3.0-or-later**，完整协议见 [LICENSE](./LICENSE)。

核心代码来自 [LibreSpark/LibreTV](https://github.com/LibreSpark/LibreTV)，版权归原作者及贡献者所有。按 AGPL-3.0 要求，本仓库公开全部源码并保留原始版权与协议声明；若基于本项目对外提供网络服务，也必须向用户提供完整对应源码。

## 免责声明

本项目不存储、不制作、不分发任何视频内容，仅提供第三方公开接口的聚合与播放能力。请仅接入你有权使用的来源，并遵守所在地区的法律法规。
