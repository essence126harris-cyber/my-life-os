import type { CapacitorConfig } from '@capacitor/cli';

/**
 * Isolated local-bundle configuration for native iOS development.
 *
 * Use explicitly with:
 *   npx cap sync ios --config capacitor.config.native-dev.ts
 *   npx cap open ios --config capacitor.config.native-dev.ts
 *
 * Safety properties:
 * - No server.url: the WebView loads only the locally built webDir.
 * - No production host is allowlisted.
 * - A distinct appId prevents this development shell from replacing the
 *   production My Life OS installation on a device.
 * - This configuration does not change capacitor.config.ts.
 *
 * This scaffold intentionally does not configure authentication or a backend.
 * Those integrations must be added only against a dedicated non-production
 * environment after its origin and credentials have been verified.
 */
const config: CapacitorConfig = {
  appId: 'com.essence.mylifeos.dev',
  appName: 'My Life OS Dev',
  webDir: 'dist',
  ios: {
    contentInset: 'automatic',
    backgroundColor: '#f2e4d4',
    allowsLinkPreview: false
  }
};

export default config;
