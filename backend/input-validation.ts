/** Runtime request validation shared by the AppDeploy API routes and tests. */

export function isWorkspaceData(value: unknown): value is Record<string, unknown> {
  return value !== null && typeof value === 'object' && !Array.isArray(value);
}

export function isSupportedImagePayload(content: unknown, contentType: unknown, maxLength: number): content is string {
  if (typeof content !== 'string' || content.length === 0 || content.length > maxLength) return false;
  if (typeof contentType !== 'string' || !['image/jpeg', 'image/png', 'image/webp'].includes(contentType)) return false;
  return /^[A-Za-z0-9+/]+={0,2}$/.test(content) && content.length % 4 === 0;
}

export function isOwnedMediaPath(path: unknown, userId: string): path is string {
  if (typeof path !== 'string' || path.length === 0) return false;
  const prefix = `scrapbook/${userId}/`;
  return path.startsWith(prefix) && !path.includes('..') && !path.includes(String.fromCharCode(92));
}
