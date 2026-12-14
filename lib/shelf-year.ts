import type { MediaItem } from "./sample-data";

// Mirrors public.shelf_year_for() in scripts/add-shelf-year.sql.
// Everything shelved before 2026-12-14 (US Eastern) is the 2026 archive; anything from then
// to the end of 2026 counts toward 2027; after that, the calendar year.
const EASTERN_OFFSET_MS = 5 * 60 * 60 * 1000;
const EARLY_2027_START = Date.parse("2026-12-14T00:00:00-05:00");
const EARLY_2027_END = Date.parse("2027-01-01T00:00:00-05:00");

export function shelfYearFor(value: string | number | Date): number {
  const time = new Date(value).getTime();
  if (!Number.isFinite(time)) return 0;
  if (time >= EARLY_2027_START && time < EARLY_2027_END) return 2027;
  return new Date(time - EASTERN_OFFSET_MS).getUTCFullYear();
}

/** Which year's shelf a book, film or game sits on. */
export function itemShelfYear(item: MediaItem): number {
  // Finished records go by their finish date, so a 2026 book finished in 2027 moves to 2027.
  if (item.status === "finished" && item.finishedAt) return shelfYearFor(item.finishedAt);
  if (item.shelfYear) return item.shelfYear;
  return shelfYearFor(item.finishedAt ?? item.updatedAt);
}

export function currentShelfYear() {
  return shelfYearFor(Date.now());
}
