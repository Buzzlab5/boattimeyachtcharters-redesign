-- Draft article for the Boattime posts table.
-- Generated from giving-a-day-on-the-water-as-a-gift-how-our-vouchers-work.md by build_sql.py. content is HTML, which is what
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
  'giving-a-day-on-the-water-as-a-gift-how-our-vouchers-work',
  'Giving a Day on the Water as a Gift: How Our Vouchers Work',
  'Giving a Day on the Water as a Gift: How Vouchers Work',
  'What a cruise gift voucher covers, what it costs, how the person you give it to chooses their date, and when a private charter makes the better present.',
  'cruise gift voucher',
  'A ticket with no date on it is the easiest present to give and the easiest to get wrong. Here is what the voucher covers, how the date gets chosen, and the questions worth settling before you wrap it.',
  'Boattime Yacht Charters',
  4,
  false,
  '/sun-goddess-main.jpeg',
  'Sun Goddess, a 114 ft superyacht, on the Gold Coast Broadwater',
  'https://www.boattimeyachtcharters.com/boattime-news/giving-a-day-on-the-water-as-a-gift-how-our-vouchers-work',
  '<p>Most presents are chosen for the day they are opened. A voucher for an evening on the water is chosen for a day nobody has picked yet, which is exactly why it works: the person you give it to decides when, and who comes with them.</p><p>Our gift voucher is for the <a href="/luxury-broadwater-cruise">Luxury Scenic Sunset Cruise on Sun Goddess</a>, a two and a half hour evening on the Broadwater aboard our 34 metre superyacht. If you have something bigger in mind, a <a href="/private-yacht-charter">private yacht charter</a> is quoted to the group and the day, and we cover that below.</p><h2>What the voucher covers</h2><p>One voucher is one adult seat on the sunset cruise, and it costs $79, the same as an adult ticket booked directly. A seat includes the cruise along the Broadwater, light commentary and a nibbles share plate for two, with a licensed bar on board for drinks. Sun Goddess has two air-conditioned decks with views all the way round.</p><p>If you are giving the evening to a couple, note that a two-adult ticket costs $149 when it is booked as a pair. Ask us how to give that as one present rather than buying two separate vouchers.</p><h2>How the date gets chosen</h2><p>The voucher has no date on it. When the person you give it to is ready, they pick a sailing and book it, and the date is subject to seats being available on that evening.</p><p>The sunset cruise sails on Saturdays and Sundays, departing from Marina Mirage on Seaworld Drive, Main Beach. Weekends through summer fill at different rates, so it is worth telling them to book a few weeks ahead for a particular weekend, such as a birthday or an anniversary.</p><h2>Four things to settle before you wrap it</h2><ol><li><p><strong>Who is going with them.</strong> A voucher covers one adult. If they will bring a partner, friend or children, the other seats are booked at the time. Children aged 3 to 13 travel at a child rate.</p></li><li><p><strong>Whether a baby is coming.</strong> An infant under 3 must be booked ahead of time. A baby who turns up unannounced can be refused boarding for safety reasons.</p></li><li><p><strong>Whether anyone is prone to seasickness.</strong> We cannot supply tablets on board, so anyone who needs one should take it before they arrive.</p></li><li><p><strong>Whether the evening matters more than the date.</strong> If it has to be one particular night, such as a proposal, book the date yourself and give the booking rather than a voucher.</p></li></ol><h2>When a private charter is the better present</h2><p>A voucher suits one or two people who want to join a scheduled evening. For a milestone birthday, a family celebration or a group of friends, the boat itself can be the present: the guest list, the hours and the menu are yours, and there are no other passengers on board.</p><p>Charter is quoted rather than sold by the seat, because the price depends on the vessel, the length of the day and the size of the group. Tell us the occasion and the rough numbers and we will come back with a quote.</p><h2>Frequently asked questions</h2><h3>Can I choose the date for them?</h3><p>Yes. Book the sailing yourself and give the confirmation as the present. A voucher is for when you would rather they chose.</p><h3>Does the voucher cover drinks?</h3><p>The voucher covers the seat, which includes the share plate. Drinks are bought at the licensed bar on board.</p><h3>Can a voucher be used for a private charter?</h3><p>Ask us. Charter is quoted to the day, so it is handled with the office rather than through the online booking.</p><h3>What if the weather turns on the day?</h3><p>A shower moves people inside, because both decks are air-conditioned. Where conditions make a sailing unsafe, it can be delayed, rescheduled or cancelled, and that call is made by the crew running the vessel.</p>',
  ARRAY['Planning']::text[],
  ARRAY['gift voucher', 'gifts', 'sunset', 'birthday', 'anniversary', 'gold coast']::text[],
  ARRAY['Article', 'FAQPage']::text[]
)
on conflict (slug) do nothing;
