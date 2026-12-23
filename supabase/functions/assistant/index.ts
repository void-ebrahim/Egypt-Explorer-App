// =============================================================================
// Edge Function: assistant   (Nefertari - the travel assistant)
// -----------------------------------------------------------------------------
// Request body:   { "message": "What should I see near the Pyramids?" }
// Response:       { "reply": { id, role, content, place_ids, created_at } }
//
// How it works (no external AI, simple rules):
//   1. Save the user's message.
//   2. Understand the question by looking for keywords (intent detection).
//   3. Build the answer from the places stored in the database.
//   4. Save the answer and send it back.
//
// Names written between **double stars** are shown in bold in the app.
// =============================================================================
import { createClient } from "npm:@supabase/supabase-js@2";
import { buildArabicAnswer } from "./assistant_brain.ts";

const CORS_HEADERS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const CITY_WORDS: Record<string, string> = {
  "cairo": "Cairo", "giza": "Cairo",
  "luxor": "Luxor",
  "aswan": "Aswan", "abu simbel": "Aswan",
  "red sea": "Red Sea", "hurghada": "Red Sea", "sharm": "Red Sea", "dahab": "Red Sea",
};

const BEST_TIME: Record<string, string> = {
  "Cairo": "The best time to visit Cairo is from **October to April**, when days are warm and sunny (20-28°C). Visit the Pyramids early in the morning to avoid the heat and the crowds.",
  "Luxor": "The best time to visit Luxor is from **October to April**. Summer is very hot (40°C+). Start your temple visits at 6 AM and keep the afternoon for a rest or a felucca ride.",
  "Aswan": "Aswan is best from **November to February**, with pleasant days and cool evenings. Abu Simbel trips leave very early, around 4 AM.",
  "Red Sea": "The Red Sea is great **all year round**. For the warmest water choose **May to October**; for mild weather choose **March to May** or **September to November**.",
};

// Generic words that should not be used to recognise a place name.
const IGNORED_WORDS = ["great", "temple", "temples", "ride", "trip", "village", "island",
  "museum", "restaurant", "lounge", "market", "valley", "grand", "egyptian"];

// deno-lint-ignore no-explicit-any
type Place = any;
type Answer = { text: string; placeIds: number[] };

// -----------------------------------------------------------------------------
// Helpers
// -----------------------------------------------------------------------------
function hasAny(text: string, words: string[]): boolean {
  return words.some((w) => text.includes(w));
}

function findCity(text: string): string | null {
  for (const word in CITY_WORDS) if (text.includes(word)) return CITY_WORDS[word];
  return null;
}

/** Finds the place the user is talking about (by full name or by its main word). */
function findPlace(text: string, places: Place[]): Place | null {
  for (const place of places) {
    if (text.includes(place.name.toLowerCase())) return place;
  }
  for (const place of places) {
    const words = place.name.toLowerCase().split(/[^a-z]+/).filter((w: string) =>
      w.length >= 5 && !IGNORED_WORDS.includes(w) && !(w in CITY_WORDS));
    if (words.some((w: string) => text.includes(w))) return place;
  }
  return null;
}

/** Distance between two points on Earth in km (Haversine formula). */
function distanceKm(a: Place, b: Place): number {
  const toRad = (deg: number) => (deg * Math.PI) / 180;
  const dLat = toRad(b.lat - a.lat);
  const dLng = toRad(b.lng - a.lng);
  const h = Math.sin(dLat / 2) ** 2 +
    Math.cos(toRad(a.lat)) * Math.cos(toRad(b.lat)) * Math.sin(dLng / 2) ** 2;
  return 6371 * 2 * Math.asin(Math.sqrt(h));
}

function topPlaces(places: Place[], city: string | null, count: number): Place[] {
  return places
    .filter((p) => p.category !== "Food" && (city === null || p.city === city))
    .sort((a, b) => Number(b.rating) - Number(a.rating) || Number(b.is_popular) - Number(a.is_popular))
    .slice(0, count);
}

function bold(name: string): string {
  return `**${name}**`;
}

