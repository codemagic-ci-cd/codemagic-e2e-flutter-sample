import type { E2EConfig } from 'e2e';
import { mobile } from '@e2e-dev/mobile';
import { claudeCode } from '@e2e-dev/acp';
import { gateway } from 'ai';

// The applicationId (Android) and bundle identifier (iOS) of the Flutter app.
const app = { bundleId: 'io.codemagic.samples.beanline' };

export default {
  // Agent steps call this model through the Vercel AI Gateway, which reads
  // AI_GATEWAY_API_KEY. Locator-only tests need no key, and verified agent
  // steps replay from the committed cache in .e2e/cache without a model call.
  // The agent keeps one name, so a recording made with either model replays
  // with the other. E2E_AGENT=claude-code runs agent steps on your local Claude
  // Code login instead of the gateway, which needs no API key.
  agents: {
    default:
      process.env.E2E_AGENT === 'claude-code'
        ? { executor: claudeCode({ model: 'sonnet' }) }
        : {
            model: gateway('openai/gpt-6-luna-fast'),
            system: 'You are a thorough QA agent for a coffee ordering app. Verify every outcome.',
          },
  },
  targets: [
    {
      name: 'ios',
      // CI passes the UDID of a simulator on a pinned iOS runtime.
      engine: mobile({ platform: 'ios', device: process.env.E2E_IOS_DEVICE }),
      app,
    },
    {
      name: 'android',
      // Optional: the serial of the emulator to use when more than one is running.
      engine: mobile({ platform: 'android', device: process.env.E2E_ANDROID_DEVICE }),
      app,
    },
  ],
  // CI replays the committed recordings and never writes. The record-cache
  // workflow sets E2E_RECORD_CACHE to make a new recording.
  cache: process.env.E2E_RECORD_CACHE ? { mode: 'read-write' } : undefined,
  workers: 1,
} satisfies E2EConfig;
