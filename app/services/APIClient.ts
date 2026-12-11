// Thin client for the Rockets API (https://api.rockets.zttw.it/docs), a REST
// abstraction over RocketLaunch.Live. The base URL is configurable so the API
// can be self-hosted; the API key is a RocketLaunch.Live key passed through.

const DEFAULT_API_URL = "https://api.rockets.zttw.it";

// Lists are fetched as a single page of this size, the API maximum (the
// previous RocketLaunch.Live API also returned 25 per request).
const PAGE_SIZE = 25;

interface ItemResponse<T> {
  data: T;
}

interface ListResponse<T> {
  data: T[];
}

type SearchParams = Record<string, string | number | undefined>;

const baseUrl = (process.env.API_URL || DEFAULT_API_URL).replace(/\/+$/, "");
const apiKey = process.env.API_KEY || "";

const buildUrl = (path: string, searchParams: SearchParams = {}): string => {
  const params = new URLSearchParams();
  for (const [key, value] of Object.entries(searchParams)) {
    if (value !== undefined) params.set(key, String(value));
  }
  const query = params.toString();
  return `${baseUrl}/v1/${path}${query ? `?${query}` : ""}`;
};

const request = async <T>(
  path: string,
  searchParams: SearchParams,
  revalidate: number | undefined,
): Promise<T | null> => {
  const url = buildUrl(path, searchParams);
  try {
    const response = await fetch(url, {
      headers: {
        Authorization: `Bearer ${apiKey}`,
        Accept: "application/json",
      },
      next: { revalidate },
    });
    if (response.status === 404) return null;
    if (!response.ok) {
      console.error(`API request failed: ${response.status} ${path}`);
      return null;
    }
    return (await response.json()) as T;
  } catch (error) {
    console.error(`API request failed: ${path}`, error);
    return null;
  }
};

/** Fetches a single resource. Returns null when it doesn't exist or on error. */
export const getOne = async <T>(
  path: string,
  revalidate?: number,
): Promise<T | null> => {
  const response = await request<ItemResponse<T>>(path, {}, revalidate);
  return response?.data ?? null;
};

/** Fetches the first page (25 items) of a list endpoint. Empty on error. */
export const getList = async <T>(
  path: string,
  searchParams: SearchParams = {},
  revalidate?: number,
): Promise<T[]> => {
  const response = await request<ListResponse<T>>(
    path,
    { ...searchParams, limit: PAGE_SIZE },
    revalidate,
  );
  return response?.data ?? [];
};
