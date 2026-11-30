/**
 * Dated dinner sailings for the Mermaid Spirit dinner cruise.
 *
 * Source: Rezdy product P1D0SB ("Gold Coast: Chef's Table Dinner, Flavours of
 * Australia"), read 30 November 2026. The same sessions are shared with PM17Y1
 * and PGDRFC. Each sailing is 6:00 PM to 8:00 PM with boarding from 5:30 PM.
 * Rezdy shows no lunch sessions, so there is no lunch list here.
 *
 * A sailing stays on the page until the end of its own day in Gold Coast time,
 * then drops off by itself. When the list is empty the page goes back to the
 * "Currently unavailable" notice, so nobody has to remember to take the dates
 * down. The route that uses this revalidates hourly (`revalidate` in
 * `app/buffet-dinner-and-lunch-cruise/page.tsx`), so a date drops within about
 * an hour of midnight on the day after the sailing.
 *
 * To add or remove a sailing, edit DINNER_SAILINGS. Nothing else needs to
 * change.
 */

export interface DinnerSailing {
  /** Local date of the sailing on the Gold Coast, YYYY-MM-DD. */
  date: string;
  weekday: string;
  day: number;
  month: string;
}

export const DINNER_SAILINGS: DinnerSailing[] = [
  { date: '2026-12-12', weekday: 'Saturday', day: 12, month: 'December' },
  { date: '2026-12-19', weekday: 'Saturday', day: 19, month: 'December' },
];

/** Queensland keeps AEST all year (UTC+10, no daylight saving). */
const GOLD_COAST_UTC_OFFSET_MS = 10 * 60 * 60 * 1000;

/** Today's date on the Gold Coast as YYYY-MM-DD. */
export function goldCoastToday(now: Date = new Date()): string {
  return new Date(now.getTime() + GOLD_COAST_UTC_OFFSET_MS).toISOString().slice(0, 10);
}

/** Sailings whose day has not yet passed on the Gold Coast, in date order. */
export function upcomingDinnerSailings(
  now: Date = new Date(),
  sailings: DinnerSailing[] = DINNER_SAILINGS,
): DinnerSailing[] {
  const today = goldCoastToday(now);
  return sailings
    .filter((s) => s.date >= today)
    .sort((a, b) => a.date.localeCompare(b.date));
}

function joinWithAnd(parts: string[]): string {
  if (parts.length <= 1) return parts.join('');
  return `${parts.slice(0, -1).join(', ')} and ${parts[parts.length - 1]}`;
}

/**
 * "Saturday 12 and Saturday 19 December", or "12 and 19 December" with
 * `weekday: false`. Returns null when there is nothing to show.
 */
export function formatSailingDates(
  sailings: DinnerSailing[],
  { weekday = true }: { weekday?: boolean } = {},
): string | null {
  if (sailings.length === 0) return null;
  const dayText = (s: DinnerSailing) => (weekday ? `${s.weekday} ${s.day}` : `${s.day}`);
  const oneMonth = sailings.every((s) => s.month === sailings[0].month);
  if (oneMonth) return `${joinWithAnd(sailings.map(dayText))} ${sailings[0].month}`;
  return joinWithAnd(sailings.map((s) => `${dayText(s)} ${s.month}`));
}
