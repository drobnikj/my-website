/** Turn a stored R2 key into a public URL. Inline data: URLs are returned unchanged. */
export function toImageUrl(value: string): string {
  return value.startsWith('data:') ? value : `/api/images/${value}`;
}
