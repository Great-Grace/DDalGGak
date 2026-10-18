// Deep-merges a translation over its English source: keeps only keys English has, and uses English
// wherever the translation is missing, empty, the wrong type, or an array of a different length.
export function withFallback(value, fallback) {
  if (Array.isArray(fallback)) {
    return Array.isArray(value) && value.length === fallback.length
      ? fallback.map((item, i) => withFallback(value[i], item))
      : fallback
  }
  if (fallback && typeof fallback === 'object') {
    const source = value && typeof value === 'object' && !Array.isArray(value) ? value : {}
    return Object.fromEntries(Object.entries(fallback).map(([key, item]) => [key, withFallback(source[key], item)]))
  }
  return typeof value === typeof fallback && value !== '' ? value : fallback
}
