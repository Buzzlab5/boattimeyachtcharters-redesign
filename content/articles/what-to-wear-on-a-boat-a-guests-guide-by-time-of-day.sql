-- Draft article for the Boattime posts table.
-- Generated from what-to-wear-on-a-boat-a-guests-guide-by-time-of-day.md by build_sql.py. content is HTML, which is what
-- the article page renders. published = false: nothing goes live until
-- someone ticks Published in /admin.
-- Safe to run twice: on conflict (slug) do nothing.

insert into posts (
  slug,
  title,
  meta_title,
  meta_description,
  focus_keyword,
  excerpt,
  author,
  reading_time,
  published,
  image_url,
  image_alt,
  canonical_url,
  content,
  categories,
  tags,
  schema_types
) values (
  'what-to-wear-on-a-boat-a-guests-guide-by-time-of-day',
  'What to Wear on a Boat: A Guest''s Guide by Time of Day',
  'What to Wear on a Boat: A Guest''s Guide by Time of Day',
  'Flat shoes, a layer for the evening and something that copes with a breeze. What to wear on a day charter, an evening on the water or a work event.',
  'what to wear on a boat',
  'You have been invited onto a boat and the invitation does not say what to wear. Here is what works on deck, by time of day and by occasion.',
  'Boattime Yacht Charters',
  4,
  false,
  '/private-charter.jpeg',
  'Sun Goddess under way on the Gold Coast Broadwater on a clear day',
  'https://www.boattimeyachtcharters.com/boattime-news/what-to-wear-on-a-boat-a-guests-guide-by-time-of-day',
  '<p>Most invitations to a day on the water say where to be and when. Few say what to wear, and a boat changes the answer. The deck moves, there is a breeze the car park did not have, and it is cooler after dark than you expect.</p><p>This guide is for guests. If you are the one organising, start with <a href="/private-yacht-charter">private yacht charter on the Gold Coast</a>, or book seats on the <a href="/luxury-broadwater-cruise">Luxury Scenic Sunset Cruise</a> and send this page to whoever is coming with you.</p><h2>Start with the shoes</h2><p>Shoes matter more than anything else you put on. Boarding is a step up from the marina, and the decks move once the boat is under way.</p><ul><li><p><strong>Flat or low, with some grip.</strong> Sandals with a back strap, loafers, boat shoes and clean trainers all work.</p></li><li><p><strong>Leave the stilettos at home.</strong> A thin heel is hard to walk in on a moving deck. If you want height, wear a wedge or a block heel.</p></li><li><p><strong>If the crew asks for shoes off</strong>, that is the rule for the day. It is worth asking your host beforehand.</p></li></ul><h2>A day charter</h2><p>A day on the Broadwater is bright. The water reflects the sun, so you get it from above and below.</p><ul><li><p>A hat that fits firmly, sunglasses and sunscreen</p></li><li><p>Light clothes that cover your shoulders when you have had enough sun</p></li><li><p>Swimwear and a towel if a swim is planned. Day charters often stop at Wavebreak Island, so ask your host</p></li><li><p>Something dry to change into for the trip home</p></li></ul><h2>An evening on the water</h2><p>Smart casual suits most evenings. The mistake people make is the temperature. It is cooler on the water than on land once the sun is down and the boat is moving, even in summer.</p><ul><li><p>Bring a layer: a jacket, a wrap or a light jumper</p></li><li><p>Choose a dress or skirt that copes with a breeze</p></li><li><p>Keep your sunglasses on for the first hour. An evening cruise often heads into the low sun</p></li></ul><h2>A wedding or a formal event</h2><p>Dress for the occasion, then adjust for the deck. A suit is fine, and the jacket earns its place after dark. Long dresses work well. Very full skirts and very thin heels are harder work.</p><p>If you are a guest, follow the couple''s invitation first. If you are the couple, the <a href="/boattime-news/gold-coast-yacht-wedding-planning-guide">yacht wedding planning guide</a> covers what to tell your guests.</p><h2>A work event</h2><p>Wear what you would wear to a client lunch, with flatter shoes. If the invitation says cocktail, take it at its word and add a layer.</p><h2>If the forecast is poor</h2><p>Both vessels have covered deck areas and interior spaces, so rain does not end the day. A light waterproof for the walk along the marina is enough. The <a href="/boattime-news/rain-wind-and-the-broadwater-what-the-weather-means-for-your-day-on-the-water">weather guide</a> explains what wind and rain change.</p><h2>What to leave behind</h2><ul><li><p>Anything you would be upset to lose over the side: a loose hat, a scarf that is not tied on</p></li><li><p>A large bag. Bring a small one and keep your hands free for the step aboard</p></li><li><p>New shoes you have not walked in</p></li></ul><h2>Frequently asked questions</h2><h3>Is there a dress code on board?</h3><p>Boattime does not publish one. Your host sets the tone for a private charter, so follow the invitation and ask them if it does not say.</p><h3>Can I wear heels on a boat?</h3><p>A wedge or a block heel is manageable. A thin heel is not a good idea on a moving deck, and flat shoes are the safer choice for boarding.</p><h3>Do I need to bring swimwear?</h3><p>Only if a swim is part of the plan. Day charters on the Broadwater often include a swim stop, and evening charters usually do not. Your host will know.</p><h3>Will it be cold?</h3><p>In the evening, cooler than you expect. Bring a layer even in summer.</p><h3>What should I wear on the sunset cruise?</h3><p>Smart casual, flat shoes and a layer for the trip back. The <a href="/luxury-broadwater-cruise">Luxury Scenic Sunset Cruise</a> sails on Saturdays and Sundays at 5pm for two and a half hours, so you will be on the water after dark.</p><h2>If you are still unsure</h2><p>Ask your host what the day involves: day or evening, swim or no swim, and how formal. Those three answers decide the rest. If you are the host, put them on the invitation, and send your date and guest count through the <a href="/private-yacht-charter">private yacht charter</a> page to start planning.</p>',
  ARRAY['Charter']::text[],
  ARRAY['what to wear', 'guest guide', 'dress code', 'charter', 'gold coast', 'broadwater']::text[],
  ARRAY['Article', 'FAQPage']::text[]
)
on conflict (slug) do nothing;
