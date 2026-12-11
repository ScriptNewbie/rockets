import LaunchCountdown from "@/app/components/launchCountdown";
import LaunchDate from "@/app/components/launchDate";
import { Launch } from "@/app/services/launchesService";

export function LaunchDateWithCountdown({ launch }: { launch: Launch }) {
  const date = new Date(launch.timing.sortDate);
  return (
    <span>
      <LaunchDate date={date} />{" "}
      {!launch.hasLaunched && (
        <>
          (<LaunchCountdown date={date} />)
        </>
      )}
    </span>
  );
}
