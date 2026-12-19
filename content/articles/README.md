# Article drafts, ready to load

Articles live in the Supabase `posts` table, not in this repository, so a pull
request cannot publish one. These files are the drafts in a form that loads in
one step, and the owner's approver still decides whether they go live.

## How to load one

**Either** open `/admin`, create a post, and copy each field from the `.md`
file's front matter into the matching field in the form.

**Or** paste the matching `.sql` file into the Supabase SQL editor and run it.
Each insert sets `published = false`, so nothing goes live until someone ticks
Published in the admin. Each one is also `on conflict (slug) do nothing`, so
running it twice is safe.

## What is in here, and why

Both drafts answer a query where this site was measured on 23 October 2026 as
ranking nowhere, or as needing defending. The measurement is in the Asri record
at `clients/boattime/seo/rankings-2026-10-23.md`.

| File | Query it answers | Why |
|---|---|---|
| `christmas-end-of-year-boat-parties-gold-coast` | "christmas party boat gold coast" and its variants | Nothing from this site appeared in the top 30. The competing results are venue directories that list by capacity, which is exactly what this buyer searches. Eight December sunset sailings were holding 787 unsold seats when Rezdy was read on 23 October |
| `what-happens-on-a-gold-coast-sunset-cruise` | The three questions Google's own "People also ask" box returned for "gold coast sunset cruise" | This site is already on page one at about position four for that term. The job is to defend it and to be the source an AI answer quotes, not to chase it |
| `gold-coast-yacht-wedding-planning-guide` | "gold coast yacht wedding" and its variants | `/wedding-yacht-charter` receives **zero** in-body links from any of the 39 published articles, because not one of them is about weddings. The October citation pass found that answer held by Easy Weddings and Bridebook, with Boat Time named in September and not in October |
| `how-much-does-it-cost-to-charter-a-yacht-on-the-gold-coast` | "How much does it cost to hire a yacht on the Gold Coast", which Google itself returned in the "People also ask" box for "private yacht charter gold coast" | Verified demand, and the page currently holding that answer is a competitor's guide. Charter has no published rate, so the article answers the mechanism rather than inventing a figure |

## Every figure in these drafts

Read from the Rezdy Supplier API on 23 October 2026. If a price, a date or a
duration has changed since, fix it here before loading, because the booking
system is the source of truth for this account and the website is not.

No review count, no star rating and no award appears in either draft. There is
no verified source for any of the figures this site has published for those.

## The rule every future article follows, added 10 November 2026

**An article may not carry a money page's head term at the front of its title
tag.** This is not style. It is measured.

Across 13 October to 9 November the sunset and Broadwater cluster held nine
Boattime URLs. `/luxury-broadwater-cruise`, which takes the booking, had 2,210
impressions and 45 clicks. The eight articles around it had 1,196 impressions
and **4 clicks between them**, and the two that lead with the booking page's own
head term took one click each while sitting directly above or below it in the
results.

The two best-performing articles in the same cluster are the two that answer a
specific question and carry no head term:

| Article | Position |
|---|---|
| `sunset-cruise-vs-dinner-cruise-gold-coast-which-is-right-for-you` | **5.4** |
| `what-time-do-sunset-cruises-leave-on-the-gold-coast-best-times-explained` | **5.7** |
| `gold-coast-sunset-cruise-the-complete-guide-to-cruising-the-broadwater` | 11.7 |
| `how-to-choose-the-best-sunset-cruise-on-the-gold-coast` | 33.6 |

A specific question ranks and does not compete. A "complete guide" carrying the
head term competes and does neither well.

So, before writing:

1. Pull Search Console for the last 28 days by query and page.
2. List the head commercial queries a money page already owns.
3. The new article may not target any of them, or a close variant, in its
   title, H1 or slug. Informational long tail only.
4. Link to the money page for the topic, early, with an anchor that names the
   product.

`_retitle-sunset-cannibals.sql` is the repair for the two that broke this rule
before it was written down.

## State of this folder, checked 13 November 2026

**All four October drafts are live, and all four are live as raw Markdown.**
Each slug returns 200. Each page has zero `<h2>`, zero `<h3>` and one `<p>`,
with literal `##` and `**` in the text, because `components/ArticlePage.tsx`
injects `posts.content` as HTML and the SQL Asri supplied held Markdown. The
FAQ schema is missing on all four for the same reason. The fault is in the
files, not in how they were loaded.

