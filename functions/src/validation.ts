import { HttpsError } from 'firebase-functions/v2/https';

/** Returns a plain object for untyped callable input or an empty object. */
export function asRecord(value: unknown): Record<string, unknown> {
  if (typeof value === 'object' && value !== null && !Array.isArray(value)) {
    return value as Record<string, unknown>;
  }
  return {};
}

export function trimmedString(value: unknown): string {
  return typeof value === 'string' ? value.trim() : '';
}

export function optionalTrimmed(value: unknown): string | null {
  const text = trimmedString(value);
  return text.length > 0 ? text : null;
}

export function requireString(
  value: unknown,
  field: string,
  min: number,
  max: number,
): string {
  const text = trimmedString(value);
  if (text.length < min || text.length > max) {
    throw new HttpsError('invalid-argument', `${field} is invalid.`);
  }
  return text;
}

export function optionalString(
  value: unknown,
  field: string,
  max: number,
): string | null {
  const text = optionalTrimmed(value);
  if (text !== null && text.length > max) {
    throw new HttpsError('invalid-argument', `${field} is invalid.`);
  }
  return text;
}

export function requireInt(
  value: unknown,
  field: string,
  min: number,
  max: number,
): number {
  const num =
    typeof value === 'number'
      ? value
      : typeof value === 'string' && value.trim().length > 0
        ? Number(value)
        : Number.NaN;
  if (!Number.isInteger(num) || num < min || num > max) {
    throw new HttpsError('invalid-argument', `${field} is invalid.`);
  }
  return num;
}

export function requireOneOf<T extends string>(
  value: unknown,
  field: string,
  allowed: readonly T[],
): T {
  const text = trimmedString(value);
  if (!(allowed as readonly string[]).includes(text)) {
    throw new HttpsError('invalid-argument', `${field} is invalid.`);
  }
  return text as T;
}

export function requireId(value: unknown, field: string): string {
  const id = trimmedString(value);
  if (!/^[A-Za-z0-9_-]{1,128}$/.test(id)) {
    throw new HttpsError('invalid-argument', `${field} is invalid.`);
  }
  return id;
}

export function requireStringList(
  value: unknown,
  field: string,
  minItems: number,
  maxItems: number,
  maxItemLength: number,
): string[] {
  if (!Array.isArray(value) || value.length < minItems || value.length > maxItems) {
    throw new HttpsError('invalid-argument', `${field} is invalid.`);
  }
  const items = value.map((item) => {
    if (typeof item !== 'string') {
      throw new HttpsError('invalid-argument', `${field} is invalid.`);
    }
    const text = item.trim();
    if (text.length === 0 || text.length > maxItemLength) {
      throw new HttpsError('invalid-argument', `${field} is invalid.`);
    }
    return text;
  });
  if (new Set(items).size !== items.length) {
    throw new HttpsError('invalid-argument', `${field} contains duplicates.`);
  }
  return items;
}
