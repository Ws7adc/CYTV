import type { Metadata, Viewport } from 'next';
import './globals.css';
import { Providers } from '@/components/providers';

export const metadata: Metadata = {
  title: {
    default: 'CYTV - 免费在线视频搜索与观看平台',
    template: '%s - CYTV',
  },
  description:
    'CYTV 是一个免费的在线视频搜索平台，无广告、安全，由用户自行配置公开视频源，无需注册即可使用。',
  manifest: '/manifest.webmanifest',
  // CYTV 品牌「CY」标志导出的多尺寸图标 + 根目录 favicon.ico 兜底。
  // 只声明单张 512 时，抓取端只能拿大图缩放，小尺寸下易糊、看起来「没填满」。
  icons: {
    icon: [
      { url: '/favicon.ico?v=blue2', sizes: '48x48' },
      { url: '/icons/icon-96.png?v=blue2', sizes: '96x96', type: 'image/png' },
      { url: '/icons/icon-192.png?v=blue2', sizes: '192x192', type: 'image/png' },
      { url: '/icons/icon-512.png?v=blue2', sizes: '512x512', type: 'image/png' },
    ],
    apple: [{ url: '/icons/apple-touch-icon.png?v=blue2', sizes: '180x180', type: 'image/png' }],
  },
};

export const viewport: Viewport = {
  themeColor: '#e1f3ff',
  width: 'device-width',
  initialScale: 1,
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="zh-CN" suppressHydrationWarning>
      <head>
        {/* 首屏前同步主题，避免亮暗闪烁 */}
        <script
          dangerouslySetInnerHTML={{
            __html:
              "(function(){try{var t=localStorage.getItem('cytv-theme')||'light';var d=t==='dark'||(t==='system'&&window.matchMedia('(prefers-color-scheme: dark)').matches);document.documentElement.classList.toggle('dark',d);}catch(e){}})()",
          }}
        />
      </head>
      <body>
        <Providers>{children}</Providers>
      </body>
    </html>
  );
}
