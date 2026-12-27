import type { CapacitorConfig } from '@capacitor/cli';

const config: CapacitorConfig = {
  appId: 'com.essence.mylifeos',
  appName: 'My Life OS',
  webDir: 'dist',
  ios: {
    contentInset: 'automatic',
    backgroundColor: '#f2e4d4',
    allowsLinkPreview: false
  }
};

export default config;
