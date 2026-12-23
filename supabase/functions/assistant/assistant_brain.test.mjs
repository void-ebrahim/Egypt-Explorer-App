import test from "node:test";
import assert from "node:assert/strict";
import { buildArabicAnswer } from "./assistant_brain.ts";

const places = [
  { id: 1, name: "The Great Pyramids", city: "Cairo", location: "Giza, Cairo", category: "History", description: "The pyramids.", rating: 4.9, price: 540, duration_hours: 2.5, open_time: "08:00", close_time: "17:00", lat: 29.9792, lng: 31.1342, is_popular: true },
  { id: 2, name: "Great Sphinx of Giza", city: "Cairo", location: "Giza, Cairo", category: "History", description: "The Sphinx.", rating: 4.8, price: 400, duration_hours: 1, open_time: "08:00", close_time: "17:00", lat: 29.9753, lng: 31.1376, is_popular: true },
  { id: 3, name: "Grand Egyptian Museum", city: "Cairo", location: "Giza, Cairo", category: "Museum", description: "Museum.", rating: 4.9, price: 1200, duration_hours: 3, open_time: "09:00", close_time: "18:00", lat: 29.9946, lng: 31.1196, is_popular: true },
  { id: 13, name: "Abu Simbel Temples", city: "Aswan", location: "Abu Simbel, Aswan", category: "History", description: "The temples.", rating: 4.9, price: 615, duration_hours: 3, open_time: "05:00", close_time: "17:00", lat: 22.3372, lng: 31.6258, is_popular: true },
  { id: 17, name: "Giftun Island", city: "Red Sea", location: "Hurghada", category: "Beach", description: "Island.", rating: 4.6, price: 900, duration_hours: 6, open_time: "08:00", close_time: "17:00", lat: 27.2167, lng: 33.95, is_popular: true },
];

test("Arabic greeting receives an Arabic answer", () => {
  const answer = buildArabicAnswer("مرحبا", places);
  assert.match(answer.text, /أهلاً بك/);
});

test("Arabic place price query resolves the Pyramids alias", () => {
  const answer = buildArabicAnswer("بكام تذكرة الأهرامات؟", places);
  assert.deepEqual(answer.placeIds, [1]);
  assert.match(answer.text, /540 جنيهًا/);
});

test("Arabic city query recommends matching places", () => {
  const answer = buildArabicAnswer("أماكن سياحية في القاهرة", places);
  assert.equal(answer.placeIds.includes(1), true);
  assert.match(answer.text, /أهرامات الجيزة/);
});

test("Arabic day plan recognizes Arabic numerals and names", () => {
  const answer = buildArabicAnswer("جدول رحلة ٣ أيام في القاهرة", places);
  assert.equal(answer.placeIds.length, 3);
  assert.match(answer.text, /اليوم 1/);
});

test("English input is left for the existing English answer flow", () => {
  assert.equal(buildArabicAnswer("What is the ticket price?", places), null);
});
