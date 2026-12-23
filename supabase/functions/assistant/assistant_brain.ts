type Place = Record<string, any>;
type Answer = { text: string; placeIds: number[] };

const ARABIC_PLACE_NAMES: Record<number, string> = {
  1: "أهرامات الجيزة", 2: "أبو الهول", 3: "المتحف المصري الكبير",
  4: "المتحف المصري", 5: "خان الخليلي", 6: "قلعة صلاح الدين",
  7: "معبد الكرنك", 8: "وادي الملوك", 9: "معبد الأقصر",
  10: "معبد حتشبسوت", 11: "رحلة المنطاد", 12: "رحلة فلوكة في النيل",
  13: "معابد أبو سمبل", 14: "معبد فيلة", 15: "القرية النوبية",
  16: "رأس محمد", 17: "جزيرة الجفتون", 18: "الثقب الأزرق بدهب",
  19: "رحلة سنوركل", 20: "مطعم 9 أهرامات", 21: "أبو السيد",
  22: "مطعم صوفرا", 23: "مطعم نوبي", 24: "سوق أسماك البحر الأحمر",
};

const ARABIC_ALIASES: Record<number, string[]> = {
  1: ["الأهرامات", "هرم خوفو"], 2: ["تمثال أبو الهول"],
  3: ["المتحف الكبير"], 5: ["السوق القديم"], 6: ["القلعة"],
  7: ["الكرنك"], 8: ["مقابر الملوك"], 10: ["حتشبسوت"],
  11: ["منطاد الأقصر", "بالون الأقصر"], 12: ["الفلوكة", "فلوكة أسوان"],
  13: ["أبو سمبل"], 14: ["فيلة"], 15: ["غرب سهيل"],
  16: ["محمية رأس محمد"], 17: ["الجفتون"], 18: ["البلو هول", "دهب"],
  19: ["الغطس", "سنوركل"], 20: ["مطعم الأهرامات"], 21: ["مطعم أبو السيد"],
  22: ["صوفرا"], 23: ["مطعم أسوان النوبي"], 24: ["سوق السمك", "أسماك الغردقة"],
};

const ARABIC_CITY_NAMES: Record<string, string> = {
  "القاهرة": "Cairo", "الجيزة": "Cairo", "الاقصر": "Luxor",
  "اسوان": "Aswan", "البحر الاحمر": "Red Sea", "الغردقة": "Red Sea",
  "شرم الشيخ": "Red Sea", "دهب": "Red Sea",
};

function normalizeArabic(text: string): string {
  return text.toLowerCase()
    .replace(/[\u064B-\u065F\u0670\u0640]/g, "")
    .replace(/[أإآٱ]/g, "ا")
    .replace(/ئ/g, "ي")
    .replace(/ى/g, "ي")
    .replace(/ة/g, "ه")
    .replace(/[٠-٩]/g, (digit) => String("٠١٢٣٤٥٦٧٨٩".indexOf(digit)));
}

function arabicPlace(place: Place): string {
  return ARABIC_PLACE_NAMES[Number(place.id)] ?? place.name;
}

function topPlaces(places: Place[], city: string | null, count: number): Place[] {
  return places
    .filter((place) => place.category !== "Food" && (city === null || place.city === city))
    .sort((a, b) => Number(b.rating) - Number(a.rating) || Number(b.is_popular) - Number(a.is_popular))
    .slice(0, count);
}

