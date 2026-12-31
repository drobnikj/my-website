/**
 * Requests to /admin/* endpoints. The API key is kept for the browser tab only.
 * Behind Cloudflare Access no key is needed, the session cookie is enough.
 */
const STORAGE_KEY = 'admin-api-key';

export function setAdminKey(key: string): void {
  sessionStorage.setItem(STORAGE_KEY, key);
}

export class AdminApiError extends Error {
  status: number;

  constructor(message: string, status: number) {
    super(message);
    this.status = status;
  }
}

export async function adminFetch(url: string, init: RequestInit = {}): Promise<Response> {
  const headers = new Headers(init.headers);
  const key = sessionStorage.getItem(STORAGE_KEY);
  if (key) headers.set('Authorization', `Bearer ${key}`);

  const response = await fetch(url, { ...init, headers });
  if (!response.ok) {
    const body = await response.json().catch(() => null);
    const message = body?.details?.join(', ') || body?.error || `Request failed (${response.status})`;
    throw new AdminApiError(message, response.status);
  }
  return response;
}
