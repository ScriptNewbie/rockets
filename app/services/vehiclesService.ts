import { getOne } from "./APIClient";

export interface Vehicle {
  id: number;
  name: string;
  slug: string;
}

export const getVehicle = async (slug: string): Promise<Vehicle | null> => {
  const vehicle = await getOne<Vehicle>(
    `vehicles/${encodeURIComponent(slug)}`,
    86400,
  );
  // The endpoint also resolves numeric ids; only accept exact slugs.
  return vehicle?.slug === slug ? vehicle : null;
};
