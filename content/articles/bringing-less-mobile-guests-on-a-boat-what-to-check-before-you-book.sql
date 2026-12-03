-- Draft article for the Boattime posts table.
-- Generated from bringing-less-mobile-guests-on-a-boat-what-to-check-before-you-book.md by build_sql.py. content is HTML, which is what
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
  'bringing-less-mobile-guests-on-a-boat-what-to-check-before-you-book',
  'Bringing Less Mobile Guests on a Boat: What to Check Before You Book',
  'Less Mobile Guests on a Boat: What to Check Before You Book',
  'Planning a day on the water with a grandparent or a guest who finds steps hard? What boarding involves, what we can and cannot accommodate, and what to tell us a week ahead.',
  'boat trip with limited mobility guests',
  'Most guest lists include someone who finds steps hard. Here is what boarding involves, what we can and cannot accommodate, and what to tell us before you book.',
  'Boattime Yacht Charters',
  5,
  false,
  '/private-charter.jpeg',
  'Sun Goddess under way on the Gold Coast Broadwater on a clear day',
  'https://www.boattimeyachtcharters.com/boattime-news/bringing-less-mobile-guests-on-a-boat-what-to-check-before-you-book',
  '<p>Almost every guest list has someone on it who finds steps hard. A grandparent with a walking stick, a friend recovering from knee surgery, an aunt who uses a wheelchair for longer distances. The question of whether they can come is usually asked late, and it is better asked first.</p><p>This guide sets out what is true on our vessels today, so you can decide before you invite anyone. It applies whether you are planning a <a href="/private-yacht-charter">private yacht charter on the Gold Coast</a>, where the vessel is yours for the day, or booking seats on the <a href="/luxury-broadwater-cruise">Luxury Scenic Sunset Cruise</a>. The short version: our vessels are not wheelchair accessible, boarding involves a step up from the marina, and some needs can be met if we know at least a week ahead.</p><h2>What boarding involves</h2><p>Our boats depart from Marina Mirage Seaworld Drive, Main Beach. Getting on board requires a step up from the marina onto the vessel.</p><p>For a guest who is a little unsteady, one step may be manageable. For a guest who cannot take a step at all, it may not be. That is the first thing to be honest about when you talk to the person you are inviting, and the first thing to tell us.</p><h2>What we cannot do</h2><p>It is kinder to say this plainly than to have someone find out at the marina.</p><ul><li><p><strong>Our charters are currently not wheelchair accessible.</strong></p></li><li><p><strong>Electric wheelchairs are not permitted on board.</strong> This is a safety rule and it does not have exceptions.</p></li><li><p><strong>Space on board can be limited</strong>, depending on the vessel and on what a guest needs.</p></li></ul><h2>What may be possible with notice</h2><p>In some cases an exception may be possible if we are told at least one week before departure. That week is not a formality. It gives our team time to review what the guest needs, arrange adequate crew support, and confirm whether the trip can be accommodated safely.</p><p>The answer is given case by case, and sometimes the answer is no. A week of notice is what makes a yes possible. A request made on the day cannot be assessed properly, so please do not leave it until then.</p><h2>What to tell us</h2><p>The more specific you are, the more useful our answer will be. When you enquire, tell us:</p><ul><li><p>whether the guest can manage a single step with a hand to hold</p></li><li><p>whether they use a stick, a frame or a manual wheelchair, and whether they can leave it to board</p></li><li><p>whether they can manage stairs once on board, or need to stay on one level</p></li><li><p>whether someone is coming with them who will help throughout</p></li><li><p>anything else that affects how they move, sit or stand for a few hours</p></li></ul><h2>Choosing where on the vessel your guest will be</h2><p>Both vessels are spread over more than one deck, so it helps to plan the day around the level your guest will be on.</p><p><strong>Sun Goddess</strong> is 34 metres, or 114 feet, with two entertainment decks. The main deck has an indoor lounge, and there is an open foredeck and an upper sun deck. The sunset cruise sails on air-conditioned decks.</p><p><strong>Mermaid Spirit</strong> is a 30 metre tri-deck catamaran. Her main deck holds the bars, the catering galley and the lounge. The upper deck is an open-air dining terrace, and the sky deck above it is fully open.</p><p>If a guest needs to stay on one level, ask us which deck that should be for your event and what happens on it. If a speech, a cake or a ceremony is planned for an upper deck, ask whether it can be moved so that nobody misses it. That is far easier to settle in advance than on the day.</p><h2>On the water</h2><p>We operate mainly in the protected waters of the Gold Coast Broadwater, where swell is minimal. For a guest who is unsteady on their feet, calm water makes a real difference. If a route heads offshore into open ocean, larger waves are possible, and your skipper reads the day and sets the route accordingly. If steadiness matters for your group, say so, and ask for a route that stays on the Broadwater.</p><h2>A charter or the sunset cruise?</h2><p>On a private charter the day is built around your group. You can raise a guest''s needs when you enquire, and the route, the timing and the layout are discussed with you.</p><p>The sunset cruise is a ticketed sailing shared with other guests. The same rules apply to boarding, and the same week of notice applies. Contact us before you buy tickets for a guest with limited mobility, not after, so you know the answer before anything is paid for.</p><h2>What to ask before you book</h2><ul><li><p>Can our guest board, given what we have told you?</p></li><li><p>Which deck would you suggest they stay on, and what will happen there?</p></li><li><p>Where are the toilets in relation to that deck?</p></li><li><p>Will a crew member be on hand at boarding and when we return?</p></li><li><p>Does our route stay on the Broadwater?</p></li></ul><h2>Frequently asked questions</h2><h3>Are your boats wheelchair accessible?</h3><p>No. Our charters are currently not wheelchair accessible. Boarding requires a step up from the marina, and space on board can be limited depending on the vessel and the guest''s needs.</p><h3>Can a guest with limited mobility come on board?</h3><p>Sometimes, and it depends on the guest. Contact us before booking so we can assess the specific requirements. Exceptions may be possible if we are told at least one week before departure.</p><h3>How much notice do you need?</h3><p>At least one week before departure. That allows our team to review the requirements, arrange adequate crew support and confirm whether the trip can be accommodated safely.</p><h3>Can we bring an electric wheelchair?</h3><p>No. For safety reasons, electric wheelchairs are not permitted on board.</p><h3>Will the water be rough?</h3><p>We operate mainly in the protected waters of the Gold Coast Broadwater, where swell is minimal. If a route goes offshore into open ocean, larger waves are possible, and the skipper sets the route to suit the day.</p>',
  ARRAY['Planning']::text[],
  ARRAY['accessibility', 'limited mobility', 'grandparents', 'boarding', 'planning', 'gold coast']::text[],
  ARRAY['Article', 'FAQPage']::text[]
)
on conflict (slug) do nothing;
