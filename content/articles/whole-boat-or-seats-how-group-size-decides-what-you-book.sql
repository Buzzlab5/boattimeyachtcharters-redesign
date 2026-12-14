-- Draft article for the Boattime posts table.
-- Generated from whole-boat-or-seats-how-group-size-decides-what-you-book.md by build_sql.py. content is HTML, which is what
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
  'whole-boat-or-seats-how-group-size-decides-what-you-book',
  'Whole Boat or Seats? How Group Size Decides What You Book',
  'Whole Boat or Seats? How Group Size Decides What You Book',
  'A group of eight and a group of eighty book the water in different ways. How headcount decides between a whole vessel and seats on a scheduled sailing.',
  'whole boat or seats for a group',
  'The first question is not which boat. It is how many of you there are, because that decides whether you take the whole vessel or book seats on a sailing.',
  'Boattime Yacht Charters',
  5,
  false,
  '/private-charter.jpeg',
  'Sun Goddess under way on the Gold Coast Broadwater on a clear day',
  'https://www.boattimeyachtcharters.com/boattime-news/whole-boat-or-seats-how-group-size-decides-what-you-book',
  '<p>Most people start planning a day on the water by looking at boats. The better first question is how many of you there are. Headcount decides whether you take a whole vessel for yourselves or book seats on a sailing that is already running, and those are two different ways to book.</p><p>If you already know you want the vessel to yourselves, the page that takes the enquiry is <a href="/private-yacht-charter">private yacht charter on the Gold Coast</a>. If you would rather book seat by seat, the scheduled sailing is the <a href="/luxury-broadwater-cruise">Luxury Scenic Sunset Cruise</a>.</p><h2>1. The two ways to book</h2><p><strong>A whole-vessel charter</strong> means the boat, the crew, the route and the timing are yours. You choose the day and the hours, the menu is built around your event, and nobody else is on board.</p><p><strong>Seats on a scheduled sailing</strong> means you join a cruise that runs at a set time. You book as many seats as you need and the rest of the boat is shared with other guests.</p><p>Neither is the better choice in general. One of them is the better fit for the number of people you are bringing.</p><h2>2. Under about 20 guests</h2><p>A whole-vessel charter suits groups from about 20 people upward. Below that, seats on a scheduled sailing are usually the natural fit.</p><p>The Luxury Scenic Sunset Cruise sails on Saturdays and Sundays aboard Sun Goddess. Boarding is at 4:30 PM, departure is at 5:00 PM and the return is at 7:30 PM.</p><p>An adult ticket is $79 (December 2026). The current price is on the <a href="/luxury-broadwater-cruise">sunset cruise booking page</a>.</p><p>For a couple, a family or a table of friends, this gives you the superyacht and the sunset with nothing to organise beyond the booking.</p><h2>3. Between 20 and 60 guests</h2><p>This is the range where both options are open, so it is the range where the decision is a real one.</p><p>Each sunset sailing has 100 seats, so a group of 20 to 60 can book together when a whole vessel is outside the budget. Book early if you want a particular date, because the seats are shared with everyone else booking that sailing.</p><p>Take the whole vessel instead if any of these matter to you:</p><ul><li><p>You want a day or a time that is not a weekend sunset</p></li><li><p>You want speeches, a presentation or your own music</p></li><li><p>You want a menu and a bar set up for your event</p></li><li><p>You want a swim stop or a route of your own</p></li><li><p>You want the event to be private</p></li></ul><p>If none of those matter, seats will do the job well.</p><h2>4. From 60 up to 150 guests</h2><p>At this size a whole-vessel charter is the answer. Sun Goddess carries up to 135 guests on a day charter. Mermaid Spirit carries up to 150.</p><p>The two vessels are different in shape. Sun Goddess is a 114 ft superyacht with two entertainment decks and two licensed bars. Mermaid Spirit is a 100 ft tri-deck catamaran with three full decks. Tell the team your number and the kind of event, and they will help you choose between them.</p><h2>5. Count properly before you enquire</h2><p>A firm number makes everything after it easier. Before you enquire, settle three things:</p><ol><li><p><strong>Who is certain and who is a maybe.</strong> Give the certain number and say how far it might grow.</p></li><li><p><strong>Children.</strong> Count them in the total.</p></li><li><p><strong>Anyone who needs help boarding.</strong> Say so at the start, so the team can check what is needed before you book.</p></li></ol><h2>6. How people get there</h2><p>Both options depart from Marina Mirage on Seaworld Drive, Main Beach, with free parking. For a large group, maxi taxis are the most popular way to arrive together.</p><h2>Can a small group charter the whole boat?</h2><p>Yes. Sun Goddess can be chartered for a private sunset cruise for two. The point about 20 guests is where a charter usually starts to suit a group, not a minimum.</p><h2>Can we bring our own food and drink?</h2><p>No. Outside food and drink are not permitted on board either vessel. On a charter, catering comes from Boattime''s culinary partners and drinks are served from the licensed bars.</p><h2>What if our numbers change after we book?</h2><p>Tell the team as soon as you know. On a charter the menu is built around your headcount, so a change in numbers is a change in catering. On a scheduled sailing, extra seats depend on what is left on that date.</p>',
  ARRAY['Charter']::text[],
  ARRAY['group size', 'event planning', 'guest numbers', 'private charter', 'gold coast', 'broadwater']::text[],
  ARRAY['Article', 'FAQPage']::text[]
)
on conflict (slug) do nothing;
