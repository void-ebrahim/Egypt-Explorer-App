import test from "node:test";
import assert from "node:assert/strict";
import { canScheduleStop, isOpen, overlapsExistingStop } from "./planner.ts";

const place = (overrides = {}) => ({
  id: 1,
  price: 100,
  duration_hours: 2,
  open_time: "08:00",
  close_time: "17:00",
  category: "History",
  ...overrides,
});

test("a visit must fit inside the place opening hours", () => {
  assert.equal(isOpen(place(), "08:00"), true);
  assert.equal(isOpen(place(), "16:00"), false);
  assert.equal(isOpen(place({ open_time: "00:00", close_time: "00:00" }), "22:00"), true);
});

test("visits cannot overlap, while back-to-back visits are allowed", () => {
  const existing = [{ place: place({ duration_hours: 3 }), start_time: "08:00", cost: 200, note: null }];
  assert.equal(overlapsExistingStop(existing, place(), "10:30"), true);
  assert.equal(overlapsExistingStop(existing, place(), "11:00"), false);
});

test("the same validation enforces the daily budget, including fallback candidates", () => {
  const candidate = place({ price: 120 });
  assert.equal(canScheduleStop([], candidate, "09:00", 100, 0, 250, 2), true);
  assert.equal(canScheduleStop([], candidate, "09:00", 100, 500, 300, 2), false);
});

test("budget zero keeps the existing unlimited-budget behavior", () => {
  assert.equal(canScheduleStop([], place({ price: 10000 }), "09:00", 0, 0, 1, 20), true);
});