// -----------------------------------------------------------------------------
// The "brain": question -> answer
// -----------------------------------------------------------------------------
function buildAnswer(message: string, places: Place[], firstName: string): Answer {
  const arabicAnswer = buildArabicAnswer(message, places);
  if (arabicAnswer) return arabicAnswer;
  const text = message.toLowerCase();
  const city = findCity(text);
  const place = findPlace(text, places);

  // 1) Greeting
  if (text.length < 25 && /^(hi|hello|hey|marhaban|salam|ahlan)[!. ]*$/.test(text)) {
    return {
      text: `Marhaban, ${firstName}! How can I help you explore Egypt today? You can ask me about places, prices, the best time to visit or a full itinerary.`,
      placeIds: [],
    };
  }

  // 2) "What is near X?"
  if (place && hasAny(text, ["near", "around", "close to", "nearby"])) {
    const nearby = places
      .filter((p) => p.id !== place.id && p.category !== "Food")
      .map((p) => ({ p, km: distanceKm(place, p) }))
      .filter((x) => x.km <= 20)
      .sort((a, b) => a.km - b.km)
      .slice(0, 2)
      .map((x) => x.p);

    if (nearby.length === 0) {
      return { text: `${bold(place.name)} is a bit far from other attractions, so I suggest giving it its own half day.`, placeIds: [place.id] };
    }
    const hours = Math.round(Number(place.duration_hours) +
      nearby.reduce((s, p) => s + Number(p.duration_hours), 0));
    const names = nearby.map((p) => `the ${bold(p.name)}`).join(" and ");
    return {
      text: `Great choice! After ${place.name.startsWith("The") ? "" : "the "}${place.name}, visit ${names} nearby. I'd allow about ${hours} hours for all ${nearby.length === 2 ? "three" : "two"}.`,
      placeIds: [place.id, ...nearby.map((p) => p.id)],
    };
  }

  // 3) Best time to visit
  if (hasAny(text, ["best time", "when should", "weather", "season", "when to"])) {
    const targetCity = city ?? place?.city ?? "Cairo";
    return { text: BEST_TIME[targetCity], placeIds: [] };
  }

  // 4) Itinerary for N days
  if (hasAny(text, ["itinerary", "plan", "day", "days", "schedule"])) {
    const targetCity = city ?? place?.city ?? "Cairo";
    const daysMatch = text.match(/(\d+)\s*-?\s*day/);
    const days = Math.min(Math.max(Number(daysMatch?.[1] ?? 3), 1), 5);
    const picks = topPlaces(places, targetCity, days * 2);

    const lines: string[] = [];
    for (let d = 0; d < days; d++) {
      const dayPlaces = picks.slice(d * 2, d * 2 + 2);
      if (dayPlaces.length === 0) break;
      lines.push(`Day ${d + 1}: ${dayPlaces.map((p) => bold(p.name)).join(" and ")}`);
    }
    return {
      text: `Here is a ${days}-day ${targetCity} idea:\n${lines.join("\n")}\nOpen **Plan Trip** to get the full itinerary with times, lunch stops and your budget.`,
      placeIds: picks.map((p) => p.id),
    };
  }

  // 5) Family / beach / resorts
  if (hasAny(text, ["family", "kids", "children", "resort", "beach", "snorkel", "diving", "swim"])) {
    const picks = places.filter((p) => p.city === "Red Sea" && p.category !== "Food")
      .sort((a, b) => Number(b.rating) - Number(a.rating)).slice(0, 3);
    return {
      text: `For a relaxing family time, the Red Sea is perfect. Try ${picks.map((p) => bold(p.name)).join(", ")}. Calm water, colourful fish and easy boat trips from Hurghada and Sharm El Sheikh.`,
      placeIds: picks.map((p) => p.id),
    };
  }

  // 6) Price of a place
  if (place && hasAny(text, ["price", "cost", "ticket", "how much", "fee"])) {
    const price = place.price === 0 ? "free to enter" : `about **${place.price} EGP** per person`;
    return { text: `${bold(place.name)} is ${price}. Plan around ${place.duration_hours} hours for the visit.`, placeIds: [place.id] };
  }

  // 7) Opening hours
  if (place && hasAny(text, ["open", "hours", "close", "timing"])) {
    return { text: `${bold(place.name)} is open from **${place.open_time}** to **${place.close_time}**. Arriving early is always a good idea.`, placeIds: [place.id] };
  }

  // 8) A place was mentioned -> short description
  if (place) {
    return {
      text: `${bold(place.name)} (${place.location}) - ${place.description} Rating ${place.rating}★, ticket ${place.price === 0 ? "free" : place.price + " EGP"}.`,
      placeIds: [place.id],
    };
  }

  // 9) A city was mentioned -> top places
  if (city) {
    const picks = topPlaces(places, city, 3);
    return {
      text: `Top things to do in ${city}: ${picks.map((p) => bold(p.name)).join(", ")}. Want me to build a full plan? Open **Plan Trip**.`,
      placeIds: picks.map((p) => p.id),
    };
  }

  // 10) Fallback
  return {
    text: "I'm still learning! I can help with itineraries, the best time to visit, ticket prices, opening hours and places near a landmark. Try: \"What should I see near the Pyramids?\"",
    placeIds: [],
  };
}

// -----------------------------------------------------------------------------
// Main handler
// -----------------------------------------------------------------------------
Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: CORS_HEADERS });

  try {
    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_ANON_KEY")!,
      { global: { headers: { Authorization: req.headers.get("Authorization") ?? "" } } },
    );

    const { data: userData } = await supabase.auth.getUser();
    if (!userData?.user) return json({ error: "Please sign in first." }, 401);

    const { message } = await req.json();
    const cleanMessage = String(message ?? "").trim().slice(0, 500);
    if (!cleanMessage) return json({ error: "Empty message." }, 400);

    // 1. Save the user's message
    await supabase.from("chat_messages").insert({ role: "user", content: cleanMessage });

    // 2 + 3. Build the answer from the database
    const { data: places } = await supabase.from("places").select("*");
    const { data: profile } = await supabase.from("profiles").select("full_name").single();
    const firstName = String(profile?.full_name ?? "").split(" ")[0] || "traveler";

    const answer = buildAnswer(cleanMessage, places ?? [], firstName);

    // 4. Save and return the answer
    const { data: reply, error } = await supabase.from("chat_messages")
      .insert({ role: "assistant", content: answer.text, place_ids: answer.placeIds })
      .select().single();
    if (error) throw error;

    return json({ reply }, 200);
  } catch (error) {
    console.error(error);
    return json({ error: "Nefertari is busy right now. Please try again." }, 500);
  }
});

function json(data: unknown, status: number): Response {
  return new Response(JSON.stringify(data), {
    status,
    headers: { ...CORS_HEADERS, "Content-Type": "application/json" },
  });
}