| File | What to do | State |
|---|---|---|
| `_fix-markdown-content.sql` | **Run this first.** Replaces `content` on the four live rows with the same words as HTML. Touches only rows still holding Markdown, so it is safe to run twice | Not run |
| `planning-a-work-event-on-the-water-organisers-checklist.sql` | New draft, already HTML, `published = false` | Not loaded |
| `_retitle-sunset-cannibals.sql` | Nothing | Run: both live titles are the new ones |
| The four October `.sql` files and `_load-all.sql` | Nothing. They are `on conflict (slug) do nothing`, so they are inert now the rows exist. **Do not reuse them as a pattern**: their `content` is Markdown | Superseded |

## How a draft becomes SQL from now on

`python3 build_sql.py insert <slug>` reads `<slug>.md` and writes `<slug>.sql`
with `content` as HTML: `<h2>`, `<h3>`, `<p>`, `<ul>`, `<ol>`, `<strong>` and
`<a>`. It stops with an error on any Markdown it does not handle, rather than
passing it through. `python3 build_sql.py fix <slug>` prints an `update` for a
row that is already live.

## The new draft, and the check it passed

`planning-a-work-event-on-the-water-organisers-checklist` is for the person
handed a team day or client evening. It links to `/corporate-yacht-charter` in
its second paragraph with the anchor "corporate yacht charter on the Gold
Coast".

The head terms `/corporate-yacht-charter` holds in Search Console are
"corporate yacht charter", "corporate cruise charter", "corporate yacht
events", "yacht corporate events" and "corporate boat hire gold coast". None
appears in the article's title, H1 or slug. That list is from the 28 days to
11 November: Search Console could not be re-pulled on 13 November.

Its figures: vessel capacities from `lib/vessels.ts`, the event details from
`CORPORATE_FAQS` in `lib/faqs.ts`, and the sunset cruise's $79 adult price, 100
seats and Saturday and Sunday sailings from Rezdy, read on 13 November 2026.

## The FAQ schema reads the FAQ section

`extractFAQ()` in `app/boattime-news/[slug]/page.tsx` used to emit the first ten
headings of any kind as questions. An article with eight section headings above
its FAQ published those as its FAQ schema and never reached the real questions.
It now reads only the section under an `<h2>` reading "Frequently asked
questions" when there is one, and behaves as before when there is not. So end
every article with that heading and put each question in an `<h3>`.

## State of this folder, checked 15 November 2026

| File | State, read live today |
|---|---|
| `_fix-markdown-content.sql` | **Run.** The four October articles now render headings (7 `<h2>` on the sunset article, 5 on the Christmas one) and no literal `##` |
| `planning-a-work-event-on-the-water-organisers-checklist.sql` | **Not loaded.** The slug returns 404 |
| `planning-a-birthday-on-a-boat-a-hosts-guide.sql` | New today, HTML, `published = false`. Not loaded |

## The new draft, and the check it passed

`planning-a-birthday-on-a-boat-a-hosts-guide` is for the person hosting a
milestone birthday. It links to `/private-yacht-charter` in its second paragraph
with the anchor "private yacht charter on the Gold Coast", and again at the end.

