import { test } from '@e2e-dev/mobile';
import { expect } from 'e2e';
import { CODE, EMAIL } from './fixtures';

test('rejects an invalid email', async ({ app, screen }) => {
  await app.open();

  await screen.getByTestId('email').fill('not-an-email');
  await screen.getByTestId('send-code').tap();

  await expect(screen.getByTestId('email-error')).toHaveText('enter a valid email.');
});

test('rejects a wrong code', async ({ app, screen }) => {
  await app.open();
  await screen.getByTestId('email').fill(EMAIL);
  await screen.getByTestId('send-code').tap();

  await screen.getByTestId('code').fill('000000');
  await screen.getByTestId('verify').tap();

  await expect(screen.getByTestId('code-error')).toHaveText('that code is not right.');
});

test('signs in with an emailed code and signs out', async ({ app, screen }) => {
  await app.open();
  await screen.getByTestId('email').fill(EMAIL);
  await screen.getByTestId('send-code').tap();
  await screen.getByTestId('code').fill(CODE);
  await screen.getByTestId('verify').tap();

  await expect(screen.getByTestId('welcome')).toHaveText('hi, Ada');

  await screen.getByTestId('sign-out').tap();

  await expect(screen.getByTestId('send-code')).toBeVisible();
});
