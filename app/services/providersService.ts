import APIClient from "./APIClient";

export interface ProviderResponse {
  id: number;
  name: string;
  slug: string;
}

export type Provider = ProviderResponse;

const providersClient = new APIClient<Provider>("companies", 86400);

// The API's `companies` endpoint supports exact lookup by its native slug,
// which is the same slug it returns on every launch's `provider` object.
export const getProvider = async (slug: string): Promise<Provider | null> => {
  const { result } = await providersClient.get({ slug });
  const provider = result.find((candidate) => candidate.slug === slug);
  return provider ?? null;
};
