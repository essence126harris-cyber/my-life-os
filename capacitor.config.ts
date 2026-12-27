import type { CapacitorConfig } from '@capacitor/cli';

const config: CapacitorConfig = {
  appId: 'com.essence.mylifeos',
  appName: 'My Life OS',
  webDir: 'dist',
  server: {
    // Private native shell loads the existing authenticated production app.
    // This avoids duplicating AppDeploy-injected SDK dependencies in a local build.
    url: 'https://my-life-os-hxthpl.v2.appdeploy.ai',
    cleartext: false,
    allowNavigation: ['my-life-os-hxthpl.v2.appdeploy.ai', 'api-v2.appdeploy.ai']
  },
  ios: {
    contentInset: 'automatic',
    backgroundColor: '#f2e4d4',
    allowsLinkPreview: false
  }
};

export default config;
