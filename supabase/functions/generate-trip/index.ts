// =============================================================================
// Edge Function: generate-trip
// -----------------------------------------------------------------------------
// Called by the "Generate my trip" button.
//
// Request body (JSON):
//   { "destination": "Cairo & Luxor", "days": 3, "budget": 15000,
//     "travelers": 2, "startCity": "Cairo", "interests": ["History", "Culture"] }
//
// Response (JSON):
//   { "tripId": 12 }
//
// Algorithm (simple and step by step):
//   1. Read & validate the input.
//   2. Find which cities the user wants (from the destination text).
//   3. Load the places of those cities from the database.
//   4. Split the days between the cities.
//   5. For every day pick: morning place -> lunch -> afternoon place -> evening place
//      (best places first, only if open at that time, without going over the daily budget).
//   6. Save the trip, its days and its stops in the database.
// =============================================================================
import { createClient } from "npm:@supabase/supabase-js@2";

// Allow the Flutter web app to call this function from the browser.
const CORS_HEADERS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

// Words the user may type -> the city name we use in the database.
const CITY_WORDS: Record<string, string> = {
  "cairo": "Cairo", "giza": "Cairo",
  "luxor": "Luxor",
  "aswan": "Aswan", "abu simbel": "Aswan",
  "red sea": "Red Sea", "hurghada": "Red Sea", "sharm": "Red Sea", "dahab": "Red Sea",
};

// Interest chip in the app -> place categories in the database.
const INTEREST_CATEGORIES: Record<string, string[]> = {
  "History": ["History"],
  "Culture": ["Culture", "Museum"],
  "Nature": ["Nature"],
  "Beaches": ["Beach"],
  "Adventure": ["Adventure"],
};

// Category of the first stop -> title of the day.
const DAY_TITLES: Record<string, string> = {
  "History": "Ancient Wonders",
  "Culture": "Temples & Culture",
  "Museum": "Museums & Treasures",
  "Nature": "Nature Escape",
  "Beach": "Sun & Sea",
  "Adventure": "Adventure Day",
};

// deno-lint-ignore no-explicit-any
type Place = any;

type Stop = {
  place: Place;
  start_time: string;
  cost: number;
  note: string | null;
};

// -----------------------------------------------------------------------------
// Helper functions
// -----------------------------------------------------------------------------

/** "Cairo & Luxor" -> ["Cairo", "Luxor"] (keeps the order, no duplicates) */
function findCities(text: string): string[] {
  const lower = text.toLowerCase();
  const found: { city: string; index: number }[] = [];

  for (const word in CITY_WORDS) {
    const index = lower.indexOf(word);
    const city = CITY_WORDS[word];
    if (index >= 0 && !found.some((f) => f.city === city)) {
      found.push({ city, index });
    }
  }
  found.sort((a, b) => a.index - b.index); // same order the user typed
  return found.map((f) => f.city);
}

/** 3 days, ["Cairo", "Luxor"] -> ["Cairo", "Cairo", "Luxor"] */
function splitDays(days: number, cities: string[]): string[] {
  const result: string[] = [];
  const base = Math.floor(days / cities.length);
  let extra = days % cities.length; // the first cities get the extra days

  for (const city of cities) {
    let count = base + (extra > 0 ? 1 : 0);
    if (extra > 0) extra--;
    if (count === 0) count = 1;
    for (let i = 0; i < count && result.length < days; i++) result.push(city);
  }
  return result;
}

/** Higher score = better place for this user. */
function score(place: Place, interestCategories: string[]): number {
  let points = Number(place.rating);                       // 4.5 .. 4.9
  if (interestCategories.includes(place.category)) points += 10; // matches interests
  if (place.is_popular) points += 1;                        // famous place
  return points;
}

/** "15:30" -> 15.5   ("00:00" as a closing time means midnight = 24) */
function toHours(time: string, isClosing = false): number {
  const [h, m] = time.split(":").map(Number);
  const value = h + m / 60;
  return isClosing && value === 0 ? 24 : value;
}

/** True if the whole visit (start + duration) is inside the opening hours. */
function isOpen(place: Place, startTime: string): boolean {
  const start = toHours(startTime);
  const end = start + Number(place.duration_hours);
  return start >= toHours(place.open_time) && end <= toHours(place.close_time, true);
}

