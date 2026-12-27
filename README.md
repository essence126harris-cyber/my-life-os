# My Life OS

Private source repository for the My Life OS productivity application.

## Current application

- React 19 + Vite 8 + TypeScript
- AppDeploy backend for authenticated workspace storage and media
- Apple and Google sign-in configured in the AppDeploy login screen
- PWA manifest and service worker included
- Production app: https://my-life-os-hxthpl.v2.appdeploy.ai/

## Repository scope

This repository is exclusively for My Life OS. It is separate from the user's trading-bot repositories.

The source snapshot was copied from the existing production AppDeploy snapshot. The copy does not change or redeploy the live application.

## Local development

Install dependencies with the package manager of your choice, then run:

```sh
npm install
npm run dev
npm run build
```

The backend uses `@appdeploy/sdk` and the frontend uses `@appdeploy/client`, which are provided by the AppDeploy build environment. A plain local build may require the platform's package resolution and environment setup.

## Native migration

See [docs/NATIVE_IOS_MIGRATION.md](docs/NATIVE_IOS_MIGRATION.md) for verified SDK constraints and the staged iPhone/iPad plan.

See [docs/RELEASE_CHECKLIST.md](docs/RELEASE_CHECKLIST.md) for acceptance gates.

## Safety

- Do not deploy to production without explicit approval.
- Do not overwrite production user data during migration.
- Preserve the existing React app and backend until a replacement is tested.
- Never commit secrets, tokens, user workspace exports, or private credentials.
