import { existsSync, readdirSync } from 'node:fs';
import { test } from '@e2e-dev/mobile';
import { expect } from 'e2e';
import { CODE, EMAIL } from './fixtures';

// An agent step calls the model once and records what it did in .e2e/cache.
// With that recording committed, CI replays the step without a model call or
// a key. The test is skipped only when there is neither a key nor a recording.
const recorded = existsSync('.e2e/cache') && readdirSync('.e2e/cache').length > 0;
const hasModel = process.env.AI_GATEWAY_API_KEY || process.env.E2E_AGENT === 'claude-code';
const skip = hasModel || recorded ? false : 'set AI_GATEWAY_API_KEY to run agent tests';

test('the agent orders a coffee', { skip }, async ({ app, agent, screen }) => {
  await app.open();
  await screen.getByTestId('email').fill(EMAIL);
  await screen.getByTestId('send-code').tap();
  await screen.getByTestId('code').fill(CODE);
  await screen.getByTestId('verify').tap();
  await expect(screen.getByTestId('welcome')).toBeVisible();

  // The agent finds its own way through the menu and the cart.
  await agent.act('add one cold brew to the cart, open the cart and place the order');

  // This check confirms the step, so its actions are recorded. It reads the
  // screen with a locator, not the model, so it also runs without a key.
  await expect(screen.getByTestId('order-confirmation')).toBeVisible();
});
