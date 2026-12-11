import { getOne } from "./APIClient";

export interface Provider {
  id: number;
  name: string;
  slug: string;
}

// Companies can be looked up by their native slug, the same slug returned on
// every launch's `provider` object.
export const getProvider = async (slug: string): Promise<Provider | null> =>
  getOne<Provider>(`companies/${encodeURIComponent(slug)}`, 86400);