Why birthdays: Search Console (28 days to 11 November) shows a cluster of
birthday queries landing on the homepage at positions 20 to 41 and on
`/private-yacht-charter` at 60 to 84, with no article answering any of them
("birthday yacht rental", "yacht hire gold coast birthday party", "yacht rentals
for birthdays", "rent a yacht for birthday party"). None of those is a head term
a money page ranks for.

The head terms `/private-yacht-charter` holds are "private boat hire gold
coast", "luxury yacht hire gold coast", "gold coast private charters or tours",
"luxury yacht charter gold coast" and "yacht hire gold coast". None appears in
the article's title, H1 or slug. Search Console could not be re-pulled on 15
November (the Windsor account is over its plan limit), so that list is from the
11 November pull.

Its figures: vessel capacities, bars and sound from `lib/vessels.ts`; boarding,
parking, maxi taxis, the swim stop, the evening route, catering and
accessibility from `lib/faqs.ts`; the five o'clock sunset package from the
homepage FAQ; and the sunset cruise's 150 minute duration
from Rezdy (`P4APMF`), read on 15 November 2026. No price (the gate flagged an in-copy price with no source line, and a price in an article rots while Rezdy moves; the booking page carries it), no review count
or rating appears.

One inconsistency found in the site's own FAQs, not touched: `PRIVATE_FAQS` says
there are fridges, eskies and ice on board, while the homepage FAQ says no
external food or beverages are permitted. The article follows the homepage
rule. Worth one line from the owner on which is current.

## State of this folder, checked 19 November 2026

The 13, 15 and 17 November drafts are all live and all render as HTML: each
slug returns 200, with 22, 16 and 18 `<h2>` and no literal `##` in the page.
Nothing in this folder is waiting on a SQL run except the draft below.

## The new draft, and the check it passed

`taking-children-on-a-boat-trip-a-parents-planning-guide` is for a parent
planning a family outing. It links to `/luxury-broadwater-cruise` in its second
paragraph with the anchor "Luxury Scenic Sunset Cruise", to
`/private-yacht-charter` in the same paragraph, and to both again at the end.

Why families: no article on this site answers a parent's questions, and the
only family query in Search Console ("family boat gold coast", homepage at
51.5) has no page built for it. The sunset cruise is the product a family can
actually buy: Rezdy's direct product `P4APMF` sells Child (3 - 13) and Infant
(under 3) tickets, with 23 sessions loaded to 31 January when read on 19
November 2026.

Head terms the money pages hold in the 28 days to 11 November, at position 20
or better: `/luxury-broadwater-cruise` "sunset cruise gold coast", "gold coast
sunset cruise(s)"; the whale page "whale cruise gold coast", "gold coast whale
watching cruise"; `/corporate-yacht-charter` "corporate yacht charter",
"corporate cruise charter"; `/wedding-yacht-charter` "wedding charter boat",
"luxury yacht weddings". None appears in the title, H1 or slug. Search Console
could not be re-pulled on 19 November (Windsor over its plan limit), so the list
is from the 11 November pull.

Its figures: the indoor lounge, foredeck and upper sun deck on Sun Goddess from
`lib/vessels.ts`; calm Broadwater waters, boarding and free parking from
`lib/faqs.ts`; no outside food or drink from the Sun Goddess FAQ in
`lib/vessels.ts`; the 150 minute duration and the child and infant ticket types
from Rezdy (`P4APMF`). No price, no age band beyond "the ticket page lists the
age bands" (the agency product `PUQKEN` uses 2 to 13 where the direct product
uses 3 to 13, so the article does not commit to either), and no review count or
rating.

## State of this folder, checked 23 November 2026

The 19 and 21 November drafts both return 200 live. Nothing in this folder is
waiting on a SQL run except the draft below.

## The 23 November draft, and the check it passed

`getting-to-marine-stadium-jetty-a-departure-day-guide` answers the land half
of a cruise: where the pontoon is, how to get there, parking, when to arrive,
what to bring and access. It links to `/luxury-broadwater-cruise` and
`/private-yacht-charter` in its second paragraph, and to both plus
`/corporate-yacht-charter` at the end.

Why: none of the 48 live articles in the sitemap (read 23 November) is about
the departure point, while every booking ends at it. Keyword Planner (27
October, AU) puts "main beach gold coast" at 1,600 a month at competition 9 and
"the spit main beach" at 170, so local, low-competition place terms exist that
no money page targets.

Head terms checked, from the 11 November pull because Windsor still refuses
Search Console on 23 November (Free plan, 7 accounts against 1): none of the
money pages' head queries appears in the title, H1 or slug.

Its facts: location, drive times, free parking and the overnight towing note,
maxi taxis, two bars per vessel, covered decks, all-weather running, no
wheelchair access and the motion sickness timing, all from `lib/faqs.ts`;
boarding at 4:30pm from `lib/cruise-faqs.ts`; the 5pm departure from Rezdy
`P4APMF`, read 23 November (every session to 20 February starts at 17:00). No
price, no count, no rating.

## State of this folder, checked 25 November 2026

The departure point went back to Marina Mirage on 24 November
(`_revert-departure-to-marina-mirage.sql`), and that script has been run: the
live `/luxury-broadwater-cruise` names Marina Mirage Seaworld Drive and
`getting-to-marine-stadium-jetty-a-departure-day-guide` returns 404, so the
old guide is hidden as intended. Its `.md` and `.sql` stay here as the record
and are **superseded: do not republish that row.**

