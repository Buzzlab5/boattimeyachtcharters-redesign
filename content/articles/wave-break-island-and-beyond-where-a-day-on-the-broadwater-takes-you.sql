-- Draft article for the Boattime posts table.
-- Generated from wave-break-island-and-beyond-where-a-day-on-the-broadwater-takes-you.md by build_sql.py. content is HTML, which is what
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
  'wave-break-island-and-beyond-where-a-day-on-the-broadwater-takes-you',
  'Wave Break Island and Beyond: Where a Day on the Broadwater Takes You',
  'Wave Break Island and Beyond: Where a Day on the Broadwater Takes You',
  'The swim stop at Wave Break Island, the mansions at Sovereign Islands, Sanctuary Cove, Jumpinpin and the longer runs north. How a route is chosen, and what to ask.',
  'wave break island by boat',
  'Booking the boat is one decision. Where it goes is another. Here are the stops a day on the Broadwater can include, and how to ask for the ones you want.',
  'Boattime Yacht Charters',
  5,
  false,
  '/private-charter.jpeg',
  'Sun Goddess under way on the Gold Coast Broadwater on a clear day',
  'https://www.boattimeyachtcharters.com/boattime-news/wave-break-island-and-beyond-where-a-day-on-the-broadwater-takes-you',
  '<p>Most people planning a day on a boat think about the guest list, the food and the date. Fewer think about where the boat will actually go, and it is the part that shapes the day: whether there is a swim, how much of the time is spent under way, and what is on the horizon when the drinks come out.</p><p>The route is yours to shape on a <a href="/private-yacht-charter">private yacht charter on the Gold Coast</a>, where the vessel carries your group and nobody else. If you would rather buy a seat and let the route look after itself, the <a href="/luxury-broadwater-cruise">Luxury Scenic Sunset Cruise</a> runs a set evening on the same water. This guide covers the first case: the stops, and how to ask for them.</p><h2>Start with the water itself</h2><p>The Broadwater is a large, shallow estuary that runs north from Southport towards Moreton Bay, with South Stradbroke Island between it and the ocean. That is why it suits a day out. Our charters mainly run in these calm, protected waters, where swell is minimal, which suits first-timers as well as seasoned guests.</p><p>It also means the day is spent among islands, sandbanks and waterfront rather than out of sight of land. There is always something to look at.</p><h2>Wave Break Island: the swim stop</h2><p>On a three hour charter during the day, guests usually love a swim stop at Wave Break Island. It is the stop most groups ask for, and the reason to pack swimmers and a towel even if you are not sure you will get in.</p><p>Mermaid Spirit carries jet skis, paddle boards, scuba gear and a stinger-proof inflatable pool that is set up at anchor for open-water swimming. If time in the water matters to your group, say so when you enquire, and ask what is available on the vessel and the date you have in mind.</p><h2>Sovereign Islands: the mansions</h2><p>Sovereign Islands sits within Paradise Point, towards the northern end of the Broadwater. People go for the houses. It is a slow pass rather than a stop, and it suits a group that wants to stay on deck with a drink and take in the waterfront.</p><h2>Sanctuary Cove</h2><p>Sanctuary Cove is at Hope Island, near the mouth of the Coomera River, and has a marina of its own. It is further up the waterway, so it takes more of the day. Ask whether it fits the length of charter you are planning.</p><h2>Jumpinpin</h2><p>Jumpinpin is the channel between North and South Stradbroke Islands, at the far northern end of the Broadwater. It is the longest of the Broadwater runs, so it belongs on a longer charter, not a three hour one.</p><h2>The longer runs north</h2><p>When conditions invite, charters push north into Moreton Bay for Tangalooma, Moreton Island and Stradbroke. These are bigger days. If one of them is the reason you are booking, lead with it in your enquiry, because it decides the length of the charter and the date.</p><p>The Scottish Prince wreck is also on the list of places our charters can visit. Ask about it when you enquire.</p><h2>How the route is decided</h2><p>Three things settle it, in this order.</p><ol><li><p><strong>How long you have.</strong> A three hour day charter usually means the swim stop at Wave Break Island. More hours open up the stops further north.</p></li><li><p><strong>The time of day.</strong> In the evening we generally sail north to watch the sunset, then return to the southern part of the Broadwater for the city lights after dark.</p></li><li><p><strong>The conditions.</strong> Your skipper reads the day and sets the route to suit it. If a charter heads offshore into open ocean, larger waves are possible, so that call is made on the day.</p></li></ol><p>Tell us what the day is for. A birthday that wants a swim and a work event that wants the skyline are different routes on the same water.</p><h2>What to settle before the day</h2><ul><li><p><strong>Swimming.</strong> If a swim is planned, tell your guests in the invitation. Ask what water equipment will be on board.</p></li><li><p><strong>Food and drink.</strong> No outside food or drink is permitted on board. Catering is arranged ahead, from grazing boards and canapés to a private chef, and both vessels have bars.</p></li><li><p><strong>Numbers.</strong> Sun Goddess takes up to 135 guests on a day charter and Mermaid Spirit up to 150.</p></li><li><p><strong>Boarding.</strong> Departure is from Marina Mirage Seaworld Drive, Main Beach.</p></li></ul><h2>Frequently asked questions</h2><h3>Can we choose where the boat goes?</h3><p>Yes, on a private charter. Tell us the stops you have in mind and how long you would like on the water. Your skipper sets the final route on the day to suit the conditions.</p><h3>Can we swim at Wave Break Island?</h3><p>A swim stop at Wave Break Island is the usual choice on a three hour day charter. Mermaid Spirit also has a stinger-proof inflatable pool that is set up at anchor.</p><h3>Will the water be rough?</h3><p>Charters mainly run in the calm, protected waters of the Gold Coast Broadwater, where swell is minimal. If a route goes offshore into open ocean, larger waves are possible.</p><h3>Can we go as far as Moreton Island?</h3><p>When conditions invite, charters go north into Moreton Bay for Tangalooma, Moreton Island and Stradbroke. Raise it when you enquire, as it sets the length of the day.</p><h3>Does the sunset cruise stop for a swim?</h3><p>The Luxury Scenic Sunset Cruise is a scheduled evening on the Broadwater, booked seat by seat. If you want a swim stop and a route of your own, a private charter is the one to ask about.</p><h2>Tell us the day you have in mind</h2><p>Send the date, the number of guests and the stops you would like through the <a href="/private-yacht-charter">private yacht charter</a> page, and we will tell you what fits. If an evening on the water is all you need, choose a sailing on the <a href="/luxury-broadwater-cruise">Luxury Scenic Sunset Cruise</a> page.</p>',
  ARRAY['Charter']::text[],
  ARRAY['wave break island', 'broadwater', 'sovereign islands', 'jumpinpin', 'sanctuary cove', 'gold coast']::text[],
  ARRAY['Article', 'FAQPage']::text[]
)
on conflict (slug) do nothing;
