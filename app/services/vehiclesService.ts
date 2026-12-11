import APIClient from "./APIClient";

export interface Vehicle {
  id: number;
  name: string;
}

const vehiclesClient = new APIClient<Vehicle>("vehicles", 86400);

// The `vehicles` endpoint can't be queried by slug, but supports exact `id`.
export const getVehicle = async (id: number): Promise<Vehicle | null> => {
  if (!Number.isSafeInteger(id) || id <= 0) return null;
  const { result } = await vehiclesClient.get({ id: id.toString() });
  return result.find((vehicle) => vehicle.id === id) ?? null;
};
