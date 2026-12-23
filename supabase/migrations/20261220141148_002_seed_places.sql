-- =============================================================================
-- Egypt Explorer - Seed data: places
-- image = file name inside the Flutter app (assets/images/), or a full https URL
-- price = ticket / meal price per person in EGP (estimated)
-- =============================================================================
insert into public.places
  (name, city, location, category, description, image, rating, price, duration_hours, open_time, close_time, lat, lng, is_popular)
values
-- ----------------------------- CAIRO -----------------------------
('The Great Pyramids', 'Cairo', 'Giza, Cairo', 'History',
 'The last standing wonder of the ancient world. Walk around the pyramids of Khufu, Khafre and Menkaure on the Giza plateau.',
 'pyramids.jpg', 4.9, 540, 2.5, '08:00', '17:00', 29.9792, 31.1342, true),

('Great Sphinx of Giza', 'Cairo', 'Giza, Cairo', 'History',
 'The giant limestone guardian with the body of a lion and the head of a king, facing the sunrise for 4,500 years.',
 'sphinx.jpg', 4.8, 400, 1.0, '08:00', '17:00', 29.9753, 31.1376, true),

('Grand Egyptian Museum', 'Cairo', 'Giza, Cairo', 'Museum',
 'The largest archaeological museum in the world, home of the complete Tutankhamun collection and the colossal statue of Ramses II.',
 'gem.jpg', 4.9, 1200, 3.0, '09:00', '18:00', 29.9946, 31.1196, true),

('Egyptian Museum', 'Cairo', 'Tahrir, Cairo', 'Museum',
 'The historic pink museum in Tahrir Square with more than 120,000 artifacts from every era of ancient Egypt.',
 'egyptian_museum.jpg', 4.7, 550, 2.0, '09:00', '17:00', 30.0478, 31.2336, false),

('Khan El Khalili', 'Cairo', 'Islamic Cairo', 'Culture',
 'A 14th-century bazaar full of lanterns, spices, silver and copper. Stop at El Fishawy cafe for mint tea.',
 'khan_el_khalili.jpg', 4.6, 0, 1.5, '10:00', '23:00', 30.0477, 31.2623, false),

('Citadel of Saladin', 'Cairo', 'Old Cairo', 'History',
 'A medieval fortress on the Mokattam hills with the Alabaster Mosque of Muhammad Ali and panoramic views of Cairo.',
 'citadel.jpg', 4.7, 450, 2.0, '08:00', '17:00', 30.0299, 31.2611, false),

-- ----------------------------- LUXOR -----------------------------
('Karnak Temple', 'Luxor', 'Luxor', 'Culture',
 'The largest temple complex ever built. Walk among the 134 giant columns of the Great Hypostyle Hall.',
 'karnak.jpg', 4.8, 450, 2.5, '06:00', '17:30', 25.7188, 32.6573, true),

('Valley of the Kings', 'Luxor', 'West Bank, Luxor', 'History',
 'The royal burial ground of the New Kingdom pharaohs, with colourful painted tombs cut deep into the mountain.',
 'valley_of_kings.jpg', 4.9, 600, 3.0, '06:00', '17:00', 25.7402, 32.6014, true),

('Luxor Temple', 'Luxor', 'East Bank, Luxor', 'History',
 'A beautiful temple in the heart of the city, magical at sunset, linked to Karnak by the Avenue of Sphinxes.',
 'luxor_temple.jpg', 4.8, 400, 1.5, '06:00', '22:00', 25.6995, 32.6391, false),

('Temple of Hatshepsut', 'Luxor', 'Deir el-Bahari, Luxor', 'History',
 'The terraced temple of Egypt''s most famous female pharaoh, built against golden limestone cliffs.',
 'hatshepsut.jpg', 4.7, 440, 1.5, '06:00', '17:00', 25.7380, 32.6065, false),

('Hot Air Balloon Ride', 'Luxor', 'West Bank, Luxor', 'Adventure',
 'Float over temples, tombs and green fields at sunrise. One of the most memorable experiences in Egypt.',
 'balloon.jpg', 4.9, 2500, 3.0, '05:00', '09:00', 25.7300, 32.6100, false),

