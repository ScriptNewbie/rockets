import { Launch, LaunchResult } from "../services/launchesService";

interface LaunchStatus {
  name: string;
  color: string;
}

const getLaunchStatus = (launch: Launch): LaunchStatus => {
  const statuses: Record<LaunchResult, LaunchStatus> = {
    NOT_SET: {
      name: launch.hasLaunched ? "Unknown" : "Waiting for launch",
      color: "blue-500",
    },
    FAILURE: { name: "Failure", color: "red-500" },
    SUCCESS: { name: "Success", color: "green-600" },
    PARTIAL_FAILURE: { name: "Partial failure", color: "orange-500" },
    IN_FLIGHT_ABORT: { name: "In-Flight Abort (Crewed)", color: "yellow-500" },
  };
  return statuses[launch.result] ?? statuses.NOT_SET;
};

export default getLaunchStatus;
