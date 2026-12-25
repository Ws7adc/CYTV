# CYTVZ

基于开源项目 [LibreTV](https://github.com/LibreSpark/LibreTV)（AGPL-3.0）定制的在线视频聚合搜索与观看平台。技术栈：Next.js 15（App Router）+ TypeScript + Tailwind CSS，播放内核 ArtPlayer + hls.js，支持亮暗双主题与 PWA。

> **空壳版声明**：本仓库**不内置、不预置任何采集站、频道源或视频文件**。使用者需自行添加合法公开的数据源，内容合法性由对应数据源负责。

## 功能

- **聚合搜索**：多采集站服务端并行搜索，同名影片合并为一张卡片
- **HLS 播放**：ArtPlayer + hls.js，换源测速、跳过片头/片尾、自动连播、倍速、快捷键
- **直播 / IPTV**：M3U 订阅解析、EPG 节目单、频道收藏
- **本地数据**：观看历史与播放进度存于浏览器 IndexedDB，不上传服务器
- **安全**：访问密码鉴权、服务端代理、SSRF 防护

## 快速开始

需要 Node.js 18+。

```bash
npm install
PASSWORD=你的密码 npm run build
PASSWORD=你的密码 npm start    # 默认监听 8080
```

Docker 部署：先在 `.env` 中设置 `PASSWORD`，然后执行 `docker compose up -d --build`。

**首次使用**：进入「设置 → 源管理 → 点播源 → 添加 API」，填写 Apple CMS 采集接口（格式 `https://example.com/api.php/provide/vod`），勾选启用后即可搜索；也可在「数据源订阅」中填入一份源列表 JSON 链接批量导入。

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
