const configuredOrigin = import.meta.env.VITE_API_ORIGIN;

export const API_ORIGIN =
  configuredOrigin === undefined ? "http://localhost:8080" : configuredOrigin;

export function apiUrl(path) {
  const suffix = path.startsWith("/") ? path : `/${path}`;
  return `${API_ORIGIN}${suffix}`;
}

export function mediaUrl(url) {
  if (!url) return null;
  if (
    url.startsWith("http://") ||
    url.startsWith("https://") ||
    url.startsWith("data:") ||
    url.startsWith("blob:")
  ) {
    return url;
  }
  const cleanPath = String(url).replace(/\\/g, "/");
  const formattedPath = cleanPath.startsWith("/") ? cleanPath : `/${cleanPath}`;
  return `${API_ORIGIN}${formattedPath}`;
}
