import type { MetadataRoute } from 'next';

export default function manifest(): MetadataRoute.Manifest {
  return {
    name: 'CYTV - 免费在线视频搜索与观看平台',
    short_name: 'CYTV',
    description: '免费在线视频搜索与观看平台（不内置片源）',
    start_url: '/',
    display: 'standalone',
    background_color: '#e1f3ff',
    theme_color: '#e1f3ff',
    icons: [
      {
        src: '/icons/icon-192.png?v=blue2',
        sizes: '192x192',
        type: 'image/png',
        purpose: 'any',
      },
      {
        src: '/icons/icon-512.png?v=blue2',
        sizes: '512x512',
        type: 'image/png',
        purpose: 'any',
      },
    ],
  };
}