## The 25 November draft, and the check it passed

`getting-to-marina-mirage-a-departure-day-guide` is the rewrite the 24 November
script asked for: the same land-side guide, for Marina Mirage. It has a new
slug because the old one carries the old place name. It links to
`/luxury-broadwater-cruise` and `/private-yacht-charter` in its second
paragraph, and to both plus `/corporate-yacht-charter` at the end. It does not
use the words the revert script searches for (the old place names and the two
old words for the boarding point), so that script's closing `select` still
returns only the hidden row after this one is loaded.

Head terms checked from the 11 November pull, because Search Console could not
be read on 25 November (Windsor has paused every read on its Free plan): none
of the money pages' head queries appears in the title, H1 or slug.

Its facts: the departure point from Rezdy `P4APMF` (`locationAddress` reads
Marina Mirage Seaworld Drive, Main Beach 4217) and `lib/faqs.ts`; the street
number, 74 Seaworld Drive, from marinamirage.com.au; drive times, free parking
and the overnight towing note, maxi taxis, two bars per vessel, covered decks,
all-weather running, no wheelchair access and the motion sickness timing from
`lib/faqs.ts`; boarding at 4:30pm from `lib/cruise-faqs.ts`; the 5pm Saturday
and Sunday departure from Rezdy, read 25 November (every session to 27
February starts at 17:00, on a Saturday or a Sunday). No price, no count, no
rating.

**One thing for the owner to confirm before this is published.** Marina
Mirage's own site reports the centre is under redevelopment, with demolition
of the old shopping centre reported in March 2026, while its marina page still
lists complimentary undercover parking. The article says parking is free, as
this site's FAQs do, and tells guests to follow the signs on the day. If
parking or the walk to the boat has changed during the works, that paragraph
and the FAQs in `lib/faqs.ts` both need the current instructions.

## Added 27 November 2026: a proposal planning guide

`planning-a-proposal-on-the-water-what-to-settle-first` is for the person
planning to propose on a boat: a private charter or two seats at sunset, how to
time the question, who to tell beforehand, the no outside food or drink rule,
weather and arrival. It links to `/private-yacht-charter` and
`/luxury-broadwater-cruise` in its second paragraph and again at the end.

Why this topic. In the 11 November Search Console pull, "romantic yacht",
"romantic boat hire" and "romantic boat" reached this site 74 times between
them and landed on the homepage or the wedding page at positions 59 to 84, with
no clicks. No article and no money page answers them. Valentine's Day was
considered and dropped, because `/valentines-day` already holds those queries.

Head terms checked from the same 11 November pull, because Search Console
still could not be read on 27 November (Windsor has paused every read on its
Free plan): none of the money pages' head queries appears in the title, H1 or
slug.

Its facts: the sunset cruise's 150 minutes, 17:00 Saturday and Sunday
departures, licensed bar and "nibbles share plate for two" from Rezdy
`P4APMF`, read 27 November (36 sessions to 28 March 2027, all 17:00); the
departure point from the same product's `locationAddress` and `lib/faqs.ts`;
guest capacities from `lib/vessels.ts`; bars, catering partners, the no
external food or drink rule, covered decks and drive times from `lib/faqs.ts`.
No price, no count, no rating, no sunset time.

**Two things the article deliberately does not promise**, because no source
says them: that the crew will stage anything for a proposal, and that a
photographer may come aboard a ticketed cruise. It tells the reader to ask.
If the owner has a standing answer to either, add it before publishing.

## Added 29 November 2026: where a day charter goes

`wave-break-island-and-beyond-where-a-day-on-the-broadwater-takes-you` is for
the person who has decided on a boat and has not thought about the route: the
swim stop at Wave Break Island, Sovereign Islands, Sanctuary Cove, Jumpinpin,
the longer runs into Moreton Bay, and how a route is settled. It links to
`/private-yacht-charter` and `/luxury-broadwater-cruise` in its second
paragraph and again at the end.

Why this topic. None of the live articles covers where a charter goes; the one
route article is about the sunset cruise. In the 11 November Search Console
pull "boat charters to wavebreak island" reached the homepage at position 16.6
on 5 impressions, and no money page holds a destination query.

Head terms checked from the same 11 November pull, because Search Console
still could not be read on 29 November (Windsor has paused every read on its
Free plan): none of the money pages' head queries appears in the title, H1 or
slug.