export function buildArabicAnswer(message: string, places: Place[]): Answer | null {
  if (!/[\u0600-\u06FF]/.test(message)) return null;
  const text = normalizeArabic(message);
  let city: string | null = null;
  for (const [word, value] of Object.entries(ARABIC_CITY_NAMES)) {
    if (text.includes(normalizeArabic(word))) {
      city = value;
      break;
    }
  }
  const place = places.find((candidate) => {
    const id = Number(candidate.id);
    const name = ARABIC_PLACE_NAMES[id];
    return (name && text.includes(normalizeArabic(name))) ||
      (ARABIC_ALIASES[id] ?? []).some((alias) => text.includes(normalizeArabic(alias)));
  }) ?? null;
  const placeLabel = place ? `**${arabicPlace(place)}**` : "";

  if (/^(اهلا|مرحبا|السلام عليكم|سلام|اهلين)(\s|!|$)/.test(text) && text.length < 40) {
    return { text: "أهلاً بك! أقدر أساعدك بمعلومات عن الأماكن والأسعار والمواعيد واقتراحات الزيارة.", placeIds: [] };
  }
  if (place && /سعر|تكلف|تذكر|بكام|بكم|فلوس/.test(text)) {
    const price = Number(place.price) === 0 ? "الدخول مجاني" : `سعر التذكرة التقديري ${place.price} جنيهًا للفرد`;
    return { text: `${placeLabel}: ${price}. تستغرق الزيارة نحو ${place.duration_hours} ساعة.`, placeIds: [place.id] };
  }
  if (place && /مواعيد|يفتح|مفتوح|ساعات|يقفل/.test(text)) {
    return { text: `${placeLabel} مفتوح من ${place.open_time} إلى ${place.close_time}.`, placeIds: [place.id] };
  }
  if (/افضل وقت|احسن وقت|الطقس|الجو/.test(text)) {
    const targetCity = city ?? place?.city ?? "Cairo";
    const window = targetCity === "Aswan" ? "نوفمبر إلى فبراير" :
      targetCity === "Red Sea" ? "طوال العام" : "أكتوبر إلى أبريل";
    return { text: `أفضل وقت لزيارة ${targetCity} عادةً من ${window}. تحقق من مواعيد المكان والطقس قبل الزيارة.`, placeIds: [] };
  }
  if (/خطة|جدول|رحله|ايام|يومين|ثلاث|اربعه|خمسه/.test(text)) {
    const daysMatch = text.match(/(\d+)\s*(?:يوم|ايام)/);
    const wordDays: Record<string, number> = { يومين: 2, ثلاث: 3, اربعه: 4, خمسه: 5 };
    const matchedWord = Object.keys(wordDays).find((word) => text.includes(word));
    const days = Math.min(Math.max(Number(daysMatch?.[1] ?? (matchedWord ? wordDays[matchedWord] : 3)), 1), 5);
    const targetCity = city ?? place?.city ?? "Cairo";
    const picks = topPlaces(places, targetCity, days * 2);
    const lines: string[] = [];
    for (let day = 0; day < days; day++) {
      const pair = picks.slice(day * 2, day * 2 + 2);
      if (pair.length === 0) break;
      lines.push(`اليوم ${day + 1}: ${pair.map((item) => `**${arabicPlace(item)}**`).join(" و")}`);
    }
    return { text: `اقتراح مبدئي لرحلة ${days} أيام في ${targetCity}:\n${lines.join("\n")}\nلإنشاء جدول كامل بالمواعيد والميزانية افتح تبويب تخطيط الرحلة.`, placeIds: picks.map((item) => item.id) };
  }
  if (/عايله|اطفال|منتجع|شاطئ|بحر|غطس|سنوركل|سباحه/.test(text)) {
    const picks = topPlaces(places, "Red Sea", 3);
    return { text: `لرحلة بحرية يمكنك استكشاف ${picks.map((item) => `**${arabicPlace(item)}**`).join("، ")}. راجع ظروف البحر ومواعيد النشاط قبل الحجز.`, placeIds: picks.map((item) => item.id) };
  }
  if (place) {
    return { text: `${placeLabel} في ${place.location}. تقييمه ${place.rating} من 5، وسعر التذكرة ${Number(place.price) === 0 ? "مجاني" : `${place.price} جنيهًا للفرد`}.`, placeIds: [place.id] };
  }
  if (city) {
    const picks = topPlaces(places, city, 3);
    return { text: `من الأماكن المقترحة في ${city}: ${picks.map((item) => `**${arabicPlace(item)}**`).join("، ")}.`, placeIds: picks.map((item) => item.id) };
  }
  return { text: "أقدر أساعدك بمعلومات عن الأماكن المصرية والأسعار ومواعيد الزيارة واقتراح برنامج مبدئي. اكتب اسم المكان أو المدينة وسؤالك.", placeIds: [] };
}