-- ----------------------------- ASWAN -----------------------------
('Nile Felucca Ride', 'Aswan', 'Aswan', 'Adventure',
 'Sail between granite islands on a traditional wooden felucca and watch the sunset over the desert dunes.',
 'felucca.jpg', 4.7, 300, 2.0, '08:00', '19:00', 24.0889, 32.8998, false),

('Abu Simbel Temples', 'Aswan', 'Abu Simbel, Aswan', 'History',
 'Two massive rock temples of Ramses II and Queen Nefertari, moved block by block to save them from the lake.',
 'abu_simbel.jpg', 4.9, 615, 3.0, '05:00', '17:00', 22.3372, 31.6258, true),

('Philae Temple', 'Aswan', 'Agilkia Island, Aswan', 'Culture',
 'The island temple of goddess Isis, reached by a short boat ride. Beautiful sound and light show at night.',
 'philae.jpg', 4.8, 450, 2.0, '07:00', '16:00', 24.0254, 32.8844, false),

('Nubian Village', 'Aswan', 'Gharb Soheil, Aswan', 'Culture',
 'Colourful houses, Nubian music, henna and hibiscus tea on the west bank of the Nile.',
 'nubian_village.jpg', 4.7, 250, 2.5, '09:00', '20:00', 24.1100, 32.8800, false),

-- ----------------------------- RED SEA ---------------------------
('Ras Mohammed Reef', 'Red Sea', 'Sharm El Sheikh', 'Nature',
 'A national park with some of the richest coral reefs on the planet: perfect for snorkelling and diving.',
 'ras_mohammed.jpg', 4.8, 750, 5.0, '08:00', '17:00', 27.7333, 34.2500, false),

('Giftun Island', 'Red Sea', 'Hurghada', 'Beach',
 'White sand and turquoise water just a short boat trip from Hurghada.',
 'giftun.jpg', 4.6, 900, 6.0, '08:00', '17:00', 27.2167, 33.9500, false),

('Blue Hole Dahab', 'Red Sea', 'Dahab, South Sinai', 'Adventure',
 'A famous deep sinkhole surrounded by reef. Snorkel along the edge and enjoy the views of the Sinai mountains.',
 'blue_hole.jpg', 4.8, 650, 4.0, '08:00', '17:00', 28.5722, 34.5372, false),

('Snorkeling Trip', 'Red Sea', 'Naama Bay, Sharm', 'Nature',
 'A relaxed boat trip with two snorkelling stops, colourful fish and lunch on board.',
 'sharm.jpg', 4.7, 800, 5.0, '08:00', '16:00', 27.9136, 34.3297, false),

-- ----------------------------- FOOD (lunch stops) ----------------
('9 Pyramids Lounge', 'Cairo', 'Giza', 'Food',
 'A restaurant on the Giza plateau with Egyptian food and a direct view of the pyramids.',
 'nine_pyramids.jpg', 4.5, 650, 1.5, '09:00', '17:00', 29.9737, 31.1290, false),

('Abou El Sid', 'Cairo', 'Zamalek, Cairo', 'Food',
 'Classic Egyptian dishes - molokhia, koshari and stuffed pigeon - in an old-Cairo atmosphere.',
 'abou_el_sid.jpg', 4.5, 450, 1.5, '12:00', '00:00', 30.0626, 31.2197, false),

('Sofra Restaurant', 'Luxor', 'Luxor', 'Food',
 'Home-style Egyptian cooking in a 1930s house with a lovely rooftop.',
 'sofra.jpg', 4.6, 400, 1.5, '11:00', '23:00', 25.6965, 32.6430, false),

('Nubian Restaurant', 'Aswan', 'Elephantine Island, Aswan', 'Food',
 'Traditional Nubian dishes served on the river bank with a view of the Nile.',
 'nubian_food.jpg', 4.5, 350, 1.5, '11:00', '23:00', 24.0960, 32.8930, false),

('Red Sea Fish Market', 'Red Sea', 'Hurghada', 'Food',
 'Pick your fresh fish and seafood and have it grilled the Egyptian way.',
 'fish_market.jpg', 4.5, 500, 1.5, '12:00', '23:00', 27.2290, 33.8380, false);
