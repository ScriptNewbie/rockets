"use server";
import { Provider } from "./providersService";
import { Vehicle } from "./vehiclesService";
import { getList, getOne } from "./APIClient";

const REVALIDATE_SECONDS = 10;

// Shapes below mirror the Rockets API payload (only the fields we use).

export type LaunchResult =
  | "NOT_SET"
  | "SUCCESS"
  | "FAILURE"
  | "PARTIAL_FAILURE"
  | "IN_FLIGHT_ABORT";

interface Region {
  code: string;
  name: string;
}

export interface Launch {
  id: number;
  slug: string;
  name: string;
  result: LaunchResult;
  hasLaunched: boolean;
  timing: { sortTimestamp: number; sortDate: string };
  launchDescription: string | null;
  provider: Provider;
  vehicle: Vehicle;
  pad: {
    id: number;
    name: string;
    location: {
      id: number;
      name: string;
      country: Region | null;
      state: Region | null;
    };
  };
  missions: { id: number; name: string; description: string | null }[];
}

interface Query {
  vehicleSlug?: string;
  providerSlug?: string;
}

export const getLaunch = async (slug: string): Promise<Launch | null> => {
  return getOne<Launch>(
    `launches/${encodeURIComponent(slug)}`,
    REVALIDATE_SECONDS,
  );
};

const getLaunches = async (
  scope: "upcoming" | "past",
  query: Query,
): Promise<Launch[]> =>
  getList<Launch>(
    `launches/${scope}`,
    { providerSlug: query.providerSlug, vehicleSlug: query.vehicleSlug },
    REVALIDATE_SECONDS,
  );

/** Upcoming launches, soonest first. */
export const getFutureLaunches = async (query: Query = {}) =>
  getLaunches("upcoming", query);

/** Past launches, most recent first. */
export const getPastLaunches = async (query: Query = {}) =>
  getLaunches("past", query);
