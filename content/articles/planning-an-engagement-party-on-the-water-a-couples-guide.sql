-- Draft article for the Boattime posts table.
-- Generated from planning-an-engagement-party-on-the-water-a-couples-guide.md by build_sql.py. content is HTML, which is what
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
  'planning-an-engagement-party-on-the-water-a-couples-guide',
  'Planning an Engagement Party on the Water: A Couple''s Guide',
  'Planning an Engagement Party on the Water: A Couple''s Guide',
  'Two families, one boat, a fixed departure. Guest list, day or evening, speeches, food and getting everyone home: what to decide, in order, before you book.',
  'engagement party on the water',
  'An engagement party is often the first time both families share a room. Here is how to plan it when the room is a boat.',
  'Boattime Yacht Charters',
  5,
  false,
  '/private-charter.jpeg',
  'Sun Goddess under way on the Gold Coast Broadwater on a clear day',
  'https://www.boattimeyachtcharters.com/boattime-news/planning-an-engagement-party-on-the-water-a-couples-guide',
  '<p>An engagement party is often the first time both families and both sets of friends are in the same room. Put that room on the water and it does something a function room cannot: nobody drifts off early, and everyone ends up talking to someone new. It also leaves at a set time and returns at a set time, so the planning runs in a particular order.</p><p>If you already know you want a whole vessel for your guests, the page that takes the enquiry is <a href="/private-yacht-charter">private yacht charter on the Gold Coast</a>. What follows is for getting the plan straight first.</p><h2>1. Agree the guest list bracket between you</h2><p>You do not need final numbers. You need the bracket, and you need both of you to agree on it, because an engagement list grows from two directions at once. The bracket picks the boat:</p><ul><li><p><strong>Sun Goddess</strong> is a 114 foot superyacht for up to 135 guests on a day charter, with two entertainment decks and two licensed bars.</p></li><li><p><strong>Mermaid Spirit</strong> is a 100 foot tri-deck catamaran for up to 150 guests by day, with three decks to spread across.</p></li></ul><p><strong>If it is the two families and a few friends</strong>, a whole vessel may be more boat than the party needs. The <a href="/luxury-broadwater-cruise">Luxury Scenic Sunset Cruise</a> is booked seat by seat, with the current price on the booking page. You share the boat with other guests, so it suits a dinner-sized group raising a glass together, not a party with speeches.</p><h2>2. Choose day or evening</h2><p>It decides the menu, the dress and who comes.</p><ul><li><p><strong>A day on the water</strong> suits a mixed-age crowd with grandparents and children. On a three hour day charter the usual plan is a swim stop at Wave Break Island, with food on board.</p></li><li><p><strong>An evening</strong> suits a party. The boat generally heads north to watch the sun go down, then returns to the southern Broadwater for the city lights after dark.</p></li></ul><h2>3. Plan the speeches around the boat</h2><p>A boat is under way for most of the trip, and wind on an open deck carries a voice off. Three things help:</p><ul><li><p>Hold the speeches early, while everyone is still gathered and before the sunset takes their attention.</p></li><li><p>Ask where on the vessel the crew suggest. Both vessels have audio throughout and covered areas, and the crew know which spot works on the day.</p></li><li><p>Keep it to two or three speakers. Guests are standing, and the view is competing with you.</p></li></ul><h2>4. Settle food and drink early</h2><p>Both vessels have two bars, run on a bar tab or on consumption. Food comes from the operator''s culinary partners: grazing boards and canapés through to a barbecue, a buffet or a private chef. Catering has to be booked in advance, so ask for the full list when you enquire.</p><p><strong>No outside food or drink is allowed on board.</strong> That includes a cake and the champagne someone was saving for the toast. Raise both when you book the catering.</p><h2>5. Sort styling and photographs before the day</h2><p>Flowers, table styling and custom décor can be coordinated through the event team, so say what you have in mind when you enquire. For photographs, the light is best in the hour before sunset on an evening charter. Tell your photographer the boarding time, not the departure time, so they are on board before your guests.</p><h2>6. Get everyone there and home</h2><p>Guests board at Marina Mirage Seaworld Drive, Main Beach, about ten minutes from Surfers Paradise and fifteen from Broadbeach. There is free parking at the marina. Check the signs, and anyone leaving a car overnight should use street parking to avoid a tow.</p><p>For a party, plan for nobody to drive. Maxi taxis are the usual answer for groups, and booking the return trip in advance saves a scramble at the marina.</p><p>The boat leaves on schedule, so put the boarding time on the invitation, set earlier than departure, with the boarding place by name.</p><h2>7. Tell the crew about anyone who needs help boarding</h2><p>Boarding is a step up from the marina and the charters are not currently wheelchair accessible. Exceptions may be possible with at least a week''s notice, so the crew can review what is needed and confirm whether it can be done safely. Electric wheelchairs cannot come on board. If a grandparent needs a hand, say so when you enquire, not on the day.</p><h2>Frequently asked questions</h2><h3>How many guests can we have at an engagement party on a boat?</h3><p>On a whole-vessel charter, up to 135 guests on Sun Goddess and up to 150 by day on Mermaid Spirit. A small group that does not need a boat to itself can book seats on the Luxury Scenic Sunset Cruise.</p><h3>Can we bring our own champagne or cake?</h3><p>No outside food or drink is permitted on board. Raise the toast and the cake when you book the catering and ask what can be included in the order.</p><h3>Can we decorate the boat?</h3><p>Floral arrangements, table styling and custom décor can be coordinated through the event team. Share what you have in mind when you enquire.</p><h3>What happens if it rains?</h3><p>Both vessels have covered deck areas and interior spaces, so the party carries on under cover.</p><h3>Where do guests board?</h3><p>At Marina Mirage Seaworld Drive, Main Beach, with free parking at the marina.</p><h2>Start with the date</h2><p>A vessel takes one party at a time, so the date comes first. Send the rough guest count, day or evening, and the date through the <a href="/private-yacht-charter">private yacht charter</a> page. And if the wedding itself might be on the water, the <a href="/wedding-yacht-charter">wedding yacht charter</a> page is where that conversation starts.</p>',
  ARRAY['Charter']::text[],
  ARRAY['engagement party', 'engagement', 'celebration', 'party planning', 'gold coast', 'broadwater']::text[],
  ARRAY['Article', 'FAQPage']::text[]
)
on conflict (slug) do nothing;