Its facts: the destinations list, the three hour swim stop at Wave Break
Island, the evening route, calm protected water, the skipper setting the
route, the offshore caveat, bars, catering and the no external food or drink
rule from `lib/faqs.ts`; Mermaid Spirit's water equipment and both guest
capacities from `lib/vessels.ts`. The geography was read at source on 29
November: the Broadwater as a shallow estuary behind South Stradbroke Island,
Jumpinpin as the channel between North and South Stradbroke, Sovereign Islands
within Paradise Point, Sanctuary Cove at Hope Island near the Coomera River
mouth. No price, no travel time, no count, no rating.

**Two things the article deliberately leaves thin**, because no source could
be read for them: what Wave Break Island is beyond a swim stop, and where the
Scottish Prince wreck lies. The article names the wreck as a place to ask
about and says nothing else. **One for the owner:** the site lists water
equipment for Mermaid Spirit only, so the article tells the reader to ask what
is available on Sun Goddess. If she carries any, add it before publishing.

## Added 1 December 2026: what the weather means for a day on the water

`rain-wind-and-the-broadwater-what-the-weather-means-for-your-day-on-the-water`
is for the host or ticket holder watching the forecast. None of the 51 live
articles answers "what if it rains" across both the charter and the sunset
cruise, and the answer currently sits in three separate FAQ blocks and a
terms page.

Head terms checked from the 11 November Search Console pull, because Search
Console still could not be read on 1 December (Windsor has paused every read
on its Free plan): none of the money pages' head queries appears in the title,
H1 or slug. It links to `/private-yacht-charter` and
`/luxury-broadwater-cruise` in paragraph two.

Its facts: covered decks and interior spaces, calm protected water, the
offshore caveat, the skipper reading the day and the seasickness advice from
`lib/faqs.ts`; Sun Goddess's indoor lounge, foredeck and sun deck from
`lib/vessels.ts`; the operator cancellation, client cancellation, change and
late arrival wording from `app/terms-and-conditions/page.tsx`; the sunset
cruise's two air-conditioned decks and its ticket terms (final once confirmed,
alternative date, credit or refund at management discretion on an operator
cancellation, reseller terms) from Rezdy `P4APMF`, read on 1 December. No
price, no percentage, no weather statistic, no rating.

**One for the owner:** the article repeats the ticket terms as Rezdy holds
them. If the refund practice on a weather cancellation is more generous than
"at management discretion", say so before publishing.

## Added 3 December 2026: bringing a guest who finds steps hard

`bringing-less-mobile-guests-on-a-boat-what-to-check-before-you-book` is for
the host with a grandparent or a less mobile guest on the list. None of the
live articles answers it, and the honest answer (not wheelchair accessible, a
step up from the marina, a week of notice for an exception) sits in one
homepage FAQ.

Head terms checked from the 11 November Search Console pull, because Search
Console still could not be read on 3 December (Windsor has paused every read
on its Free plan): none of the money pages' head queries appears in the title,
H1 or slug. It links to `/private-yacht-charter` and
`/luxury-broadwater-cruise` in paragraph two.

Its facts: the accessibility answer, the week of notice, the electric
wheelchair rule, the departure point and the protected water wording from
`lib/faqs.ts`; the deck layouts of both vessels from `lib/vessels.ts`; the
sunset cruise's air-conditioned decks from `components/CruisePageBroadwater.tsx`.
No price, no count, no rating, and no promise that any particular guest can
board.

**Two for the owner.** The homepage FAQ says the charters are "currently not
wheelchair accessible" while the corporate page FAQ says "We welcome guests
with limited mobility". Both can be true, and a reader who sees only the
second may expect more than the first allows, so the article follows the
stricter wording. And the article tells the reader to ask where the toilets
are in relation to their deck, because no source here says. If one deck is
the right answer for a less mobile guest on each vessel, add it before
publishing.

## Added 15 December 2026: a bucks party planning guide

