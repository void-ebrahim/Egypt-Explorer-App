export type PlannerPlace = {
  id: number;
  price: number;
  duration_hours: number;
  open_time: string;
  close_time: string;
  category: string;
};

export type PlannerStop = {
  place: PlannerPlace;
  start_time: string;
  cost: number;
  note: string | null;
};

/** Convert a 24-hour clock string to decimal hours. */
export function toHours(time: string, isClosing = false): number {
  const [h, m] = time.split(":").map(Number);
  const value = h + m / 60;
  return isClosing && value === 0 ? 24 : value;
}

/** True if the full visit fits within the place's opening hours. */
export function isOpen(place: PlannerPlace, startTime: string): boolean {
  const start = toHours(startTime);
  const end = start + Number(place.duration_hours);
  return start >= toHours(place.open_time) && end <= toHours(place.close_time, true);
}

/** True when a proposed stop overlaps any stop already planned for this day. */
export function overlapsExistingStop(
  stops: PlannerStop[],
  place: PlannerPlace,
  startTime: string,
): boolean {
  const start = toHours(startTime);
  const end = start + Number(place.duration_hours);
  return stops.some((stop) => {
    const otherStart = toHours(stop.start_time);
    const otherEnd = otherStart + Number(stop.place.duration_hours);
    return start < otherEnd && otherStart < end;
  });
}

/** Apply the same open-hours, overlap, and budget checks to every candidate. */
export function canScheduleStop(
  stops: PlannerStop[],
  place: PlannerPlace,
  startTime: string,
  spent: number,
  budget: number,
  dailyBudget: number,
  travelers: number,
): boolean {
  if (!isOpen(place, startTime) || overlapsExistingStop(stops, place, startTime)) return false;
  const cost = Number(place.price) * travelers;
  return budget <= 0 || spent + cost <= dailyBudget;
}
