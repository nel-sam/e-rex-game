// Very thin LIFF bridge. It does three things only: start LIFF, report whether
// the game runs inside LINE, and share a result. Only simple values cross
// between Dart and TypeScript. Caller: lib/platform/line/line_service_web.dart.
import liff from '@line/liff/core';
import IsApiAvailable from '@line/liff/is-api-available';
import IsInClient from '@line/liff/is-in-client';
import ShareTargetPicker from '@line/liff/share-target-picker';

liff.use(new IsInClient());
liff.use(new IsApiAvailable());
liff.use(new ShareTargetPicker());

/** Starts LIFF. Never asks for a login. Rejects if LIFF cannot start. */
export async function start(liffId: string): Promise<void> {
  await liff.init({ liffId, withLoginOnExternalBrowser: false });
}

/** True inside the LINE app. Call after start(). */
export function isInLine(): boolean {
  return liff.isInClient();
}

/** Opens LINE's share screen. Resolves to true if the player sent the message. */
export async function share(text: string): Promise<boolean> {
  if (!liff.isApiAvailable('shareTargetPicker')) return false;
  const result = await liff.shareTargetPicker([{ type: 'text', text }]);
  return result?.status === 'success';
}
