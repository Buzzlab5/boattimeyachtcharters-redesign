-- Draft article for the Boattime posts table.
-- Generated from celebrating-an-anniversary-on-the-water-a-planning-guide.md by build_sql.py. content is HTML, which is what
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
  'celebrating-an-anniversary-on-the-water-a-planning-guide',
  'Celebrating an Anniversary on the Water: A Planning Guide',
  'Celebrating an Anniversary on the Water: A Planning Guide',
  'Two seats at sunset or a boat for the whole family, what to do when the date falls midweek, and how the toast works on board. The decisions, in order.',
  'anniversary on the water',
  'An anniversary on the water can be two seats at sunset or a boat full of family. Here is how to choose, and what to settle before you book.',
  'Boattime Yacht Charters',
  5,
  false,
  '/private-charter.jpeg',
  'Sun Goddess under way on the Gold Coast Broadwater on a clear day',
  'https://www.boattimeyachtcharters.com/boattime-news/celebrating-an-anniversary-on-the-water-a-planning-guide',
  '<p>An anniversary asks for something a little out of the ordinary, and it rarely needs to be complicated. An evening on the water does the job well: the two of you, the skyline, and a few hours in which nobody can reach you.</p><p>There are two ways to do it. For two seats and no organising, the <a href="/luxury-broadwater-cruise">Luxury Scenic Sunset Cruise</a> is booked by the ticket. For a milestone year with family and friends aboard, the enquiry starts on the <a href="/private-yacht-charter">private yacht charter on the Gold Coast</a> page. The rest of this guide helps you choose, and plan around the one you pick.</p><h2>1. Decide who the evening is for</h2><p>This is the first decision, and the rest follow from it.</p><ul><li><p><strong>Just the two of you.</strong> The Luxury Scenic Sunset Cruise is booked seat by seat on Sun Goddess, so you share the boat with other guests. It runs for two and a half hours on the Broadwater, leaving at five o''clock, and tickets include a nibbles share plate for two with a licensed bar on board.</p></li><li><p><strong>The whole family.</strong> A private charter carries your group and nobody else. Sun Goddess takes up to 135 guests on a day charter and Mermaid Spirit up to 150, so a fortieth or fiftieth anniversary with three generations aboard is well within reach.</p></li></ul><p>A quiet first anniversary and a golden one are different occasions. Choose the boat for the occasion you are having.</p><h2>2. Check the date before you plan around it</h2><p>Anniversaries fall on whichever day they fall. The sunset cruise sails on Saturdays and Sundays, and the booking calendar on its page shows which sailings are open.</p><p>If your date lands midweek, you have two honest options. Celebrate on the nearest weekend sailing. Or, if it has to be the day itself, ask about a private charter, where the date and time are arranged with you.</p><p>Either way, look at the calendar first. It is easier to plan an evening around a sailing that exists than to hope one appears.</p><h2>3. Decide whether it is a surprise</h2><p>A surprise takes one extra step: tell the people who can help.</p><ul><li><p><strong>Tell the operator when you book or enquire.</strong> Say that it is an anniversary, which one, and whether your partner knows.</p></li><li><p><strong>Have a reason ready.</strong> A sunset cruise for no particular reason is a perfectly believable plan for a weekend.</p></li><li><p><strong>Keep the confirmation out of sight.</strong> Booking emails arrive straight away, so use an inbox your partner does not read.</p></li></ul><p>If you are hosting a larger surprise with family aboard, give one other person the plan and the timings. It should not all rest on you on the day.</p><h2>4. Plan the toast</h2><p>The rule that catches people out: <strong>no outside food or drink is permitted on board.</strong> That includes the bottle you have kept since the wedding.</p><p>It is easily solved if you raise it early. There is a licensed bar on board, and on a private charter the catering is arranged ahead through the operator''s culinary partners, from grazing boards and canapés to a private chef. If a particular bottle or a cake matters to the evening, ask about it when you enquire, not on the dock.</p><h2>5. Think about the photographs</h2><p>An anniversary is an evening worth a picture of the two of you together, and that needs a third person. On the sunset cruise, ask another guest. On a charter, give the job to someone before you board.</p><p>The light is kindest in the hour before sunset. There is more on this in our guide to <a href="/boattime-news/getting-good-photographs-on-a-boat-a-guide-for-hosts-and-guests">getting good photographs on a boat</a>.</p><h2>6. Get the arrival and the weather right</h2><p>Boarding is at Marina Mirage Seaworld Drive, Main Beach, about ten minutes from Surfers Paradise and fifteen from Broadbeach. The boat leaves on schedule, so allow more time than you think you need.</p><p>Sun Goddess has an indoor lounge as well as the open foredeck and upper sun deck, so a grey evening changes the view without ending the plan. Our guide to <a href="/boattime-news/rain-wind-and-the-broadwater-what-the-weather-means-for-your-day-on-the-water">what the weather means for a day on the water</a> covers the rest.</p><p>If older relatives are coming to a milestone celebration, read <a href="/boattime-news/bringing-less-mobile-guests-on-a-boat-what-to-check-before-you-book">bringing less mobile guests on a boat</a> before you send the invitations.</p><h2>Frequently asked questions</h2><h3>Is the sunset cruise private?</h3><p>No. The Luxury Scenic Sunset Cruise is booked seat by seat, so other guests will be on board. For the boat to yourselves, enquire about a private charter.</p><h3>Can we bring our own champagne or a cake?</h3><p>No outside food or drink is permitted on board. There is a licensed bar, and on a private charter you can ask for something particular when the catering is arranged.</p><h3>What if our anniversary falls on a weekday?</h3><p>The sunset cruise sails on Saturdays and Sundays. Choose the nearest weekend sailing, or ask about a private charter for the day itself.</p><h3>How many people can we invite?</h3><p>On the sunset cruise, as many as there are seats left on your sailing. On a private charter, Sun Goddess takes up to 135 guests by day and Mermaid Spirit up to 150.</p><h3>What happens if it rains?</h3><p>Sun Goddess has an indoor lounge, so the evening goes ahead under cover. The weather guide linked above explains what changes and what does not.</p><h2>Start with the date</h2><p>For two seats, pick your sailing on the <a href="/luxury-broadwater-cruise">Luxury Scenic Sunset Cruise</a> page. For a boat of your own, send the date, the number of guests and the anniversary you are celebrating through the <a href="/private-yacht-charter">private yacht charter</a> page.</p>',
  ARRAY['Charter']::text[],
  ARRAY['anniversary', 'romantic', 'milestone', 'celebration', 'gold coast', 'broadwater']::text[],
  ARRAY['Article', 'FAQPage']::text[]
)
on conflict (slug) do nothing;
