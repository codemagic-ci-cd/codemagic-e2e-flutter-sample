import { test } from '@e2e-dev/mobile';
import { beforeEach, describe, expect } from 'e2e';
import { CODE, EMAIL } from './fixtures';

describe('ordering', () => {
  // Each test starts signed out, so every one signs in first.
  beforeEach(async ({ app, screen }) => {
    await app.open();
    await screen.getByTestId('email').fill(EMAIL);
    await screen.getByTestId('send-code').tap();
    await screen.getByTestId('code').fill(CODE);
    await screen.getByTestId('verify').tap();
    await expect(screen.getByTestId('welcome')).toBeVisible();
  });

  test('an empty cart says so', async ({ screen }) => {
    await screen.getByTestId('cart-button').tap();

    await expect(screen.getByTestId('cart-empty')).toBeVisible();
  });

  test('adds drinks and shows the total', async ({ screen }) => {
    await screen.getByTestId('add-espresso').tap();
    await screen.getByTestId('add-espresso').tap();
    await screen.getByTestId('add-flat-white').tap();
    await screen.getByTestId('cart-button').tap();

    await expect(screen.getByTestId('qty-espresso')).toHaveText('2');
    await expect(screen.getByTestId('qty-flat-white')).toHaveText('1');
    await expect(screen.getByTestId('cart-total')).toHaveText('$10.20');
  });

  test('places an order', async ({ screen }) => {
    await screen.getByTestId('add-cold-brew').tap();
    await screen.getByTestId('cart-button').tap();

    await screen.getByTestId('place-order').tap();

    await expect(screen.getByTestId('order-confirmation')).toHaveText('order #1042 is on its way');
  });
});