`planning-a-bucks-party-on-the-water-an-organisers-guide` is for whoever has
been handed the bucks. The live hens guide has no bucks counterpart, and
none of the 57 articles in `sitemap.xml` (read 15 December) answers a bucks
question. Keyword Planner (13 October, AU) returned a small bucks cluster
("bucks party boat gold coast", "gold coast bucks party cruise", "gold coast
bucks cruise") that no page on this site is built for.

It is written to differ from the hens guide rather than repeat it: the active
day and Mermaid Spirit's water equipment lead, and the rules the two share
(no outside food or drink, boarding, transport) are kept short with links to
the food and drink, group size and weather guides.

Head terms: Search Console could not be read on 15 December (Windsor has
paused every read on its Free plan, the eighth run running), so the check
used the 11 November pull. None of the money pages' head queries appears in
the title, H1 or slug, and the words "boat party" are kept out of all three.
It links to `/private-yacht-charter` and `/luxury-broadwater-cruise` in
paragraph two and again at the end.

Its facts: capacities, bars, Bose sound, Mermaid Spirit's jet skis, paddle
boards, scuba gear, stinger-proof pool, DJ deck and sky deck from
`lib/vessels.ts`; the day and evening starting points, swim stop, evening
route, catering partners, no external food or drink, departure point, drive
times, parking, maxi taxis and the accessibility answer from `lib/faqs.ts`;
the sunset cruise's 150 minutes and its Saturday and Sunday 17:00 sailings
from Rezdy `P4APMF`, read 15 December (14 sessions to 31 January, all 17:00).
No price, no count, no rating.

**Three for the owner before this is published.** Whether Boat Time takes
bucks groups at all, and on what terms: no page on this site says either way,
and if there is a deposit, a conduct rule or a minimum spend for these
groups, the article should say so. How the jet skis are run when a bar is
open: the article tells the reader to ask rather than promising they can be
used. And whether Sun Goddess carries any water equipment, carried from the
29 November note.

## Added 17 December 2026: a run sheet for a party on the water

`a-run-sheet-for-a-party-on-the-water-planning-the-hours` is for the host who
has a date and a boat and now has to fill the hours. The occasion guides say
what to decide; none of the live articles says how long to book or what order
the day runs in.

Head terms: Search Console could not be read on 17 December (Windsor has
paused every read on its Free plan), so the check used the 11 November pull.
None of the money pages' queries appears in the title, H1 or slug. It links to
`/private-yacht-charter` and `/corporate-yacht-charter` in paragraph two.

Its facts: the 12pm island day with a four hour minimum and the 5pm evening
with three hours, from the package copy on the private and corporate charter
pages; late arrivals, written change requests and variable return times from
`app/terms-and-conditions/page.tsx`; screens and audio, the departure point and
maxi taxis from `lib/faqs.ts`; the three week deadline from the menu, as used
in the food and drink guide; the sunset cruise's days, time and length from
Rezdy `P4APMF`, read 17 December. The two sample run sheets are planning
examples and the article says so. No price, no count, no rating.

**Two for the owner before this is published.** The package copy gives the
midday day a four hour minimum, while the private charter FAQ describes a
three hour day charter with a swim stop. The article follows the package copy;
say which is current. And check that the two sample run sheets match how the
crew would run those hours.

**Considered and dropped: a guide to an overnight stay on Mermaid Spirit.** The
wedding page says "Overnight Currently Unavailable", while the private and
corporate charter pages, the vessel page and four live articles still offer 22
overnight guests. That needs one answer from the owner first.

## Added 19 December 2026: what to wear on a boat

`what-to-wear-on-a-boat-a-guests-guide-by-time-of-day` is for the guest, not
the host. Eight live articles tell a host to think about shoes and clothes;
none answers the guest who has the invitation and the question.

Head terms: Search Console could not be read on 19 December (Windsor has
paused every read on its Free plan, tenth run), so the check used the 11
November pull and the 30 November read of the Search Console screen. None of
the money pages' queries appears in the title, H1 or slug. It links to
`/private-yacht-charter` and `/luxury-broadwater-cruise` in paragraph two.

Its facts: the step up from the marina, the covered decks and interiors, the
Wavebreak Island swim stop on day charters and the evening route from
`lib/faqs.ts`; the cooler evening and the glare on the way out from the live
sunset cruise article; the sunset cruise's days, time and length from Rezdy
`P4APMF`, read 19 December. The clothing advice is general advice and is
written as advice. No price, no count, no rating.

**Two for the owner before this is published.** No page on this site states a
dress code or a shoe rule, so the article says Boattime does not publish one:
if either vessel has a shoes-off or no-heels rule, the article should state
it. And say whether towels are supplied on a day charter; the article tells
guests to bring one.