// -----------------------------------------------------------------------------
// Main handler
// -----------------------------------------------------------------------------
Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: CORS_HEADERS });

  try {
    // The client uses the user's token -> Row Level Security applies to every query.
    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_ANON_KEY")!,
      { global: { headers: { Authorization: req.headers.get("Authorization") ?? "" } } },
    );

    const { data: userData } = await supabase.auth.getUser();
    if (!userData?.user) return json({ error: "Please sign in first." }, 401);

    // ---------- 1. Read & validate the input ----------
    const body = await req.json();
    const destination = String(body.destination ?? "").trim();
    const startCity = String(body.startCity ?? "Cairo").trim() || "Cairo";
    const days = clamp(Number(body.days) || 1, 1, 14);
    const travelers = clamp(Number(body.travelers) || 1, 1, 20);
    const budget = Math.max(0, Number(body.budget) || 0);
    const interests: string[] = Array.isArray(body.interests) ? body.interests : [];

    if (!destination) return json({ error: "Please tell us where you want to go." }, 400);

    // ---------- 2. Which cities? ----------
    let cities = findCities(destination);
    if (cities.length === 0) cities = findCities(startCity);
    if (cities.length === 0) cities = ["Cairo"];

    // ---------- 3. Load the places of these cities ----------
    const { data: places, error: placesError } = await supabase
      .from("places").select("*").in("city", cities);
    if (placesError) throw placesError;

    const interestCategories = interests.flatMap((i) => INTEREST_CATEGORIES[i] ?? []);

    // ---------- 4. Split the days ----------
    const dayCities = splitDays(days, cities);
    const dailyBudget = budget / days;

    // ---------- 5. Build every day ----------
    const usedPlaceIds = new Set<number>();
    const builtDays: { city: string; label: string; title: string; stops: Stop[] }[] = [];

    dayCities.forEach((city, dayIndex) => {
      // Attractions of this city, best first, not used on a previous day.
      const attractions = places!
        .filter((p: Place) => p.city === city && p.category !== "Food" && !usedPlaceIds.has(p.id))
        .sort((a: Place, b: Place) => score(b, interestCategories) - score(a, interestCategories));

      const restaurants = places!.filter((p: Place) => p.city === city && p.category === "Food");

      const stops: Stop[] = [];
      let spent = 0;

      // Small helper: add a place if it is open at that time and fits today's budget.
      const tryAdd = (place: Place | undefined, time: string, note: string | null): boolean => {
        if (!place || !isOpen(place, time)) return false;
        const cost = place.price * travelers;
        if (budget > 0 && spent + cost > dailyBudget) return false;
        stops.push({ place, start_time: time, cost, note });
        spent += cost;
        if (place.category !== "Food") usedPlaceIds.add(place.id);
        return true;
      };

      // Pick the next attraction that fits the budget.
      const addNextAttraction = (time: string) => {
        for (const place of attractions) {
          if (usedPlaceIds.has(place.id)) continue;
          if (tryAdd(place, time, null)) return;
        }
      };

      addNextAttraction("08:00");                                          // morning
      tryAdd(restaurants[dayIndex % Math.max(restaurants.length, 1)], "12:30", "Lunch"); // lunch
      addNextAttraction("15:00");                                          // afternoon
      if (days <= 3) addNextAttraction("18:00");                           // evening (short trips)

      // Never leave a day empty: add the cheapest free attraction.
      if (stops.length === 0 && attractions.length > 0) {
        const cheapest = [...attractions].sort((a, b) => a.price - b.price)[0];
        stops.push({ place: cheapest, start_time: "09:00", cost: cheapest.price * travelers, note: null });
        usedPlaceIds.add(cheapest.id);
      }

      // Tab label: city name the first time, then the area of the first stop.
      const firstTime = dayCities.indexOf(city) === dayIndex;
      const area = String(stops[0]?.place.location ?? city).split(",")[0];
      const label = firstTime ? city : area;
      const title = DAY_TITLES[stops[0]?.place.category] ?? `${city} Highlights`;

      builtDays.push({ city, label, title, stops });
    });

    const totalCost = builtDays.reduce(
      (sum, day) => sum + day.stops.reduce((s, stop) => s + stop.cost, 0), 0);

    const title = cities.length > 1
      ? `${cities[0]} to ${cities[cities.length - 1]}`
      : `${cities[0]} highlights`;

    // ---------- 6. Save everything ----------
    // Remove old trips that were generated but never saved (keeps the database clean).
    await supabase.from("trips").delete().eq("is_saved", false);

    const { data: trip, error: tripError } = await supabase.from("trips").insert({
      title, destination, start_city: startCity, days, travelers, budget,
      interests, total_cost: totalCost,
    }).select().single();
    if (tripError) throw tripError;

    for (let i = 0; i < builtDays.length; i++) {
      const day = builtDays[i];
      const { data: dayRow, error: dayError } = await supabase.from("trip_days").insert({
        trip_id: trip.id, day_number: i + 1, city: day.city, label: day.label, title: day.title,
      }).select().single();
      if (dayError) throw dayError;

      const stopRows = day.stops.map((stop, index) => ({
        day_id: dayRow.id,
        place_id: stop.place.id,
        position: index + 1,
        start_time: stop.start_time,
        duration_hours: stop.place.duration_hours,
        cost: stop.cost,
        note: stop.note,
      }));
      if (stopRows.length > 0) {
        const { error: stopsError } = await supabase.from("trip_stops").insert(stopRows);
        if (stopsError) throw stopsError;
      }
    }

    return json({ tripId: trip.id }, 200);
  } catch (error) {
    console.error(error);
    return json({ error: "Could not generate the trip. Please try again." }, 500);
  }
});

function clamp(value: number, min: number, max: number): number {
  return Math.min(Math.max(Math.round(value), min), max);
}

function json(data: unknown, status: number): Response {
  return new Response(JSON.stringify(data), {
    status,
    headers: { ...CORS_HEADERS, "Content-Type": "application/json" },
  });
}
