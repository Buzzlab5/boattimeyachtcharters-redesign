# Project Specs — Boattime Yacht Charters Website

## What the app does and who uses it

A luxury marketing website for Boattime Yacht Charters (Gold Coast & Brisbane, AU). Visitors browse cruise experiences, learn about the fleet, and submit booking enquiries. An admin dashboard lets the Boattime team publish and manage news articles without touching code.

## Tech Stack

- **Framework:** Next.js 15 (App Router)
- **Language:** TypeScript
- **Styling:** Tailwind CSS v3 + CSS custom properties (brand tokens)
- **Animations:** GSAP 3 + ScrollTrigger + @gsap/react
- **Fonts:** next/font/google — Cormorant Garamond, Montserrat
- **Deployment:** Vercel
- **Backend:** Supabase (Postgres + Auth + RLS)
- **Supabase packages:** `@supabase/supabase-js`, `@supabase/ssr`

## Pages & User Flows

### Public
1. `/` — Home page (all existing sections)
2. `/boattime-news` — News listing (fetches published posts from Supabase)

### Admin (requires login)
1. `/admin` — Login page (email + password via Supabase Auth)
2. `/admin/news` — Article list: see all posts, toggle published, delete
3. `/admin/news/new` — Create a new article
4. `/admin/news/[id]` — Edit an existing article

Admin routes are protected via middleware — unauthenticated users are redirected to `/admin`.

## Campaign Page — Sky to Sea (Boattime × Gold Coast Helitours)

### What it is & who uses it
A standalone partnership sales/landing page at **`/humpbackhelitours`** promoting a co-branded bundle between **Boattime Yacht Charters** and **Gold Coast Helitours** — witnessing humpback whales from both a luxury yacht (sea) and a helicopter (sky). Built for ad/social traffic; conversion-focused, premium, single-scroll.

### Tech & conventions (matches existing campaign pages)
- Route `app/humpbackhelitours/page.tsx` (metadata only) → renders client component `components/CampaignSkyToSea.tsx`.
- Same design system: `var(--navy)` / `var(--gold)` tokens, Cormorant + Montserrat, GSAP Ken-Burns + parallax hero, inline-styled sections, `Nav` + `Footer` wrappers, Rezdy `<Script>` + `<iframe>` booking widget.
- Co-brand touch: dual logo lockup (Boattime + Gold Coast Helitours), a gold "partnership" eyebrow, subtle heli/sea split motifs — Boattime navy/gold stays the dominant identity.

### Sections (top → bottom)
1. **Hero** — Ken-Burns bg (whale/ocean image as placeholder for a future heli-over-water shot), partnership eyebrow, headline *"Sky to Sea — The Ultimate Gold Coast Experience"* + sub *"Two ways to witness one of nature's greatest journeys."*, dual-brand lockup, primary CTA **Book Now** (→ `#book`), bottom info bar (season / duration / departs / price-from).
2. **The Partnership** — short intro: Boattime (sea) × Gold Coast Helitours (sky) co-present one bundle.
3. **The Experience** — the two halves as cards (Sky: ~scenic heli flight; Sea: luxury whale-watch cruise) + "How it works" 3–4 step timeline.
4. **What's Included** — gold-tick inclusion list (both operators).
5. **Pricing** — bundle price card(s) (dummy figures, clearly placeholder).
6. **Social Proof** — Facebook + Google star blocks (reused pattern) and 2–3 testimonials.
7. **Book Now** (`#book`) — Rezdy iframe (dummy `src` placeholder until the real product exists).

### Decisions / defaults (open to change)
- **Not added to the main nav** (standalone campaign page, like Riverfire/NYE landing patterns for ad traffic). Can be added on request.
- **Helicopter imagery**: none in `/public` yet → styled placeholder block + whale/ocean photos used now; swap in real heli shot when supplied.
- **Rezdy widget**: dummy iframe/placeholder — real product URL to be supplied.
- **Pricing & exact inclusions**: placeholder copy — to be confirmed with Gold Coast Helitours.

### What "done" looks like (this page)
- `npm run build` passes, no TS errors; page renders at `/humpbackhelitours` with no console errors.
- Hero, experience, inclusions, pricing, social proof, and a clearly-marked dummy booking section all present and responsive (mobile overrides via existing `globals.css` patterns).
- Visually consistent with existing premium Boattime pages; co-branding visible but Boattime-led.

## Data Model

### `posts` table (Supabase Postgres)

| Column       | Type        | Notes                          |
|--------------|-------------|--------------------------------|
| id           | uuid        | Primary key, auto-generated    |
| title        | text        | Article title                  |
| slug         | text        | URL-friendly, unique           |
| excerpt      | text        | Short description              |
| content      | text        | Full article body (plain text) |
| image_url    | text        | Image URL                      |
| categories   | text[]      | Array of category tags         |
| published    | boolean     | Default false (draft)          |
| published_at | timestamptz | Set when published = true      |
| created_at   | timestamptz | Auto                           |

### RLS rules
- Public: SELECT where published = true only
- Admin (authenticated): full SELECT, INSERT, UPDATE, DELETE

## Feature — Blog viewer location tracking

### What it is & who uses it
Right now each article only stores a single `views` counter (via the `increment_post_views` RPC) — no information about *who* viewed or *from where*. This feature starts recording each individual view together with the visitor's approximate location (country / region / city), so the admin can see where their blog readers come from.

### How location is detected (no third-party API)
The site is deployed on Vercel, which automatically attaches the visitor's approximate location to every request via headers (`x-vercel-ip-country`, `x-vercel-ip-country-region`, `x-vercel-ip-city`). We read those server-side. **No raw IP address is stored** — only country/region/city. This keeps it privacy-friendly and free (no external geolocation service).
- Note: these headers only exist in production on Vercel. In local dev they're empty → location saved as `Unknown`. That's expected.

### Data model — new `post_views` table (Supabase Postgres)
| Column     | Type        | Notes                                  |
|------------|-------------|----------------------------------------|
| id         | uuid        | Primary key, auto-generated            |
| post_slug  | text        | Which article was viewed               |
| country    | text        | e.g. "AU" (nullable / "Unknown")       |
| region     | text        | State/region (nullable)                |
| city       | text        | City (nullable)                        |
| viewed_at  | timestamptz | Default now()                          |

**RLS rules**
- Public/anon: **cannot** read or write this table directly.
- Inserts happen only through a server API route using the service-role key (bypasses RLS safely on the server).
- Admin (authenticated): SELECT only (to read the breakdown).

The existing `posts.views` counter stays as-is (kept in sync) so nothing else breaks.

### How it works (flow)
1. A visitor opens an article → `ArticlePage` sends a POST to a new route `app/api/track-view/route.ts` with the article slug (replaces the current direct `increment_post_views` RPC call).
2. The route reads the Vercel location headers, then (a) inserts one row into `post_views` and (b) increments `posts.views` — both server-side with the service-role client. `console.log` at start and end per project rules.
3. Admin opens `/admin/news` → each post shows its total views plus a small location breakdown (e.g. top countries: "AU 30 · US 8 · UK 4"). Fetched by querying `post_views` grouped by country.

### Files touched
- `supabase/schema.sql` — add `post_views` table + RLS policies (admin SELECT only).
- `app/api/track-view/route.ts` — **new** API route (insert view + read geo headers + increment counter).
- `components/ArticlePage.tsx` — swap the direct RPC call for a `fetch('/api/track-view')`.
- `components/admin/AdminNewsList.tsx` — show per-post location breakdown.

### Privacy note
Country/region/city are personal-ish data under Australian Privacy Principles / GDPR. We store only coarse location (no raw IP, no names, no tracking cookie), which is the low-risk approach. If you later want a "we collect anonymous location analytics" line in a privacy policy, that's a separate copy task.

### What "done" looks like (this feature)
- `npm run build` passes, no TS errors.
- Opening an article inserts a `post_views` row (verifiable in Supabase) and still bumps `posts.views`.
- Admin list shows total views + a country breakdown per article.
- Anon users cannot read `post_views` directly (RLS verified).
- No console errors.

## Feature — "Kai" AI booking assistant chat widget

### What it is & who uses it
A floating chat widget on the public site. A visitor clicks the launcher, types a question ("do you do sunset cruises for 12 people on 14 March?"), and Kai — an AI booking assistant — answers, checks live availability against our Rezdy account, and shows matching Boattime products as cards inside the chat.

Kai is a **separate, already-deployed service** (`https://kai-six-virid.vercel.app`) that already has a tenant record for us (slug `boattime`, wired to our real Rezdy products). We do not touch Kai's codebase or database. Its JSON API is the entire contract.

Users: public website visitors. No login, no Supabase involvement in this feature at all.

### Why a server-side proxy (not a direct browser call)
Kai's widget API does not send CORS headers, so a browser on `boattimeyachtcharters.com` is not allowed to call it directly. So:

`Browser (our chat component) → our /api/kai/* routes (our server) → Kai's /api/widget/* (their server)`

Our own routes are same-origin, so the browser is happy. Our server-to-server `fetch` isn't subject to CORS at all. Same pattern the sister project `bluepass-redesign` already uses against this backend (`lib/services/kai-core/client.ts`).

### Third-party services
- **Kai** (external AI booking service) — the only new service. No new Supabase tables, no Stripe in this phase.
- Kai internally talks to **Rezdy** (our existing booking system) for live availability/pricing. We never call Rezdy ourselves here.

### Environment variables (add to `.env.local`, and to Vercel for production)
| Key | Value | What it does |
|-----|-------|--------------|
| `KAI_API_BASE_URL` | `https://kai-six-virid.vercel.app` | Where Kai lives |
| `KAI_WIDGET_KEY` | `pk_test_boattime` | Identifies us as the `boattime` tenant |
| `KAI_ORIGIN` | `https://boattimeyachtcharters.com` | Sent as the `origin` header; must match Kai's allowlist for our tenant |

All three are **server-only** (no `NEXT_PUBLIC_` prefix) so the widget key never reaches the browser.

**Allowlist status — verified live, no action needed.** I probed Kai's config endpoint with both origins and both returned `200` with our real tenant payload:
- `https://boattimeyachtcharters.com` → OK
- `http://localhost:3000` → OK

So local dev works as-is; nothing needs adding on the Kai side. If a `403 ORIGIN_NOT_ALLOWED` ever appears later, that's a Kai-side config change, not a bug here.

### Data models
No database. State is per-browser-session and lives in React state only:

| Thing | Where it lives | Notes |
|-------|----------------|-------|
| `conversationId` | React state in the widget | Returned by `/api/kai/session`, sent on every message |
| Message list | React state | Not persisted — closing the tab loses history (acceptable for v1) |
| Config (title, welcome message) | React state, fetched once on open | |

Kai is stateless from our side beyond the `conversationId`. No cookies, no session storage on their end that we manage.

### Our API routes (thin proxies — forward, shape, return; no business logic)

**1. `GET /api/kai/config`** → Kai's `GET /api/widget/config?key=…`
Returns tenant branding + capabilities. Used for the widget title and welcome message.

**2. `POST /api/kai/session`** → Kai's `POST /api/widget/session`, body `{ key }`
Returns `{ conversationId }`. Called once when the widget first opens, or on "start new conversation".

**3. `POST /api/kai/messages`** → Kai's `POST /api/widget/messages`, body `{ key, conversationId, content }`
The main chat turn. Returns the assistant reply plus optional `productCards`, `contactRequest`, `paymentRequest`, `manualInquiry`.

Each route: `console.log` at start and end (project rule), never leaks the widget key to the client, and maps Kai failures to a clean `{ error }` + status.

Shared fetch/config/type code goes in **`lib/kai.ts`** so the routes stay thin.

#### ⚠️ Contract correction — `capabilities` shape
The brief typed `capabilities` as `{ supportedLocales: string[]; pmsProvider: string; enabledFeatures: string[] }`. The **live response has no `supportedLocales` field.** Actual shape returned today:

```
capabilities: {
  supportedChannels: ["WEB_WIDGET"],
  enabledFeatures: ["widget_config", "mock_pms", "boattime_local_demo", "bluepass_stripe_pms_checkout"],
  bookingMode: "MANUAL_INQUIRY",
  pmsProvider: "REZDY"
}
```
There is also a top-level `businessPack` object not mentioned in the brief. Our types will match what the API actually returns, and every field the UI reads will be treated as optional so a Kai-side shape change degrades rather than crashes. **Flagging, not fixing** — if `supportedLocales` is meant to exist, that's a Kai-side change.

### Product cards (the whole point of a custom widget)
Rendered as our own styled cards in the chat stream, directly under the assistant message that produced them.

Price line logic:
| Condition | Shown |
|-----------|-------|
| `priceLabel` present | the label as-is (e.g. `A$159`) |
| `priceLabel` null **and** `dateChecked` true | "Not available on this date" |
| `priceLabel` null **and** `dateChecked` false/absent | "Share your date for pricing" |

**Card actions.** The card is *not* a single big link. Making the whole card clickable was ambiguous — the price line ("Share your date for pricing") reads as an instruction, so a click could equally mean "pick this one" or "open the page", and the surprise was always a page navigation. Each intention now gets its own labelled button:

- **Choose this** (gold, primary) — sends `I'd like the <title>` as a normal chat message, keeping the traveller in the conversation. Disabled while a turn is in flight.
- **View page** (ghost, secondary) — opens `productUrl` in a new tab. Hidden entirely when `productUrl` is null.

**⚠️ Known data issue — flagged, not fixed:** the `productUrl` values Kai has on file for our products point at a demo/localhost URL, not our real product pages. Cards will link wherever Kai says until that's corrected on the Kai side. Nothing in this repo will paper over it.

**⚠️ Also worth a look:** our tenant's `enabledFeatures` currently includes `mock_pms` and `boattime_local_demo`. If those flags mean availability/pricing is coming from mock data rather than the real Rezdy account, live prices in the cards may not be real yet. Kai-side question, not something to fix here.

### Contact capture
If `contactRequest` comes back non-null, show a small inline name / email / phone form.
Validation: name ≥ 2 chars · basic email regex · phone digits ≥ 6.
On submit, it is sent as a **normal chat message** in natural language — `My name is X, email is Y, phone number is Z` — because Kai has no structured contact endpoint and expects it this way.

### Payments — in-chat card form still out of scope
Kai has `POST /api/widget/payments/intent` and `/confirm` for an **in-chat Stripe card form**. That is still **not built** and remains Phase 2.

Live testing showed Kai already returns a working `paymentRequest.checkoutUrl` (a hosted Stripe checkout page). Leaving the traveller to select and copy a 300-character URL by hand was not acceptable, so the booking summary now renders a **"Complete secure payment"** button linking to that URL, opening in a new tab (the chat only lives in memory — navigating away would lose it). When `checkoutUrl` is null we fall back to the original "we'll be in touch to complete payment" note.

This uses only the `checkoutUrl` already present in the Phase 1 response. It does **not** call `payments/intent` or `payments/confirm`.

### Message rendering
- URLs inside Kai's replies are rendered as real links. Long ones display as `hostname/…` (full URL preserved in the `href`) so a checkout link doesn't fill ten lines.
- All message text, card text and payment rows use `overflow-wrap: anywhere`, and `.kai-stream` sets `overflow-x: hidden`. The chat must never scroll sideways.

### Design
Our design system only — **not** Kai's default teal. `branding.primaryColor` from Kai (`#0b4f6c`) is deliberately ignored; it's a fallback for tenants with no site of their own.

- Colours via existing CSS tokens (`var(--navy)`, `var(--navy-mid)`, `var(--gold)`, `var(--cream)`, `var(--text-muted)`, `var(--border-subtle)`). Because these tokens already flip in `[data-theme='light']`, the widget **automatically works in both light and dark mode** with no extra work.
- Cormorant Garamond for the widget title, Montserrat for messages and UI.
- Sharp corners (`--radius: 0`), hairline gold borders, uppercase letterspaced labels — consistent with `Nav`, `Inquiry`, and the cruise pages.
- Launcher: fixed bottom-right, gold, discreet; subtle scale/fade transitions using `--ease-brand`. No emoji icons — a minimal inline SVG mark.
- Panel: ~380px wide desktop, near-fullscreen on mobile, `--glass-bg` backdrop.

### Behaviour
- **On first open:** call `/api/kai/session` and `/api/kai/config` in parallel → show the welcome message.
- **On send:** optimistically append the traveller's message → call `/api/kai/messages` → append the assistant reply → render any `productCards` beneath it.
- **Loading:** a typing indicator while waiting. Kai can legitimately take several seconds (live Rezdy availability checks), so no aggressive timeout.
- **Errors:** inline, human-readable ("Kai isn't responding right now — please try again"), with a retry. Never a blank panel, never a raw stack trace.
- Input disabled while a turn is in flight; Enter sends, Shift+Enter newlines.

### Files touched
| File | New? | Purpose |
|------|------|---------|
| `.env.local` | edit | 3 new keys |
| `lib/kai.ts` | **new** | Types + server-side Kai fetch helper (base URL, key, origin header) |
| `app/api/kai/config/route.ts` | **new** | Proxy → Kai widget config |
| `app/api/kai/session/route.ts` | **new** | Proxy → start conversation |
| `app/api/kai/messages/route.ts` | **new** | Proxy → chat turn |
| `components/kai/KaiWidget.tsx` | **new** | Launcher + panel + message stream (client component) |
| `components/kai/KaiProductCard.tsx` | **new** | One product card |
| `components/kai/KaiContactForm.tsx` | **new** | Inline name/email/phone form |
| `app/globals.css` | edit | `.kai-*` styles, appended at the end (existing convention) |
| `app/layout.tsx` | edit | Mount `<KaiWidget />` inside `ThemeProvider` so it's on every page |

No new top-level folders. No changes to any existing component, page, or Supabase code.

### What "done" looks like (this feature)
- `npm run build` passes with no TypeScript errors.
- Widget launcher visible on every public page; opens and closes cleanly.
- Opening it starts a real conversation and shows Kai's welcome message.
- Sending a message returns a real assistant reply from the live Kai service.
- A product-oriented question renders real Boattime product cards, styled in our navy/gold system, with the correct price line for all three cases.
- `contactRequest` renders the form; submitting it sends the natural-language message and Kai acknowledges.
- `paymentRequest` shows details as text + "we'll be in touch" (no payment UI).
- Errors and slow replies are handled visibly, no console errors.
- Widget looks correct in **both** light and dark theme.
- Widget key never appears in any browser network request or page source.

## What "done" looks like

- `npm run build` succeeds with no TypeScript errors
- Admin can log in at `/admin` and is redirected to `/admin/news`
- Admin can create, edit, delete, and publish/unpublish articles
- `/boattime-news` shows only published articles, fetched from Supabase
- Category filter and pagination work with live data
- Unauthenticated users hitting `/admin/*` are redirected to `/admin`
- No console errors

---

## Feature — SEO Repair (laporan tim SEO, Sept 2026)

### Apa ini & siapa yang terdampak
Perbaikan empat masalah SEO yang dilaporkan tim SEO. Semuanya sudah diverifikasi langsung terhadap situs production (`https://www.boattimeyachtcharters.com`) sebelum spec ini ditulis. Yang terdampak: Google/AI search engine yang meng-crawl situs, dan calon pelanggan yang menemukan kita lewat pencarian.

### Hasil verifikasi (bukan asumsi — sudah dicek live)

| # | Laporan | Status | Akar masalah sebenarnya |
|---|---------|--------|-------------------------|
| 1 | Semua sub-page canonical ke homepage | **Benar** | `app/layout.tsx` menyetel `alternates.canonical` ke URL homepage. Di Next.js metadata ini **diwariskan** ke semua halaman anak yang tidak menyetel canonical-nya sendiri. Hanya `/cruise-tickets-luxury-whale-watching` dan artikel `/boattime-news/[slug]` yang punya canonical sendiri. |
| 2 | 32 blog post di sitemap 404 | **Benar** | **Bukan bug kode.** Database Supabase (`atcafncwghxfynsfkjil.supabase.co`) tidak lagi resolve di DNS — project-nya ter-pause/terhapus. Semua artikel tersimpan di sana. Halaman `/boattime-news` menampilkan "No articles", tiap artikel 404. Sitemap yang masih memuat 32 URL adalah **cache lama Vercel** (`age: 519319` detik ≈ 6 hari), bukan data hidup. |
| 3 | Tidak ada structured data (JSON-LD) | **Benar** | Nol JSON-LD di seluruh halaman marketing. Kode JSON-LD sudah ada, tapi **hanya** di `app/boattime-news/[slug]/page.tsx` — dan halaman itu sedang 404, jadi tidak pernah tampil. |
| 4 | Halaman yacht & About 404 | **Benar** | Route-nya terhapus dari git, tapi komponennya masih ada. URL mati: `/sun-goddess-gold-coast`, `/mermaid-spirit-gold-coast`, `/about-boattime`. |

### ⚠️ Blocker — butuh tindakan di luar kode (masalah #2)
Artikel blog **tidak bisa dipulihkan lewat kode**. Kontennya ada di Supabase, dan project Supabase-nya sedang mati. Kemungkinan terbesar: Supabase free tier otomatis mem-*pause* project yang tidak diakses selama ~7 hari, dan subdomain API-nya berhenti resolve saat di-pause. Timing-nya cocok dengan cache sitemap yang berumur 6 hari.

Tindakan: buka dashboard Supabase → pilih project → klik **Restore/Resume**. Begitu hidup, 32 artikel kembali 200 tanpa perubahan kode apapun. Pekerjaan kode di bawah mengasumsikan database kembali hidup.

### Lingkup pekerjaan

**A. Canonical per-halaman (masalah #1 — paling mendesak)**
- Hapus `alternates.canonical` dari `app/layout.tsx` supaya tidak lagi diwariskan.
- Tambahkan `alternates: { canonical: '<url halaman itu sendiri>' }` ke metadata setiap halaman publik (16 halaman statis + homepage).
- Halaman whale watching dan artikel blog sudah benar — tidak disentuh.

**B. Hidupkan kembali halaman yacht & About (masalah #4)**
- Pulihkan dari git: `app/sun-goddess-gold-coast/page.tsx`, `app/mermaid-spirit-gold-coast/page.tsx`, `app/about-boattime/page.tsx`, `components/AboutPage.tsx`.
- Komponen `YachtPageSunGoddess.tsx` dan `YachtPageMermaidSpirit.tsx` masih ada di repo dan import-nya masih valid.
- Tambahkan ketiga URL itu ke `app/sitemap.ts`.
- Tambahkan link ke ketiganya di `components/Footer.tsx` (saat ini "Sun Goddess"/"Mermaid Spirit" mengarah ke `#fleet`, dan link About masih di-comment).

**C. Structured data / JSON-LD (masalah #3)**
File baru `lib/schema.ts` berisi helper pembangun schema, dipakai lintas halaman. Yang ditambahkan:
- `Organization` + `LocalBusiness` (nama, telepon `+61 477 667 644`, email, alamat Main Beach QLD 4217, jam, area layanan, profil sosial) — di layout root, jadi tampil di semua halaman.
- `WebSite` dengan `SearchAction` — di layout root.
- `BoatTrip`/`TouristAttraction` + `Offer` per halaman cruise (harga diambil dari copy yang sudah ada di halaman).
- `Service` per halaman charter (private / corporate / wedding).
- `Product`-style entity untuk kedua kapal di halaman yacht (Sun Goddess 114ft, Mermaid Spirit 100ft).
- `AggregateRating` — **hanya** memakai angka yang sudah dipublikasikan di situs: 1.341 review, rating 4.7. Tidak ada angka karangan.
- `FAQPage` di halaman yang sudah punya section FAQ, dibangun dari teks FAQ yang sudah ada.
- `BreadcrumbList` di semua sub-page.

**D. Kebersihan sitemap**
- Tambahkan tiga route yang dipulihkan.
- Jika query artikel gagal, sitemap tetap terbit dengan URL statis saja (perilaku ini sudah ada) — supaya tidak pernah lagi mengiklankan URL mati.

### Yang TIDAK dikerjakan
- Tidak menulis ulang copy atau desain halaman manapun.
- Tidak membuat artikel blog baru — 32 artikel lama kembali sendiri begitu Supabase hidup.
- Tidak mengarang rating, harga, atau review untuk schema. Hanya angka yang sudah tampil di situs.
- Tidak menyentuh Kai, Supabase schema, admin, atau halaman campaign.

### File yang disentuh
| File | Baru? | Untuk apa |
|------|-------|-----------|
| `app/layout.tsx` | edit | Buang canonical warisan; pasang JSON-LD Organization/LocalBusiness/WebSite |
| 16 × `app/*/page.tsx` | edit | Canonical sendiri + JSON-LD per halaman |
| `app/page.tsx` | edit | Canonical homepage + JSON-LD |
| `lib/schema.ts` | **baru** | Helper pembangun JSON-LD |
| `app/sun-goddess-gold-coast/page.tsx` | **pulih** | Halaman Sun Goddess |
| `app/mermaid-spirit-gold-coast/page.tsx` | **pulih** | Halaman Mermaid Spirit |
| `app/about-boattime/page.tsx` | **pulih** | Halaman About |
| `components/AboutPage.tsx` | **pulih** | Isi halaman About |
| `app/sitemap.ts` | edit | Tambah 3 route yang pulih |
| `components/Footer.tsx` | edit | Link ke halaman yacht & About |

### Definisi "selesai"
- `npm run build` lolos, tanpa error TypeScript.
- Setiap halaman publik punya `<link rel="canonical">` yang menunjuk ke dirinya sendiri (dicek di HTML hasil build).
- `/sun-goddess-gold-coast`, `/mermaid-spirit-gold-coast`, `/about-boattime` balas 200 dan tampil benar.
- Setiap halaman publik memuat minimal satu blok `application/ld+json` yang lolos Google Rich Results Test.
- Sitemap memuat ketiga route baru.
- Tidak ada error console di dev server.
- Terpisah, tergantung tindakan pemilik situs: Supabase hidup kembali → 32 artikel balas 200.

### Status penyelesaian — 21 September 2026

**Masalah #2 (blog 404): SELESAI oleh pemilik situs.** Supabase kena batas free plan sehingga project-nya dibatasi. Plan sudah di-upgrade. Terverifikasi: 32 artikel published kembali terbaca, `/boattime-news` kembali me-link artikel, halaman artikel balas 200. Tidak ada perubahan kode yang diperlukan.

**Masalah #1, #3, #4: SELESAI lewat kode.** `npm run build` lolos (34 route), tidak ada error TypeScript, tidak ada error di dev server.

Terverifikasi pada 20 halaman publik + halaman artikel:
- Semua balas 200.
- Semua punya `<link rel="canonical">` yang menunjuk ke dirinya sendiri.
- Semua memuat JSON-LD yang valid dan ter-parse.
- Sitemap kini 52 URL (20 statis + 32 artikel), memuat tiga route yang dipulihkan.
- Halaman yang dipulihkan merender Nav, H1, isi, dan Footer dengan benar.

Struktur JSON-LD yang dihasilkan:
- Setiap halaman: `Organization`/`LocalBusiness`/`TouristAttraction` + `WebSite` (dari root layout) + `BreadcrumbList`.
- Homepage: + `FAQPage` (dibangun dari `lib/faqs.ts`, sumber yang sama dengan FAQ yang tampil).
- Halaman cruise: + `BoatTrip` dengan `Offer` dan `BoatTerminal` keberangkatan.
- Halaman charter: + `Service`.
- Halaman kapal: + `Product` (panjang kapal, kapasitas tamu).
- `/about-boattime`: + `AboutPage`.
- `/boattime-news`: + `Blog`; artikel: + `BlogPosting` (+ `FAQPage` bila ada).

Catatan implementasi yang berbeda dari rencana:
- `lib/faqs.ts` dibuat (tidak ada di rencana awal). Data FAQ sebelumnya berada di dalam `components/Faq.tsx` yang ber-`'use client'`; ekspor dari file client tidak terbaca sebagai array di sisi server, sehingga build gagal. Data dipindah ke modul biasa dan di-import oleh keduanya — satu sumber kebenaran, JSON-LD tidak akan melenceng dari FAQ yang tampil.
- `components/JsonLd.tsx` dibuat untuk merender blok schema.
- Koordinat geo di `lib/schema.ts` sudah **dikonfirmasi** ke titik depart resmi: Marine Stadium Jetty & Pontoon, Main Beach (-27.9407977, 153.4237125) — https://maps.app.goo.gl/ef21zFGntpZDjmB17

### Perbaikan lanjutan — disetujui & selesai

**1. Judul halaman kepanjangan & brand ganda (17 halaman).** `title.template` di root layout menambahkan brand, sedangkan judul tiap halaman sudah memuatnya sendiri, sehingga judul jadi 76–133 karakter — Google hanya menampilkan sekitar 60. Diperbaiki dengan: suffix brand dibuang dari judul tiap halaman, dan template dipendekkan dari `'%s | Boattime Yacht Charters'` menjadi `'%s | Boattime'`. Hasil: **20 dari 20 halaman kini ≤ 60 karakter** (terpanjang 57). Judul homepage tidak diubah.

**2. Bug H1 hero pada halaman charter.** `CharterHero` di `components/CharterSections.tsx` menulis mati teks `<h1>` ("Private Yacht Charter / Gold Coast • Brisbane") dan mengabaikan prop `headline` yang dikirim halaman. Akibatnya halaman **Corporate dan Wedding menampilkan H1 milik halaman Private** — Google membaca kedua halaman itu sebagai halaman private charter. H1 adalah sinyal on-page terkuat, jadi ini merusak relevansi dua halaman komersial.

Diperbaiki: `<h1>` kini merender `{headline}`, dan tipe prop diubah dari `string` menjadi `React.ReactNode` supaya tiap halaman menentukan sendiri titik pemenggalan barisnya — pola yang sama dengan `CruiseHero` yang sudah benar. Ketiga halaman charter kini mengirim headline dua baris. Hero halaman Private tidak berubah sama sekali (teks identik dengan versi hardcoded sebelumnya).

**3. Judul artikel blog memuat brand tiga kali.** `app/boattime-news/[slug]/page.tsx` menyusun judul sebagai `${meta_title} · Boattime News`, lalu template layout menambahkan brand lagi. Contoh nyata: "Luxury Whale Watching Gold Coast | Boattime Yacht Charters · Boattime News | Boattime" (87 karakter). Diperbaiki dengan helper `stripBrandSuffix()` yang membuang suffix brand yang terlanjur diketik editor ke dalam `meta_title`, dan suffix "· Boattime News" tidak lagi ditambahkan. Hasil: artikel yang lewat 60 karakter turun dari **31/32 menjadi 19/32**; contoh di atas kini 43 karakter.

Audit prop terabaikan dijalankan ke seluruh `components/` — tidak ada komponen lain yang mengabaikan prop yang dikirim.

### Sisa pekerjaan — tugas konten, bukan kode
19 dari 32 artikel masih punya `meta_title` di atas 60 karakter (61–71), misalnya "Mother and Calf Whale Encounters | Gold Coast Whale Watching". Ini judul yang ditulis manual, bukan bug — diperpendek lewat admin di `/admin/news`, bukan lewat kode. Tidak dikerjakan karena menulis ulang 32 judul adalah keputusan copywriting pemilik situs.

---

## Koreksi — Poin 4 sebelumnya BELUM tuntas (ditemukan 21 September 2026)

### Apa yang terlewat
Laporan tim SEO berbunyi: *"Sun Goddess, Mermaid Spirit and About Boat Time are still in Google's index and now dead."* Sebelumnya saya menafsirkan ini sebagai route yang terhapus dari git, lalu memulihkan `/sun-goddess-gold-coast`, `/mermaid-spirit-gold-coast`, dan `/about-boattime`. Itu **asumsi yang salah**.

URL yang sebenarnya ada di index Google berasal dari **situs WordPress lama**, dengan struktur berbeda:

| Ada di index Google | Status sebelum koreksi |
|---|---|
| `boattimeyachtcharters.com/sun-goddess/` | 404 |
| `boattimeyachtcharters.com/mermaid-spirit/` | 404 |
| `boattimeyachtcharters.com/about-boat-time/` | 404 |

Frasa "About Boat Time" (tiga kata terpisah) di laporan persis cocok dengan slug lama `/about-boat-time/` — petunjuk yang sebelumnya terlewat. Memulihkan route baru tidak menyentuh URL-URL ini sama sekali; ketiganya tetap mati.

### Cara menemukan cakupan sebenarnya
Daftar URL situs lama diambil dari index Wayback Machine (`web.archive.org/cdx`), disaring dari aset dan boilerplate tema, lalu tiap kandidat diuji terhadap situs live. Hasil: **78 URL situs lama yang masih 404**, jauh melampaui tiga yang disebut laporan — termasuk halaman layanan (`/private-charter/`, `/weddings/`, `/corporate-event/`, `/cruise-tickets/`, `/catering/`, `/menus/`), halaman musiman (`/valentines-day-cruise/`, `/riverfire-2024/`), index blog beserta paginasinya, dan sekitar 25 artikel lama.

### Perbaikan
Pengalihan permanen ditambahkan di `next.config.ts` sebagai daftar `OLD_SITE_REDIRECTS`, dipetakan ke halaman padanan terdekat. Setiap `source` sudah diverifikasi pernah ada di situs lama dan 404 hari ini.

Hasil verifikasi lokal: **67 dari 78 URL lama kini berujung HTTP 200.**

11 sisanya sengaja dibiarkan 404 karena memang tidak layak diindeks: `/auto-draft/`, `/home-btyc/`, `/homelink/`, `/sunsets-whale-draft/`, `/boattime-yc-runsheet/`, `/1813-2/`, `/2024/01/09/`, `/comments/feed/`, `/sitemap`, `/thank-you/`. Mengalihkan sampah hanya membuat Google terus merayapinya.

Catatan: URL dengan garis miring di akhir melewati dua lompatan (`/sun-goddess/` → `/sun-goddess` → `/sun-goddess-gold-coast`) karena normalisasi bawaan Next.js. Google menangani rantai pendek seperti ini tanpa masalah.

### Perlu keputusan — `/privacy-policy/`
`/privacy-policy/` ada di index Google dan kini 404, tetapi situs baru **tidak punya halaman privasi sama sekali**. Tidak dialihkan karena tidak ada tujuan yang tepat. Mengingat situs mengumpulkan data enquiry dan analitik lokasi pengunjung (lihat fitur pelacakan lokasi di atas), halaman ini sebaiknya dibuat ulang — itu tugas konten, bukan kode.

---

## Halaman kapal dibuat informatif — 21 September 2026

### Sumber kebenaran
Pemilik situs menetapkan section homepage **"Two vessels. One horizon."** (`components/Fleet.tsx`) sebagai sumber data dan foto yang benar. Semua angka dan gambar diambil dari sana.

### Konflik data yang diselesaikan
Sebelumnya angka kapal bertabrakan antar halaman:

| Data | Homepage (benar) | Halaman kapal (sebelumnya) |
|---|---|---|
| Sun Goddess — panjang | 34 m / 114 ft | spec bar tertulis **110 ft** |
| Sun Goddess — tamu | 135 | schema saya tertulis **150** |
| Mermaid Spirit — tamu harian | 150 | spec bar tertulis **100** |

Semua kini mengikuti homepage. Diverifikasi: nol penyebutan "110 ft" tersisa di situs.

### File baru
- **`lib/vessels.ts`** — satu sumber data kedua kapal (nama, ukuran, kapasitas, foto + alt text, tabel spesifikasi, fitur, URL tur 360°, FAQ). Halaman, metadata, dan JSON-LD membaca dari sini, sehingga angkanya tidak bisa melenceng lagi.
- **`components/YachtSections.tsx`** — empat section yang dipakai kedua halaman: `VesselGallery`, `VesselSpecTable`, `VesselFaq`, `VesselCrossLinks`.

### Foto stok diganti foto asli
Kedua halaman sebelumnya memakai **14 foto stok Unsplash** — kapal milik orang lain — termasuk di hero, overview, kartu charter, dan tiga dek Mermaid Spirit. Semuanya diganti foto milik sendiri dari `public/`. Diverifikasi: **nol referensi Unsplash tersisa**, dan seluruh path gambar terbukti ada.

### Section baru untuk SEO
1. **Galeri** — 6 foto Sun Goddess, 5 foto Mermaid Spirit, tiap foto punya alt text deskriptif (bobot pencarian gambar), plus tombol tur 360° Kuula yang sebelumnya hanya ada di homepage.
2. **Tabel spesifikasi** — 10 baris `<table>` teks biasa per kapal, bisa dibaca mesin pencari dan orang yang membandingkan dua kapal.
3. **FAQ** — 6 pertanyaan per kapal (kapasitas, ukuran, titik keberangkatan, wedding, bar, jenis charter / dek, aktivitas air, Brisbane River). Jawaban selalu ada di DOM meski accordion tertutup, supaya crawler membacanya.
4. **Cross-link** — 4 link internal per halaman ke kapal satunya dan halaman charter/cruise terkait.

### Hasil terverifikasi
- `npm run build` lolos, tanpa error TypeScript; dev server tanpa error.
- HTML per halaman naik dari ~63 KB ke **105–108 KB**; 11 section H2 per halaman.
- JSON-LD per halaman: `Product` (7 foto Sun Goddess / 6 Mermaid Spirit, panjang + kapasitas benar), `FAQPage` 6 pertanyaan, `BreadcrumbList`, plus blok bisnis dan `WebSite` dari layout.
- Aturan mobile ditambahkan di `globals.css` supaya 6 thumbnail galeri tidak menyempit di layar HP.
- Seluruh 20 halaman tetap lolos audit: 200, canonical benar, JSON-LD ada, judul ≤ 60 karakter, tepat satu H1.

---

## Bug — scrollbar ganda di seluruh situs (diperbaiki 21 September 2026)

### Gejala
Setiap halaman menampilkan **dua scrollbar vertikal** bersebelahan di tepi kanan. Roda scroll berebut antara keduanya, sehingga halaman terasa macet dan sulit di-scroll. Dilaporkan saat melihat halaman Mermaid Spirit, tetapi pengukuran menunjukkan bug ini ada di **semua halaman** dan sudah lama ada — bukan akibat pekerjaan SEO.

### Penyebab
Aturan CSS di `app/globals.css`:

```css
body { overflow-x: hidden; }
main { overflow-x: hidden; }
```

Menurut spesifikasi CSS, ketika satu sumbu `overflow` disetel ke `hidden`, sumbu lainnya yang bernilai `visible` otomatis dihitung menjadi `auto`. Jadi `overflow-x: hidden` diam-diam mengubah `overflow-y` menjadi `auto`, dan elemen itu berubah menjadi **scroll container tersendiri**.

Pemicunya: bingkai dekoratif di halaman-halaman ini diposisikan dengan offset negatif (`bottom: -24`, `right: -24`), sehingga isi `<main>` meluber sekitar 30 piksel. Luberan sekecil itu sudah cukup membuat `<main>` menampilkan scrollbar sendiri di samping scrollbar halaman.

Diverifikasi lewat Chrome DevTools Protocol: `main` memiliki `overflowY: auto` dengan `scrollHeight 9383` melawan `clientHeight 9353`.

### Perbaikan
- `html` kini yang memegang `overflow-x: hidden` (html memang scroller halaman, jadi tidak menimbulkan scrollbar kedua), dan aturan itu dihapus dari `body`.
- `main` memakai `overflow-x: clip`. Berbeda dengan `hidden`, nilai `clip` **tidak** memaksa `overflow-y` menjadi `auto`, sehingga luberan tetap terpotong tanpa membuat kotak scroll baru.

### Hasil terverifikasi
- Diukur ulang di 7 halaman: satu-satunya scroll container yang tersisa adalah `html` — persis seperti seharusnya. `main` tidak lagi menjadi scroller di halaman manapun.
- `.mobile-drawer` masih punya `overflow-y: auto`, tetapi `visibility: hidden` dan `opacity: 0` di desktop sehingga tidak pernah tergambar. Dibiarkan.
- **Perilaku `position: sticky` diuji dan tetap utuh** — ini risiko utama dari perubahan `clip`. Panel "Horizons" di homepage tetap terkunci di 120px dan bilah filter blog tetap di 72px sepanjang scroll.
- `npm run build` lolos; ke-20 halaman tetap lolos audit SEO; pengalihan URL lama tetap berfungsi.

---

## Tahun berdiri disamakan menjadi 2014 (21 September 2026)

### Masalah
Homepage menyebut dua tahun berdiri yang berbeda: Footer menulis *"since 2014"*, sedangkan StatsBar menulis *"Est. 2017"*.

### Tahun mana yang benar
**2014.** Dikuatkan oleh tiga sumber lain yang saling cocok:
- `components/Footer.tsx` — "since 2014"
- `components/StatsBar.jsx` (versi file ini sebelum ditulis ulang ke TypeScript) — "Est. 2014"
- `app/about-boattime/page.tsx` — "12+ years operating"; `components/CruisePageWhale.tsx` — "over a decade of tours"

"Est. 2017" tampaknya salah ketik yang masuk saat StatsBar ditulis ulang ke TypeScript.

### Akibat lanjutan yang ikut diperbaiki
Angka **"8+ seasons operating"** cocoknya dengan 2017, bukan 2014. Kalau hanya tahunnya yang diubah, homepage justru jadi kontradiktif dengan cara baru. Dari 2014 ke 2026 adalah **12 musim** — angka yang memang sudah dipakai halaman About ("12+ years") dan halaman whale ("over a decade").

Angka ini muncul di dua komponen homepage, keduanya diperbaiki.

### Perubahan
| File | Sebelum | Sesudah |
|---|---|---|
| `components/StatsBar.tsx` | `'Est. 2017 · Family owned & operated'` | `'Est. 2014 · …'` |
| `components/StatsBar.tsx` | `end: 8` (Seasons operating) | `end: 12` |
| `components/AboutOwners.tsx` | `8+` seasons operating | `12+` |

### Hasil terverifikasi
- `npm run build` lolos.
- Homepage yang sudah dirender diperiksa lewat browser: hanya ada `Est. 2014` dan `since 2014` — nol penyebutan 2017 tersisa di seluruh `components/*.tsx`.
- Penghitung StatsBar yang beranimasi diverifikasi berhenti di **12+**, dan blok AboutOwners menampilkan **12+ seasons operating**.

Catatan: file lama `components/StatsBar.jsx` dan `Footer.jsx` sudah memuat 2014 dan tidak di-import oleh apapun (Next memilih varian `.tsx`), jadi dibiarkan apa adanya.

---

## Link "View Sun Goddess / View Mermaid Spirit" (21 September 2026)

Tim SEO meminta link eksplisit dari homepage ke masing-masing halaman kapal. Footer sudah dikerjakan sebelumnya, tetapi section fleet ("Two vessels. One horizon.") belum: satu-satunya CTA di kartu kapal adalah tombol tur 360°, yang membuka modal dan bukan link — sehingga halaman entitas kapal tidak punya link masuk dari section yang justru membahasnya.

Ditambahkan `pageHref` + `pageLabel` pada data kartu di `components/Fleet.tsx`, dirender sebagai link `<a>` sungguhan di samping tombol tur, dibungkus `.yacht-cta-row` (flex, wrap di layar sempit).

Terverifikasi lokal: homepage kini memuat 4 link ke halaman kapal — "View Sun Goddess" dan "View Mermaid Spirit" di kartu fleet, plus dua link footer. `npm run build` lolos.

---

## Koreksi schema — entitas bisnis tidak terdeteksi validator (21 September 2026)

### Temuan
Saat menyiapkan bukti untuk tim SEO, screenshot dari `validator.schema.org` pada homepage hanya menampilkan **dua** schema (`WebSite` dan `FAQPage`), padahal HTML memuat **tiga** blok. Yang hilang dari daftar justru blok bisnisnya — bagian paling penting untuk operator wisata lokal.

### Penyebab
`@type` ditulis sebagai array tiga tipe sekaligus:

```json
"@type": ["Organization", "LocalBusiness", "TouristAttraction"]
```

Dua masalah:
1. **Berlebihan** — `LocalBusiness` di hierarki schema.org sudah merupakan turunan `Organization`, jadi menyebut keduanya mubazir.
2. **Mencampur kategori** — `TouristAttraction` adalah turunan `Place`, bukan `Organization`. Mencampur Organization dengan Place membuat entitasnya ambigu, dan validator tidak bisa memberi nama pada blok tersebut.

### Perbaikan
`@type` disederhanakan menjadi satu tipe: **`LocalBusiness`**. Ini tipe yang dipakai dokumentasi structured data Google untuk bisnis lokal, dan secara hierarki tetap mencakup `Organization` — sehingga referensi `provider`, `publisher`, dan `brand` yang menunjuk ke `@id` yang sama tetap sah.

Seluruh isi blok tidak berubah: nama, telepon, email, alamat, geo, area layanan, rentang harga, rating agregat, dan profil sosial tetap lengkap.

### Terverifikasi lokal
```
/                         -> LocalBusiness, WebSite, FAQPage
/sun-goddess-gold-coast   -> LocalBusiness, WebSite, Product, FAQPage, BreadcrumbList
/wedding-yacht-charter    -> LocalBusiness, WebSite, Service, BreadcrumbList
```
`npm run build` lolos. Tiap blok kini punya satu tipe bersih yang bisa dinamai validator.

### Catatan — `/about` bukan URL lama yang terindeks
Pemilik situs mengecek `https://www.boattimeyachtcharters.com/about` dan menemukan 404. Diperiksa terhadap index Wayback: satu-satunya URL About yang pernah ada di situs lama adalah **`/about-boat-time/`**, dan itu sudah dialihkan ke `/about-boattime` (200). `/about` tidak pernah ada sehingga tidak pernah terindeks.

Meski begitu `/about` dan `/about-us` tetap ditambahkan ke daftar redirect — keduanya alamat yang wajar ditebak orang atau dipakai link eksternal, dan biayanya nol.

---

## Halaman About: foto asli + pindah ke `/about` (21 September 2026)

### Foto stok diganti
`components/AboutPage.tsx` memakai **4 foto stok Unsplash** — kapal milik orang lain — di hero, blok portrait, dan kedua kartu kapal. Semuanya diganti foto sendiri: `sun-goddess-main-upscale.png`, `sungoddess-page-boat.jpeg`, `mermaid-spirit-main.jpg`. Terverifikasi nol referensi Unsplash tersisa.

### Angka kapal ikut diperbaiki
Halaman ini menyimpan angka lama yang bertentangan dengan homepage:

| Data | Sebelumnya | Sekarang (ikut homepage) |
|---|---|---|
| Sun Goddess — panjang | 110 ft (2 tempat + body copy) | **114 ft** |
| Mermaid Spirit — kapasitas | 100 Guests | **150 Guests** |

### URL dipindah `/about-boattime` → `/about`
Pemilik situs meminta halaman About berada di `/about` supaya alamat itu tidak 404. Route dipindah dengan `git mv` agar riwayat file terjaga.

Yang ikut disesuaikan:
- `PATH` di dalam page → canonical, `AboutPage` schema `@id`/`url`, dan breadcrumb otomatis mengikuti.
- `app/sitemap.ts` → `/about`.
- `components/Footer.tsx` → link ke `/about`.
- `next.config.ts` → `/about-boat-time`, `/about-boattime`, dan `/about-us` semua diarahkan ke `/about`.

**Penting:** aturan `{ source: '/about', destination: '/about-boattime' }` yang sempat ditambahkan sebelumnya **dihapus**. Kalau dibiarkan, `/about` yang kini halaman sungguhan akan mengalihkan ke dirinya sendiri lewat rantai dan menimbulkan redirect loop.

`/about-boattime` sempat live satu deploy dan sudah masuk sitemap, jadi ia mendapat redirect sendiri — bukan sekadar dihapus.

### Terverifikasi lokal
```
/about              200
/about-boat-time/   308 → 308 → 200  → /about
/about-boattime     308 → 200        → /about
/about-us           308 → 200        → /about
```
Tidak ada redirect loop. Sitemap tetap 52 URL, semuanya 200; canonical `/about` menunjuk ke dirinya sendiri; schema `LocalBusiness, WebSite, AboutPage, BreadcrumbList`. `npm run build` lolos.

---

## Optimasi halaman sunset cruise (21 September 2026)

### Kenapa halaman ini
Data Search Console (19 Jun – 17 Sep) menunjukkan `sunset cruise gold coast` adalah **permintaan terbesar yang belum dimenangkan**: 1.689 tampilan, hanya 32 klik, posisi rata-rata 8,6 (CTR 1,9%). Bandingkan dengan whale watching yang berada di posisi 1,6–1,8.

Pola pendukungnya jelas dari blog: dari 32 artikel, **17 tentang whale watching, 0 tentang sunset**. Yang ditulis banyak artikel menang; yang tidak ditulis kalah.

### Aturan yang dipegang
Pemilik situs meminta: hanya memakai fakta yang sudah ada di situs, **tidak boleh mengarang**. Karena itu penambahan landmark rute (Marina Mirage, kanal Surfers Paradise, dll) **ditunda** — rute asli kapal belum dikonfirmasi, dan menuliskannya tanpa konfirmasi berarti membuat klaim palsu di situs klien.

### Yang dikerjakan

**1. Judul kata kunci di atas, judul pilihan klien tetap di bawahnya**
Hero kini memuat keduanya dalam satu `<h1>`:

```
Sunset Cruise Gold Coast                                  ← krem, baris utama
Twilight Drift — Broadwater Sunset Tour & Scenic Cruise    ← italic emas, satu baris
```

Klien ingin "Twilight Drift / Broadwater Sunset Tour & Scenic Cruise" dipertahankan, sementara kata kunci pencarian perlu berada di depan. Dua-duanya dipenuhi tanpa kompromi.

> **Update 2026-10-12 — produk diganti nama:** "Twilight Drift — Broadwater Sunset Tour & Scenic Cruise" kini **"Luxury Scenic Sunset Cruise — Superyacht Sunset on the Broadwater"**, dan "Gold Coast Whale Escape — Luxury Whale Watching Cruise" kini **"Luxury Whale Watching"**. Teks di bagian ini adalah catatan riwayat dengan nama lama; nama aktif ada di kode (`lib/products.ts`, halaman produk, kartu homepage, schema, metadata).

Agar itu mungkin, tipe prop `titleAccent` pada `CruiseHero` diubah dari `string` menjadi `React.ReactNode` sehingga sebuah halaman bisa mengirim pemenggalan baris sendiri. `string` tetap valid sebagai `ReactNode`, jadi **enam halaman lain yang memakai `titleAccent` tidak tersentuh** — sudah diverifikasi masing-masing masih punya tepat satu H1 dengan isi aslinya.

Atas permintaan pemilik situs, nama produk dijadikan **satu baris**. Karena panjangnya 54 karakter, baris itu diberi ukuran relatif terhadap heading — sekarang `fontSize: '0.62em'` (diperbesar dari `0.5em` atas permintaan pemilik situs) (memanfaatkan `titleAccent` yang kini `ReactNode`), dan `titleFontSize` disetel ke `clamp(40px, 5.4vw, 76px)`.

Diperiksa dengan tangkapan layar di 1440px, 1280px, dan 390px: satu baris utuh di kedua lebar desktop, membungkus jadi dua baris di ponsel (tak terhindarkan pada lebar 390px, tetap terbaca dan tidak meluber). Jarak logo ke menu nav pada 1280px diukur 36px — sama di homepage dan halaman lain, jadi bukan efek perubahan ini.

Penempatan kata kunci lainnya:
- **Title tag** → `Sunset Cruise Gold Coast — Twilight Drift | Boattime` (52 karakter).
- **Eyebrow** → "Cruise Tickets · Sunset Cruise Gold Coast".
- **H2** → tanda pisah dihapus menjadi "Luxury Sunset Cruise Gold Coast" supaya frasanya menyatu.

Frasa "sunset cruise gold coast" kini muncul **6 kali** di halaman (sebelumnya nol dalam bentuk persis).

**2. Section FAQ + schema `FAQPage`**
Halaman sebelumnya punya **nol kalimat tanya**. Ditambahkan 8 pertanyaan di `lib/cruise-faqs.ts`, **setiap jawaban menyalin fakta yang sudah tercetak di halaman** — blok jadwal (4:30/5:00/7:00, Jumat–Minggu), tabel harga, daftar inclusions, deskripsi kapal, dan ketentuan pembatalan. Tidak ada klaim baru.

**3. Jumlah review diperbaiki — melanggar aturan Google**
Structured data menyebut 1.341 review, padahal halaman menampilkan Facebook 2.047 + Google 1.863. Google mensyaratkan angka di schema sama dengan yang terlihat; kalau tidak, rich result diabaikan.

Ternyata 1.341 juga **mustahil secara aritmetika** — lebih kecil dari Facebook saja. Angka itu muncul di homepage (StatsBar, Hero, Reviews, AboutOwners) sementara 6 halaman lain memakai 2.047/1.863.

Diperbaiki: schema memakai **4,7 / 1.863 (Google saja)** — satu sumber, bisa diverifikasi, cocok dengan yang tercetak. Tampilan di situs diperbaiki dari 1.341 menjadi **3.910+** (2.047 + 1.863, dengan "+" karena angka Tripadvisor tidak dipublikasikan). Nol sisa "1.341" di seluruh kode.

**4. Harga di schema jadi rentang, bukan satu angka**
Sebelumnya `Offer` dengan `price: 129` ("dua tiket") — terlihat mahal dibanding pesaing yang menampilkan "from $45pp". Sekarang `AggregateOffer` **$59–$229**, sesuai tabel harga di halaman (anak $59 · 1 dewasa $79 · 2 dewasa $129 · 4 dewasa $229). Helper `buildOffer` di `lib/schema.ts` menerima `highPrice` opsional.

**5. Link internal diperbanyak**
Halaman sunset ditambahkan ke cross-link halaman Sun Goddess dan Mermaid Spirit. Total link menuju halaman sunset naik dari **5 menjadi 19**.

### Hasil terverifikasi
| | Sebelum | Sesudah |
|---|---|---|
| Jumlah kata | 1.107 | **1.895** |
| Kalimat tanya | 0 | **27** |
| Schema | BoatTrip, Breadcrumb | **+ FAQPage (8 pertanyaan)**, offer jadi rentang |
| Link internal masuk | 5 | **19** |

`npm run build` lolos. Ke-20 halaman tetap lolos audit (200, self-canonical, ada JSON-LD, judul ≤ 60 karakter, tepat satu H1).

### Belum dikerjakan
- **Landmark rute** — menunggu konfirmasi rute asli dari klien.
- **Artikel blog sunset** — 5 judul sudah diusulkan; ini yang berpotensi membawa dari posisi 8 ke 3, tapi butuh penulisan.

### Koreksi FAQ setelah audit sumber (22 September 2026)
Pemilik situs meminta pembuktian bahwa setiap jawaban FAQ bersumber dari halaman. Audit 27 klaim dijalankan terhadap `components/CruisePageBroadwater.tsx`; semuanya terverifikasi, tetapi dua hal dilaporkan dan kemudian diperbaiki:

1. **Kalimat yang tidak bersumber — dihapus.** Jawaban tentang satwa laut memuat tambahan *"though sightings are never guaranteed"*. Kata "guarantee" tidak ada sama sekali di halaman; kalimat itu ditulis sebagai pengaman, bukan dikutip. Atas instruksi pemilik situs, dihapus. Jawabannya sekarang berhenti pada apa yang memang tertulis di halaman.

2. **Kapasitas Sun Goddess diselaraskan 100 → 135.** Halaman sunset menuliskan "room for up to 100 guests", satu-satunya sumber di situs yang menyebut 100; homepage (Fleet), `lib/vessels.ts`, dan halaman Sun Goddess semuanya menyebut 135. Diperbaiki di deskripsi vessel halaman sunset **dan** di jawaban FAQ. Nol sisa "100 guests" untuk Sun Goddess di seluruh kode.

Audit ulang dijalankan untuk kata-kata berisiko (`guarantee`, `never`, `always`, `best`): tidak ada lagi kata dalam jawaban FAQ yang tidak punya padanan di halaman. Dua kemunculan "never" yang tersisa berada di komentar kode dan di copy gift voucher milik halaman, bukan di jawaban FAQ.

Catatan: titik keberangkatan diubah pemilik situs dari "Sea World Drive" menjadi "Marine Stadium Jetty & Pontoon, Main Beach" dan sudah konsisten di `lib/vessels.ts`, `lib/schema.ts`, `lib/cruise-faqs.ts`, serta halaman sunset.

### Cara mengatur ukuran baris nama produk
Nilainya ada di satu tempat: prop `titleAccent` pada `CruiseHero` di `components/CruisePageBroadwater.tsx` — `<span style={{ fontSize: '0.62em' }}>`.

Satuan `em` berarti kelipatan dari ukuran heading utama (`titleFontSize`, maksimum 76px di desktop), jadi baris itu otomatis mengecil bersama heading di layar sempit. Diukur di browser: pada `0.62em` hasilnya 47px dengan lebar 891px di 1440px, dan tetap satu baris di 1600, 1440, 1280, serta 1100px.

Ruang yang tersisa sebelum membungkus di 1440px adalah sekitar 1.072px, jadi batas praktisnya kira-kira **`0.74em`**. Di atas itu barisnya akan pecah jadi dua di desktop.

## Feature — Search bar di hero homepage (Level 1) — 5 Oktober 2026

**Status: SELESAI dibangun di branch `feature/hero-search` (5 Oktober 2026) — menunggu keputusan pemilik situs untuk digabung ke `master`.**

Catatan implementasi: agar bar tidak tertutup info bar di layar pendek, `Hero.tsx` ikut disesuaikan — tinggi minimum hero 720 → 780px dan ukuran judul sekarang ikut tinggi layar (`min(8vw, 13.5vh)`). Di layar tinggi tampilannya tidak berubah.

### Apa & untuk siapa
Permintaan dari Tony: pengunjung bisa langsung memilih jenis pengalaman dari hero homepage, tanpa menjelajah menu dulu. Menu navigasi **tidak berubah**.

Ini **Level 1**: search bar hanya **mengarahkan** pengunjung ke halaman yang tepat. Ia tidak membawa tanggal dan tidak mengecek ketersediaan kursi. Tanggal dan jumlah tamu tetap dipilih di widget booking Rezdy di halaman tujuan (seperti sekarang).

**Keputusan (5 Oktober 2026):** kolom Date dan Guests **dibuang dari Level 1**. Widget Rezdy belum tentu bisa menerima tanggal dari luar, dan kolom yang tidak berpengaruh apa-apa akan menyesatkan pengunjung. Date dan Guests masuk ke **Level 2**, bersama pengecekan ketersediaan lewat Rezdy API.

### Tampilan
Satu bar horizontal bergaya kaca (navy transparan + garis emas tipis, sama dengan badge di hero), diletakkan di hero **di antara tombol "Whale Watching / Private Charter" dan info bar bawah**. Dua tombol yang sudah ada tetap dipertahankan.

| Kolom | Isi |
|---|---|
| **Type** | `Cruise` atau `Private Charter` |
| **Experience** | Berubah mengikuti Type (lihat di bawah) |
| **Search** | Tombol emas |

- Type = Cruise -> Experience berisi `EXPERIENCE_PRODUCTS` dari `lib/products.ts`. Cruise makan siang/malam otomatis ikut tersembunyi selama `DINING_CRUISES_AVAILABLE = false`, jadi tidak ada daftar kedua yang perlu dirawat.
- Type = Private Charter -> Experience berisi `CHARTER_PRODUCTS` yang sesuai: Private, Corporate, Wedding. Catering & Menus tidak dimasukkan (bukan charter). Buffet dinner/lunch ikut tersembunyi lewat flag yang sama.
- Mobile: kolom ditumpuk vertikal, tombol Search selebar layar. Mendukung mode terang & gelap.

### Perilaku saat Search ditekan
- Pilihan **Experience** dipetakan ke `href` produk di `lib/products.ts`, lalu pengunjung diarahkan ke halaman itu.
- Cruise -> halaman cruise, langsung scroll ke widget booking (`#book`).
- Private Charter -> halaman charter masing-masing (`/private-yacht-charter`, `/corporate-yacht-charter`, `/wedding-yacht-charter`).
- Experience belum dipilih -> pesan error kecil di bawah kolom itu (tidak diam saja).

### Berkas
| Berkas | Perubahan |
|---|---|
| `components/HeroSearch.tsx` | **Baru** - komponen search bar (satu komponen, satu berkas) |
| `components/Hero.tsx` | Menyisipkan `<HeroSearch />` |
| `app/globals.css` | Gaya responsif mobile (mengikuti pola `hero-infobar` yang ada) |

`Inquiry.tsx` dan halaman cruise **tidak disentuh**. Tidak ada folder top-level baru, tabel Supabase baru, route API baru, atau paket npm baru.

### Di luar cakupan (sengaja tidak dikerjakan)
- Kolom Date & Guests, dan cek ketersediaan kursi real-time (Level 2).
- Perubahan menu navigasi.
- Halaman hasil pencarian.

### Selesai berarti
- `npm run build` lolos tanpa error TypeScript.
- Di browser, tanpa error console: (a) Cruise -> halaman benar + scroll ke `#book`; (b) Private Charter -> halaman charter yang benar; (c) validasi Experience kosong tampil; (d) tampilan mobile rapi; (e) mode terang & gelap sama-sama terbaca.
- Hero, info bar, dan dua tombol lama tetap berfungsi.

### Pertanyaan terbuka untuk Tony
1. Posisi bar di hero (di bawah dua tombol) sudah sesuai, atau mau menggantikan tombol itu?
2. Tony tadi menyebut "the dates". Apakah oke kalau tanggal ditunda ke Level 2?

### Revisi — search bar yang bisa diketik (5 Oktober 2026)

**Status: DISETUJUI (5 Oktober 2026) — pencarian hanya untuk products (cruise, charter, catering), tanpa artikel blog.**

Versi dua-dropdown (commit `dfc2351` di branch `feature/hero-search`) dinilai kurang cocok: yang dimaksud Tony kemungkinan kolom pencarian yang bisa **diketik**. Revisi ini **mengganti** dua dropdown dengan satu kolom ketik, di posisi yang sama. Versi dropdown tetap aman di riwayat git.

**Tampilan**
- Satu bar kaca gelap (gaya sama dengan sekarang): ikon kaca pembesar, kolom ketik, tombol Search emas.
- Placeholder: *Search cruises & charters* (singkat, supaya tidak terpotong di HP).

**Perilaku**
- Fokus ke kolom → muncul daftar semua pilihan. Mengetik → daftar tersaring langsung (tanpa menunggu server).
- Pencocokan memakai nama produk, sub-judul, dan kata kunci umum (mis. "whale", "sunset", "wedding", "corporate", "menu", "heli").
- Pilih dengan klik, atau panah atas/bawah + Enter. Esc menutup daftar.
- Enter tanpa memilih → membuka hasil teratas. Tidak ada hasil → pesan "No matches — try "whale" or "wedding"."
- Tujuan sama seperti sebelumnya: cruise → halaman + `#book`; charter/catering → halaman masing-masing.
- Daftar sumber: `PRODUCTS` di `lib/products.ts` (cruise + charter + Catering & Menus). Cruise makan siang/malam tetap otomatis tersembunyi lewat flag yang ada.

**Berkas**
| Berkas | Perubahan |
|---|---|
| `components/HeroSearch.tsx` | Ditulis ulang: kolom ketik + daftar saran (satu komponen) |
| `app/globals.css` | Gaya blok `.hero-search` disesuaikan |
| `components/Hero.tsx` | Tidak berubah lagi |

Peta kata kunci disimpan di `HeroSearch.tsx` supaya `lib/products.ts` (dipakai menu nav dan CMS berita) tidak disentuh.

**Di luar cakupan**: mencari artikel blog/FAQ, tanggal & ketersediaan (Level 2), perubahan menu navigasi.

**Selesai berarti**: `npm run build` lolos; di browser tanpa error console: mengetik menyaring daftar, klik/Enter/panah berfungsi, "tidak ada hasil" tampil, mobile & mode terang rapi.

**Pertanyaan terbuka**: apakah pencarian hanya untuk cruise & charter, atau juga artikel blog? (Usulan: hanya cruise & charter dulu.)

### Revisi 2 — posisi di pojok kanan atas (5 Oktober 2026)

Atas permintaan pemilik situs, search bar dipindah dari bawah tombol hero ke **pojok kanan atas hero** (di bawah header, rata kanan, lebar ±420px). Isi dan perilaku pencarian tidak berubah.

- Desktop: `position: absolute; top: 118px; right: 48px`. Daftar saran sekarang membuka **ke bawah** (ruang di bawahnya lega).
- Tablet (≤1024px): lebar 380px dan turun ke 142px supaya tidak menabrak judul.
- Mobile (≤768px): pojok kanan atas bertabrakan dengan header dan judul, jadi di HP bar menempel di bagian bawah hero (di atas tombol "Ask Kai"), saran membuka ke atas.
- Berkas: `Hero.tsx` (memindahkan satu pembungkus), `globals.css`. `HeroSearch.tsx` tidak berubah.

**Penyelarasan (5 Oktober 2026):** hero terasa tidak simetris karena bar melayang di tinggi sembarang. Sekarang di desktop garis tengah bar **sama persis dengan garis tengah eyebrow** ("SUPERYACHT CHARTERS ...") di kiri, dan tepi kanannya **lurus dengan badge rating** (gutter 48px). Rumusnya memakai `max(124px, 50vh - 300px)`, sama dengan titik mulai konten hero, jadi tetap sejajar di semua tinggi layar (diukur di 720, 768, 900, dan 1080px). Titik mulai konten hero dinaikkan dari 100px ke 124px supaya bar tidak menyentuh pita header krem di mode terang. Bar dibuat lebih ramping (400px lebar, ±53px tinggi). Placeholder di mode terang diperbaiki (sebelumnya gelap di atas kaca gelap).

**Koreksi ukuran hero (5 Oktober 2026):** perubahan `Hero.tsx` sebelumnya (tinggi minimum 780px, judul `min(8vw, 13.5vh)`, titik mulai konten 124px) dibuat saat bar masih berada di bawah tombol. Setelah bar dipindah ke kanan atas, perubahan itu tidak diperlukan dan membuat hero lokal berbeda dari production. Semuanya **dikembalikan ke nilai asli** (min-height 720, judul `clamp(56px, 8vw, 120px)`, titik mulai `max(100px, 50vh - 300px)`). Satu-satunya perubahan yang tersisa di `Hero.tsx` adalah penambahan bar pencarian. Di mode terang, bar diturunkan ke 95px agar tidak tertutup pita header krem.

## Feature — GA4 di semua halaman + tag Google Ads di halaman sunset — 13 Oktober 2026

**Permintaan bos:** "Deploy the GA4 patch (GA4 on every page, Google Ads tag on the sunset page)". Tujuan: mengukur booking sunset di Google dan punya laporan GA4.

**Hasil pengecekan sebelum dikerjakan:** GA4 belum ada di kode sama sekali (`layout.tsx` hanya berisi Meta Pixel). Tag Google Ads `AW-18035686182` baru dipasang di homepage, `/riverfire-2026`, `/cruise-tickets-luxury-whale-watching`, dan 3 artikel whale watching. Halaman sunset belum punya.

**Data yang dipakai:**
- GA4 Measurement ID: `G-LZVGRY36X5` (stream "MonsterInsights – https://boattimeyachtcharters.com", properti Boattime Yacht Charters).
- Google Ads ID: `AW-18035686182` (sudah ada di `components/GoogleAdsTag.tsx`).

**Rencana (3 perubahan kecil):**
1. **Komponen baru `components/GoogleAnalytics.tsx`** — memuat `gtag.js` satu kali dan menjalankan `gtag('config', 'G-LZVGRY36X5')`. Dipasang di `app/layout.tsx` (di samping Meta Pixel), sehingga aktif di setiap halaman.
2. **`components/GoogleAdsTag.tsx` disesuaikan** — tidak lagi memuat ulang `gtag.js` (sudah dimuat oleh GA4); hanya menjalankan `gtag('config', 'AW-18035686182')`. Ini mencegah script dimuat dua kali dan data ganda di halaman yang memakai kedua tag.
3. **Halaman sunset** (`app/sunset-twilight-buffet-flavours-of-australia-aboard-the-mermaid-spirit/page.tsx`) — tambah `<GoogleAdsTag />`.

**Di luar cakupan:** event conversion booking (butuh *conversion label* dari akun Google Ads — belum ada), banner consent/cookie, mengubah halaman lain yang sudah punya tag Ads.

**Tidak ada perubahan:** database, API, Supabase, environment variable.

**"Selesai" berarti:**
- `npm run build` lolos tanpa error.
- Di browser, setiap halaman (contoh: homepage, halaman kapal, halaman sunset) mengirim request ke `googletagmanager.com/gtag/js?id=G-LZVGRY36X5`.
- Halaman sunset juga memuat konfigurasi `AW-18035686182`; `gtag.js` hanya dimuat satu kali di halaman yang punya kedua tag.
- Tidak ada error di console; tampilan halaman tidak berubah.
- Setelah deploy, GA4 → Reports → Realtime menampilkan kunjungan.
- Catatan: kalau situs lama (plugin MonsterInsights) masih hidup di domain yang sama, data bisa terhitung dua kali — perlu dicek oleh tim.

## Feature — Tracking konversi enquiry Google Ads — 19 Oktober 2026

**Permintaan bos (Tony):** Google Ads menunjukkan 0 konversi untuk kedua kampanye — enquiry dari iklan tidak terlacak.

**Hasil pengecekan:**
- Akun Google Ads Boattime: `424-143-7039`. Tag website: `AW-18035686182` (sama dengan yang sudah ada di kode).
- Tag sudah aktif di homepage, halaman whale, Riverfire, dan halaman sunset (sudah live setelah patch GA4 13 Okt). **Belum ada** di halaman charter (`/private-yacht-charter`, `/corporate-yacht-charter`, `/wedding-yacht-charter`) — padahal iklan sekarang mengarah ke sana.
- Tag hanya mencatat kunjungan. **Tidak ada event konversi** di kode. Form enquiry (`components/Inquiry.tsx`) tidak mengirim apa pun ke Google setelah berhasil terkirim.
- Semua tombol enquiry di halaman charter mengarah ke `/#inquiry` (form di homepage), jadi satu form = satu titik konversi untuk semua halaman.
- GA4 `G-LZVGRY36X5` punya link ke ID Google Ads kedua, `AW-795190437`, yang bukan akun Boattime. Ini pengaturan di GA4 Admin, bukan kode — perlu diidentifikasi/dihapus oleh Tony atau pemilik GA4.

**Rencana (3 perubahan kecil):**
1. **`components/Inquiry.tsx`** — saat `/api/inquiry` mengembalikan sukses (`res.ok`), kirim dua event: `gtag('event', 'conversion', { send_to: 'AW-18035686182/hcZSCM6erJccEKb2iphD' })` untuk Google Ads, dan `gtag('event', 'generate_lead')` untuk GA4. Tidak dikirim kalau gagal. Dibungkus pengecekan `typeof window.gtag === 'function'` supaya tidak error kalau tag diblokir (ad blocker).
2. **Helper kecil `lib/gtag.ts`** — satu fungsi `trackEnquiryConversion()` yang menyimpan conversion label di satu tempat, supaya mudah diganti.
3. **Pasang `<GoogleAdsTag />`** di halaman charter: private, corporate, wedding (+ `yacht-charter-menus` bila dipakai iklan). Supaya klik iklan (gclid) tercatat sejak pengunjung mendarat, lalu konversi di homepage terhitung ke iklan yang benar.

**Dibutuhkan sebelum bisa selesai:**
- ~~Conversion label~~ — **sudah didapat** dari konversi "Submit lead form" (Google Ads): `AW-18035686182/hcZSCM6erJccEKb2iphD`, dengan `value: 1.0`, `currency: 'AUD'` (sesuai snippet Google). Event dikirim dari handler sukses form, bukan saat page load. Konversi ini terakhir tercatat 27 Apr 2026 (status *Misconfigured* karena tidak ada sinyal 7 hari terakhir) — diharapkan pulih setelah event dipasang.
- Konfirmasi halaman charter mana saja yang dipakai iklan.

**Di luar cakupan:** konversi booking di Rezdy (iframe, harus diatur dari sisi Rezdy), klik telepon/email, banner consent, mengubah akun/link di GA4 Admin, tag di halaman kampanye lain (NYE, Valentines, Broadwater, Heli).

**Tidak ada perubahan:** database, API route, Supabase, environment variable.

**"Selesai" berarti:**
- `npm run build` lolos tanpa error.
- Di browser: kirim enquiry tes di homepage → tab Network menampilkan request ke `googleadservices.com/pagead/conversion/18035686182` (Ads) dan event `generate_lead` (GA4); tidak ada event kalau pengiriman gagal.
- Halaman charter memuat konfigurasi `AW-18035686182`; `gtag.js` tetap dimuat satu kali.
- Tidak ada error di console; tampilan tidak berubah.
- Setelah deploy: Google Ads → Conversions menampilkan status *Recording conversions* (bisa butuh beberapa jam), dan GA4 Realtime menampilkan `generate_lead`.


## Feature: tracking panggilan telepon (call tracking), 26 Oktober 2026

**Permintaan bos:** "set up call tracking". Tujuan: tahu berapa orang yang menelepon BoatTime dari iklan dan dari situs.

**Hasil pengecekan sebelum dikerjakan:**
- Panggilan dari tombol telepon di iklan Google (call asset kampanye charter) sudah diukur oleh Google Ads sendiri: tampil 2.669 kali sejak 15 Oktober, 0 panggilan. Tidak perlu kode.
- Di akun Google Ads sudah ada konversi "Call (+61 477 667 644)" (sumber: Calls from website, panggilan 60 detik ke atas, dibuat 7 April 2026), tetapi *phone snippet*-nya belum pernah dipasang, jadi tidak pernah mencatat apa pun.
- Tujuh link `tel:` di situs (menu mobile, footer, FinalCta, AboutPage, CharterSections, Inquiry, CampaignSkyToSea) tidak mengirim event apa pun ke GA4 atau Meta.

**Yang dikerjakan:**
1. **`components/GoogleAdsTag.tsx`**: menambah `gtag('config', 'AW-18035686182/YiLzCJrsspccEKb2iphD', { phone_conversion_number: '+61 477 667 644' })`. Aktif di halaman yang sudah memakai tag Ads (homepage, halaman charter, halaman cruise, artikel). Untuk pengunjung dari iklan Google, nomor di halaman diganti nomor penerusan Google, dan panggilan 60 detik ke atas dihitung sebagai konversi.
2. **`components/ContactClickTracking.tsx` (baru)**: satu listener di root layout untuk semua link `tel:` dan `mailto:`. Mengirim `phone_click` / `email_click` (parameter `click_location`: nav, footer atau page) ke GA4, dan event standar `Contact` ke Meta Pixel.
3. **`lib/gtag.ts`**: fungsi `trackContactClick`.

**Di luar cakupan:** menandai `phone_click` sebagai key event di GA4 (dikerjakan di GA4 Admin setelah event pertama masuk), jadwal jam telepon di iklan (menunggu jam kerja dari pemilik), nomor lain `tel:+61755918457` di `CampaignSkyToSea.tsx` (tidak diubah; perlu konfirmasi pemilik).

**Selesai jika:**
- Di browser, halaman dengan tag Ads menjalankan `config` dengan `phone_conversion_number` (cek `window.dataLayer`).
- Mengetuk link telepon atau email mengirim `phone_click` / `email_click` ke GA4 (DebugView atau Realtime) dan `Contact` ke Meta (Pixel Helper).
- Setelah ada panggilan nyata dari iklan Google, status konversi "Call (+61 477 667 644)" di Google Ads berubah dari "Awaiting conversions".

## Feature: hapus klaim superlatif yang tidak terbukti di halaman tujuan iklan, 26 Oktober 2026

**Permintaan:** iklan baru "luxury for every budget" (Google dan Meta) mendarat di homepage dan halaman charter. Verifier Asri menahan dua iklan karena halaman tujuan sendiri membuat klaim "terbesar" dan "termurah" yang tidak benar atau tidak terbukti. Google membaca halaman tujuan bersama iklan (kebijakan Misrepresentation), dan klaim seperti ini berisiko menurut Australian Consumer Law.

**Hasil pengecekan:** pada 21 Oktober, YOT Club (39,9 m) dan Impulsive milik Crystal Blue (40,2 m) sama-sama disewakan secara komersial di Gold Coast; Sun Goddess 34 m. Jadi "Largest vessel" / "most spacious superyacht in the category" / "Yachts larger than competitors" tidak benar. "Most reviews in the industry", "best in the industry", "price point that is unmatched" dan "premier/premiere" tidak punya sumber.

**Yang dikerjakan (hanya teks, tanpa perubahan tata letak):**
- `components/StatsBar.tsx`: label statistik "Largest vessel" menjadi "Flagship", catatan menjadi "Sun Goddess, our flagship."; paragraf "most-reviewed ... Yachts larger than competitors" ditulis ulang tanpa klaim perbandingan.
- `components/AboutOwners.tsx`: hapus kalimat "most spacious ... price point that is unmatched", "best in the industry" dan "most reviews in the industry". Judul "Where luxury meets affordability." tetap.
- `components/CharterPageCorporate.tsx`, `components/CharterPagePrivate.tsx`: "the Gold Coasts premiere Superyacht" menjadi "Sun Goddess, Boattime's flagship superyacht"; "the premier event venue" menjadi "an event venue on the water".
- `lib/vessels.ts`: FAQ Sun Goddess tidak lagi menyebut "most spacious superyacht in her category on the Gold Coast" (tetap "the largest vessel in the Boattime fleet", yang benar).

**Di luar cakupan:** judul ulasan "3,910 guests can't be wrong" (angka itu jumlah ulasan, bukan tamu; perlu konfirmasi pemilik), dan teks "premier" di halaman berita dan About.

**Selesai jika:** homepage, /corporate-yacht-charter, /private-yacht-charter dan /sun-goddess-gold-coast tidak lagi memuat "largest vessel", "most spacious", "unmatched", "best in the industry", "most reviews", "larger than competitors" atau "premiere".

## Feature: halaman PREVIEW redesign homepage (meniru layout bluuu.tours), 27 Oktober 2026

**Status: MENUNGGU PERSETUJUAN. Belum ada kode yang ditulis.**

**Permintaan (Tony via tim):** redesign homepage dengan layout dan susunan teks seperti https://bluuu.tours/ (khusus homepage). Hasilnya dibuat sebagai halaman preview terpisah supaya homepage live tidak berubah, untuk dipresentasikan ke Tony.

### Apa ini & siapa yang pakai
Satu halaman baru **`/homepage-preview`**. Dipakai tim untuk presentasi internal, bukan untuk pengunjung. Tidak dilink dari menu manapun, tidak masuk sitemap, ditandai `noindex` supaya Google tidak mengindeksnya. Homepage `/` tidak disentuh sama sekali.

### Tech
Next.js App Router + Tailwind, sama seperti situs. Tidak ada database, API, atau Supabase. Semua file baru ada di `app/homepage-preview/` (komponen disimpan satu folder dengan halamannya, sesuai aturan proyek). Tidak ada file komponen lama yang diubah, tidak ada folder top-level baru. Gaya CSS khusus preview memakai awalan `.hp-` dan diimpor dari halaman itu sendiri, jadi tidak menyentuh `globals.css`.

### Susunan halaman (atas ke bawah, mengikuti urutan bluuu.tours)

| # | Section bluuu.tours | Versi Boattime di preview |
|---|---|---|
| 1 | Header: logo kiri, link tengah, tombol Menu | Logo kiri, link tengah (Fleet, Experiences, FAQ), **2 tombol saja di kanan**: **Enquiry** (menuju form enquiry yang sekarang, `/#inquiry`) dan **Call** (`tel:+61474735395`). Menu hamburger di HP. |
| 2 | Hero foto penuh: "Discover *Nusa Penida*", 1 kalimat, harga, tombol "Explore Tours", deretan rating, "Explore" di bawah | Foto hero **yang sama dengan homepage sekarang** (sementara). "Discover *the Gold Coast*", 1 kalimat, "Cruise tickets from $79 per person", tombol "Explore Cruises" (scroll ke bawah), rating 4.7 + 3,910+ reviews. Komponen background dibuat siap diganti video bunny.net nanti (cukup isi satu URL). |
| 3 | "Everything you want is already *covered*": 6 kartu inklusi bernomor 01-06 + ikon | "Everything you want is already *covered*": 6 kartu dengan ikon garis (SVG, tanpa emoji). |
| 4 | "Choose your *tour type*": 2 kartu foto besar | "Choose your *cruise type*": **Cruise Tickets** (ke `/tickets`, "from $79 / person") dan **Private Charter** (ke `/private-yacht-charter`). |
| 5 | (tidak ada di bluuu, permintaan khusus) | **Experiences**: 3 kartu saja: **Luxury Sunset** (`/luxury-broadwater-cruise`), **NYE 2027** (`/nye-2027`), **Luxury Whale Watching** (`/cruise-tickets-luxury-whale-watching`). Gaya kartu sama dengan section 4. |
| 6 | (tidak ada di bluuu, **dipertahankan atas permintaan**) | **"Two vessels. One horizon."** dipakai dari komponen `Fleet` yang sudah ada, tanpa diubah. |
| 7 | "Captured by *our guests*": galeri mosaik 5 foto | Galeri mosaik 5 foto dari foto milik sendiri di `/public` + tombol "Show all photos". |
| 8 | "A premium tour with *seamless flow*": angka 4.9, badge platform, 3 kartu ulasan | "A premium cruise with *seamless flow*": angka 4.7, 3,910+ reviews, 3 kartu ulasan yang diambil dari ulasan asli di `components/Reviews.tsx`. |
| 9 | FAQ: 3 pertanyaan + "See all questions" | FAQ: 3 pertanyaan pertama dari `lib/faqs.ts` (sumber yang sama dengan homepage), "See all questions" membuka semuanya. |
| 10 | Footer gelap: 4 kolom link + tulisan raksasa "BLUUU" samar | Footer gelap: kontak, alamat, link (Fleet, Sun Goddess, Mermaid Spirit, Tickets, Private Charter, FAQ, Blog), sosial, tulisan raksasa samar "BOATTIME". |

### Section homepage sekarang yang TIDAK dipakai di preview
StatsBar, WhaleSection, Cruises, YachtChartersSection, Reviews (versi lama), CtaBand, Destinations, AboutOwners, FinalCta, Inquiry (form), TickerBar, search bar hero, infobar (sunset/sea state). Semuanya tetap ada di homepage live; hanya tidak ditampilkan di preview.

### Keputusan yang saya ambil sendiri (bilang kalau mau diubah)
1. **Layout dan teks mengikuti bluuu, warna dan font tetap Boattime** (navy + gold, Cormorant + Montserrat). Meniru warna biru bluuu akan membuat situs tidak terlihat seperti Boattime lagi.
2. **Preview hanya tema gelap**, tidak ikut tombol light/dark.
3. **Angka rating hanya yang sudah terbit di situs**: 4.7 dan 3,910+ reviews. Tidak ada rincian per platform (bluuu punya Google/TripAdvisor/Airbnb 4.9) karena kita tidak punya angka itu.
4. **Harga hanya dari halaman yang sudah ada**: Sunset dari $79, Whale Watching dari $79.50, NYE $169 per orang. Harga Private Charter tidak ada di situs, jadi kartunya tulis "Tailored to your group" tanpa angka.
5. **Tidak menyalin klaim bluuu yang tidak bisa kita buktikan**: label "Best Price Guaranteed", badge "Best Value" / "Most Popular", dan FAQ "Why are we more expensive". Alasannya: baru 26 Oktober kita menghapus klaim superlatif dari homepage karena Google dan Australian Consumer Law.
6. **Kartu "Everything is covered" (6 kartu)**: isi saya ambil dari fitur kapal yang sudah ada di situs (Bose audio, dua bar, galley, dek atas, dll.). Ini draf, perlu dicek tim apakah benar termasuk di tiket.
7. **Galeri "Captured by our guests"**: kita belum punya foto tamu, jadi pakai foto kapal/cruise milik sendiri. Judul diganti jadi "Moments *on the water*" supaya tidak berbohong.
8. **Tombol WhatsApp "Chat with us" di pojok bluuu tidak ditiru**, karena pojok kanan bawah sudah dipakai widget Kai.
9. **Tracking**: GA4 dan tracking klik telepon dari layout utama tetap aktif otomatis. Tag Google Ads **tidak** dipasang di preview supaya tidak mengacaukan data iklan.

### Pertanyaan terbuka (butuh jawaban kamu / Tony)
1. **Nomor telepon**: kamu minta +61 474 735 395, tapi seluruh situs sekarang memakai **+61 477 667 644** (dan Google Ads call tracking terpasang untuk nomor itu). Di preview saya pakai nomor yang kamu kasih. Kalau nanti live, apakah nomor ini menggantikan yang lama? Kalau ya, tracking panggilan Google Ads perlu disesuaikan.
2. **Form enquiry**: bluuu tidak punya form di homepage, tapi kita punya. Di preview tombol Enquiry menuju `/#inquiry` di homepage lama. Kalau redesign ini nanti jadi homepage, form-nya ditaruh di mana (section di bawah FAQ, atau halaman terpisah)?
3. **Cara menunjukkan ke Tony**: `localhost:3000` hanya bisa dilihat dari laptop kamu. Supaya Tony bisa buka sendiri, perlu di-push ke branch dan Vercel membuat link preview. Saya **tidak** akan push apapun sebelum kamu bilang.

### Tidak dikerjakan
Mengganti homepage live, video bunny.net (pakai foto dulu), mengubah Nav/Footer yang ada, menambah ke sitemap, versi mobile pixel-perfect untuk setiap breakpoint (tetap responsif, tapi fokus utama desktop untuk presentasi).

### Selesai jika
- `npm run build` lolos tanpa error TypeScript.
- `/homepage-preview` terbuka di browser tanpa error console, 10 section tampil berurutan seperti tabel di atas.
- Header hanya punya 2 tombol (Enquiry, Call) dan link Call benar `tel:+61474735395`.
- Ketiga link experience, dua link tipe cruise, dan link kapal di section "Two vessels" membuka halaman yang benar.
- Tampilan di lebar HP (375px) tidak ada scroll horizontal.
- Halaman memuat `noindex`, tidak ada di `sitemap.ts`.
- Homepage `/` dicek ulang: tampilan identik dengan sebelumnya.

### Status: preview SELESAI dibangun, 27 Oktober 2026 (belum di-commit / di-push)

Halaman: **`/homepage-preview`**. Semua file di `app/homepage-preview/` (13 file: `page.tsx`, `preview.css`, 9 komponen section, `contact.ts`, `ForceDark.tsx`). Tidak ada file lama yang diubah; satu-satunya komponen lama yang dipakai ulang adalah `Fleet` ("Two vessels. One horizon.", tanpa diubah) dan `lib/faqs.ts`.

Terverifikasi:
- `npm run build` lolos (route `/homepage-preview` terbentuk, statis).
- Di browser (dev server): 10 section tampil berurutan, tema gelap, `<meta robots="noindex, nofollow">`, tidak ada error console, tidak ada scroll horizontal di lebar 390px.
- Link: Call = `tel:+61474735395`; Enquiry menuju form di homepage (`/#inquiry`); Cruise Tickets `/tickets`; Private Charter `/private-yacht-charter`; tiga experience ke halaman masing-masing; dua link kapal dari section Fleet; footer.
- Homepage `/` dibuka ulang: tampil seperti sebelumnya. `sitemap.ts` tidak menyebut preview.

Hal yang berbeda dari rencana / perlu diketahui:
- Hamburger HP dibuat (menu 3 link). Di HP tombol Call menjadi ikon telepon saja agar muat.
- Slot video: `HERO_VIDEO_URL` di `PreviewHero.tsx` dikosongkan; isi dengan URL MP4 bunny.net, foto otomatis jadi poster.
- Draf yang perlu dicek tim: 6 kartu "covered", teks pendek di tiap kartu cruise/experience.
- Foto "Moments on the water" memakai foto milik sendiri (belum ada foto tamu).
- Tombol Enquiry di preview menuju `/#inquiry` homepage lama; nasibnya setelah redesign jadi homepage masih jadi pertanyaan terbuka (nomor 2 di atas).

### Revisi preview, 27 Oktober 2026: navbar asli + tombol di hero

Permintaan: navbar dibuat sama seperti homepage sekarang; tombol Enquiry dan Call dipindah dari header ke hero.

- **Navbar:** preview memakai komponen `Nav` yang sama dengan situs live (logo, dropdown, tombol Tickets, menu HP). `components/Nav.tsx` mendapat satu opsi `preview` (bawaan `false`, jadi semua halaman lain tidak berubah). Dengan `preview`: link **Fleet, Whale, FAQ** dihilangkan (desktop dan menu HP), **Experiences** dan **Yacht Charter** tetap ada tetapi label-nya hanya membuka dropdown (tidak lagi lompat ke section homepage), **Blogs** tetap menuju `/boattime-news`, tombol tema terang/gelap disembunyikan karena preview hanya gelap. Header buatan saya sebelumnya (`PreviewHeader.tsx`) dihapus.
- **Hero:** tombol **Enquiry** (emas, menuju form di homepage `/#inquiry`) dan **Call +61 474 735 395** (`tel:+61474735395`) menggantikan tombol "Explore Cruises". Komponen: `HeroActions.tsx`.
- Menu HP bawaan `Nav` masih menampilkan nomor lama `+61 477 667 644` di bagian bawah; belum diubah (bagian pertanyaan terbuka nomor 1).

Terverifikasi di browser: navbar preview = Experiences, Yacht Charter, Blogs, Tickets; kedua dropdown terbuka saat hover; menu HP berisi Experiences, Yacht Charter, Blogs; tidak ada error console; navbar homepage `/` tetap lengkap (Fleet, Whale, Experiences, Yacht Charter, FAQ, Blogs + tombol tema); `tsc --noEmit` bersih.

### Widget Kai disembunyikan di preview, 27 Oktober 2026
Atas permintaan: widget chat Kai tidak tampil di `/homepage-preview` untuk sementara. Di `components/kai/KaiWidget.tsx` ditambah daftar `HIDE_KAI_ON = ['/homepage-preview']`; widget tidak dirender di path yang ada di daftar itu. Halaman lain tidak berubah (Kai tetap tampil di homepage dan semua halaman lain). Untuk memunculkan lagi di preview: hapus path itu dari daftar. Untuk menyembunyikan di seluruh situs: tambah `'*'` ke daftar. Terverifikasi: preview 0 elemen Kai; homepage `/` tetap menampilkan "Ask Kai"; `tsc --noEmit` bersih.

### Preview mendukung mode terang, 27 Oktober 2026
Permintaan: tombol terang/gelap harus ada lagi di navbar preview. Sebelumnya disembunyikan karena preview dikunci ke gelap (`ForceDark`).

- Tombol tema di `Nav` ditampilkan lagi (opsi `preview` kini hanya menghilangkan Fleet/Whale/FAQ dan mengubah label dropdown). `ForceDark.tsx` dihapus.
- `preview.css`: warna kini token yang ikut tema (`[data-theme='light'] .hp-root`): latar krem, teks navy, emas untuk teks memakai emas gelap `#725811` (setara `--gold-ink`), emas untuk isian tombol `#b8943e`. Hero, kartu foto, tombol galeri dan footer memakai token gelap di kedua tema (teks di atas foto / pita gelap).
- Section buatan preview kini memakai `<div role="region">`, bukan `<section>`: aturan global mode terang `main section *` memaksa warna teks dengan `!important` dan akan menimpa gaya preview. Teks di atas foto memakai kelas `on-photo` yang sudah ada.
- Bug ditemukan lewat audit: teks ulasan tamu berwarna krem tetap sehingga tak terlihat di mode terang. Diganti token `--hp-body`.
- Terverifikasi: audit kontras otomatis pada 57 elemen teks per tema, 0 gagal di terang dan gelap (angka dekoratif 01-06 dikecualikan); semua section dilihat langsung di mode terang; `tsc --noEmit` bersih.

### Form enquiry di sebelah FAQ, 27 Oktober 2026
Permintaan: tombol Enquiry harus menuju form kita, dan form ditaruh di sebelah FAQ.

- Section FAQ preview kini dua kolom: FAQ di kiri, form enquiry di kanan (`id="inquiry"`). Di HP form turun di bawah FAQ, satu kolom.
- **Tombol Enquiry di hero** scroll halus ke form di halaman yang sama (tidak lagi pindah ke homepage lama). Dua tombol "Reserve a Cruise / Custom Enquiry" di menu HP juga begitu (`handleHashNav` di `Nav.tsx` mendapat parameter `onThisPage`, bawaan `false`, hanya dipakai saat `preview`).
- Form baru `app/homepage-preview/EnquiryForm.tsx`: kolom, kolom wajib, validasi, tujuan (`POST /api/inquiry`) dan pelacakan konversi (`trackEnquiryConversion`) **sama dengan** `components/Inquiry.tsx`. Dibuat salinan terpisah supaya komponen live tidak disentuh dan gaya mengikuti tema preview. Satu perbedaan: pilihan "Cathering" di form lama (salah eja, ikut terkirim ke email) ditulis "Catering".
- **Penting:** form ini mengirim email sungguhan ke `info@boattimeyachtcharters.com.au` dan ke pengisinya (Resend), di preview maupun production.
- Terverifikasi: tombol hero membawa ke form (URL tetap `/homepage-preview`); kirim kosong menandai 6 kolom wajib; kirim terisi dengan `fetch` palsu menghasilkan payload yang sama dengan form live (name, email, phone, date, guests, vessel, charter, note), pesan sukses, dan form kosong lagi; **tidak ada email sungguhan yang dikirim saat tes**. Audit kontras 38 elemen di terang dan gelap: 0 gagal. HP 390px: tidak ada scroll horizontal. `tsc --noEmit` bersih, tanpa error console.
- Section "Inquiry" lama (dengan alamat, jam, nomor) tidak ikut dipakai; nomor telepon di preview tetap +61 474 735 395.

## Feature: preview meniru FONT dan WARNA bluuu.tours, 27 Oktober 2026

**Status: MENUNGGU PERSETUJUAN. Belum ada kode yang ditulis.**

**Permintaan (Tony):** layout sudah oke. Sekarang gaya huruf dan skema warna halaman `/homepage-preview` juga disamakan dengan https://bluuu.tours/. Ini **membatalkan keputusan 1** di spec preview sebelumnya ("warna dan font tetap Boattime"). Layout, teks, form, dan semua yang sudah jadi tidak berubah; yang berubah hanya tampilan.

### Hasil pembacaan langsung dari bluuu.tours (bukan tebakan dari screenshot)

**Huruf**
| Bagian | Nilai di bluuu |
|---|---|
| Font | **Petrov Sans**, hanya berat 400 dan 600 yang dimuat |
| Judul hero (H1) | 96px, berat 600, letter-spacing -3px, line-height ~0.98 |
| Judul section (H2) | 40px, berat 600, letter-spacing -1px, line-height 44px |
| Kata aksen di judul | font sama, miring (*italic*), berat 600, berwarna biru. Miringnya **buatan browser** (sengaja tidak ada file italic) |
| Eyebrow ("INCLUDED") | 13px, berat 700, huruf kapital, letter-spacing 2.4px |
| Subjudul | 17px, berat 400 |
| Judul kartu / pertanyaan FAQ | 15px berat 700 / 16px berat 600 |
| Teks kartu foto | 14px, putih 70% |
| Angka rating / total ulasan | 32px / 40px, berat 700 |
| Label kecil (GOOGLE, dll.) | 11px, berat 600, kapital, letter-spacing 1.5px |

**Warna**
| Fungsi | Nilai |
|---|---|
| Biru utama (skala) | 500 `#007FFF`, 600 `#0073E0`, 700 `#005CB3` |
| Eyebrow dan kata aksen di latar terang | `#0073E0` |
| Kata aksen di hero | `#66BDFF` |
| Eyebrow dan kata aksen di latar navy | `#60A5FA` |
| Tombol utama | latar `#1A6FFF`, teks putih, bentuk pil (radius 999px), cahaya biru `rgba(26,111,255,.55)` di sekelilingnya |
| Teks judul / isi / redup | `#0F172A` / `#475569` / `#64748B` |
| Latar section | abu `#F4F5F6` (Included, Galeri, Ulasan), putih `#FFFFFF` (FAQ), navy `#0D1F3C` (Choose your tour type), footer `#070F1F` |
| Kartu | putih, border `#EDF0F2`, bayangan sangat tipis; radius **16px** (included), **12px** (ulasan), **24px** (kartu foto) |
| Angka 01-06 di kartu | `rgba(0,115,224,.07)`, 32px berat 900 |
| Badge di foto | pil, latar `rgba(15,23,42,.75)`, 11px berat 700 |

Urutan section bluuu: foto (hero) → abu → **navy** → abu → abu → putih → **navy tua** (footer). Jadi bluuu **terang dengan dua blok gelap**; sekarang preview kita gelap total.

### ⚠️ Font: Petrov Sans itu font berbayar
Petrov Sans buatan **Fontfabric**, dijual komersial (daftar Fontspring: mulai $35 per gaya, keluarga lengkap dari $194; lisensi web perlu dibaca sebelum membeli). bluuu memuat file font-nya dari server mereka sendiri. **Kita tidak boleh menyalin file itu** dari situs mereka. Dua jalan:

- **A. Beli lisensi web Petrov Sans** (kemungkinan hanya 2 gaya: Regular dan SemiBold), taruh di proyek. Hasilnya persis sama dengan bluuu. Yang membeli: kamu/Tony; saya tidak bisa membeli.
- **B. Pakai font gratis yang paling mirip dari Google Fonts** untuk presentasi sekarang. Saya akan membandingkan 3-4 kandidat (Outfit, Sora, Lexend, Urbanist) berdampingan dengan screenshot bluuu dan memilih yang terdekat. Kalau Tony mau persis, ganti ke A cukup satu baris.

**Saran saya: B dulu** (bisa langsung dipresentasikan, tanpa biaya, tanpa risiko lisensi), lalu A kalau Tony tetap mau huruf yang identik.

### Rencana perubahan (hanya tampilan)
1. **`preview.css`**: token warna dan huruf diganti dengan nilai bluuu di atas. Tema **terang = persis bluuu**. Tema **gelap** (tombol terang/gelap di navbar tetap ada) **saya turunkan sendiri** dari dua warna navy bluuu (`#0D1F3C`, `#070F1F`), karena bluuu tidak punya mode gelap.
2. **Bentuk**: kartu dan form membulat (12 / 16 / 24px), semua tombol berbentuk pil, tombol utama memakai cahaya biru. Bayangan kartu tipis seperti bluuu.
3. **Huruf**: H1/H2/eyebrow/subjudul/kartu memakai ukuran, berat, dan letter-spacing di tabel. Kata aksen miring berwarna biru.
4. **Navbar dan "Two vessels. One horizon."** tetap komponen yang sama (tidak diedit). Warna dan hurufnya diganti lewat token yang dibaca keduanya, ditimpa hanya di dalam halaman preview. Warna emas yang tertulis mati di komponen itu (kalau ada) saya timpa dengan CSS khusus preview. Kalau ada yang bandel, saya laporkan.
5. **Logo Boattime tidak diubah** (putih/navy, tanpa emas, jadi cocok di latar biru).
6. **Tidak ada teks, foto, atau logo bluuu yang disalin.** Hanya gaya.

### Keputusan yang saya ambil sendiri
- Preview **dibuka dalam tema terang** (seperti bluuu), supaya perbandingan dengan bluuu langsung terlihat. Pengunjung yang sudah pernah memilih gelap tetap melihat gelap.
- Klaim bluuu yang tidak bisa kita buktikan tetap tidak disalin ("Best Price Guarantee", "Best Value", "Most Popular").

### Pertanyaan terbuka
1. **Font: A atau B?** (saran saya B dulu).
2. **Kalau nanti preview ini jadi homepage:** halaman lain (cruise, charter, kapal, blog) masih navy + emas + Cormorant. Homepage biru dan halaman lain emas akan terlihat seperti dua situs berbeda. Apakah seluruh situs nanti ikut diganti, atau hanya homepage? (Hanya perlu diputuskan sebelum live; tidak mengubah pekerjaan sekarang.)

### Tidak dikerjakan
Mengubah homepage live atau halaman lain, menyalin konten bluuu, membeli font, video bunny.net, menyentuh form/Kai/tracking.

### Selesai jika
- `tsc --noEmit` bersih, `/homepage-preview` terbuka tanpa error console.
- Dibandingkan berdampingan dengan bluuu.tours di lebar desktop: font, ukuran/berat judul, warna latar tiap section, warna eyebrow dan kata aksen, bentuk tombol (pil + cahaya biru), radius kartu cocok dengan tabel di atas.
- Mode terang dan gelap sama-sama lolos audit kontras otomatis (teks 4.5:1, teks besar 3:1); dikecualikan hanya angka dekoratif 01-06.
- Navbar dan section Fleet ikut berubah gaya dan tidak ada sisa emas yang mencolok.
- Tampilan HP 390px tidak ada scroll horizontal; form, tombol hero, dan menu HP tetap berfungsi.
- Homepage `/` dan halaman lain terbuka seperti sebelumnya (tidak ikut berubah warna/huruf).

### Status: font dan warna bluuu SELESAI, 27 Oktober 2026 (belum di-commit)

Keputusan yang disetujui: font **B** (font gratis pengganti), dan tema ini nanti dipakai untuk **seluruh situs**, bukan hanya homepage. Karena itu dirancang agar mudah dipindah: kartu dan foto **membulat** (12 / 16 / 24px), tombol berbentuk pil.

**Font:** Exo 2 (Google Fonts, bobot 400 dan 600, hanya tegak). Dipilih dari 8 kandidat yang dibandingkan berdampingan dengan bluuu pada 96px (Sora, Lexend, Exo 2, Saira, Outfit, Space Grotesk, Unbounded, Urbanist). Exo 2 paling mirip bentuknya (huruf kotak membulat) dan lebarnya hanya sekitar 5% di atas Petrov Sans. Miring (italic) dibuat browser, sama seperti bluuu. Satu file: `app/homepage-preview/fonts.ts`; untuk beralih ke Petrov Sans berlisensi, ganti isinya dengan `next/font/local`.

**File baru / berubah (semua di `app/homepage-preview/`, kecuali dicatat):**
- `theme.css` (baru): token bluuu pada `.hp-theme` + peta ke token lama (`--navy`, `--cream`, `--gold`, `--font-*`) supaya `Nav` dan `Fleet` ikut berubah tanpa diedit; gaya navbar (transparan di atas foto, bar navy saat di-scroll, tombol Tickets berbentuk pil bercahaya biru, dropdown membulat); gaya "Two vessels" (foto membulat, chip pil, tautan biru). **Jalur pindah ke seluruh situs:** blok `--bl-*` dan peta token lama dipindah ke `:root`, tema terang/gelap ke `:root` / `[data-theme]`; komponen tidak perlu diubah.
- `preview.css` (ditulis ulang): ukuran dan berat huruf, jarak, kartu, tombol pil, form membulat, latar section bergantian (abu, navy, putih) seperti bluuu.
- `fonts.ts`, `DefaultLight.tsx` (baru): preview terbuka **terang** bila pengunjung belum pernah memilih tema; pilihan lewat tombol tema tersimpan dan menang.
- `CruiseTypeSection`, `ExperiencesSection`, `HeroActions`, `EnquiryForm`, `page.tsx`: hanya nama kelas dan pembungkus tema.
- `components/*` tidak diubah pada langkah ini.

**Dua penyimpangan kecil dari bluuu, sengaja, demi aksesibilitas:**
1. Warna **teks** biru dan abu bluuu (`#0073E0`, `#64748B`) diukur 4.25 dan 4.36 terhadap latar abu bluuu sendiri, sedikit di bawah standar 4.5:1. Untuk teks dipakai `#0067D1` dan `#5B6B81` (rona sama, sedikit lebih gelap).
2. Isian tombol utama `#1A6FFF` (putih di atasnya 4.41:1) diubah menjadi `#1768FA` (4.78:1). Selisihnya tidak terlihat mata.

**Terverifikasi:**
- `tsc --noEmit` bersih; tidak ada error console.
- Audit kontras otomatis (153 elemen teks, mode terang dan gelap): **0 gagal**. Dikecualikan: tulisan raksasa dekoratif "BOATTIME", angka 01-06, dan bintang rating (dekoratif, sudah ada teks dan label alternatif).
- Dibandingkan dengan bluuu: font dan ukuran H1 96px/600/-3px, H2 40px/600/-1px, eyebrow 13px/600/2.4px kapital, kata aksen miring biru (`#66BDFF` di atas foto, `#60A5FA` di atas navy), tombol utama pil berwarna biru dengan cahaya, kartu 16/12/24px, urutan latar abu → navy → putih → abu → putih → abu → putih → footer `#070F1F`.
- Terang dan gelap diperiksa visual di semua section; HP 390px tidak ada scroll horizontal, menu HP berfungsi.
- Homepage `/` tidak berubah (Cormorant, gelap, navbar lengkap, tombol Tickets bersudut tajam, tanpa `.hp-theme`).

**Perbedaan bluuu yang diketahui:** bluuu tidak punya mode gelap (mode gelap di sini turunan dari dua navy bluuu); tidak ada ilustrasi ikon bluuu (kita pakai ikon garis); tulisan "BOATTIME" raksasa mengikuti font baru; menu HP bawaan masih menampilkan nomor lama +61 477 667 644.

### Revisi preview, 27 Oktober 2026 (malam): zig-zag, foto kapal melebar, FAQ penuh, font diganti

1. **Latar zig-zag putih / gelap** setelah hero: Included (putih) → Cruise type (navy) → Experiences (putih) → Two vessels (navy) → Galeri (putih) → Ulasan (navy) → FAQ + form (putih) → footer (navy). Menggantikan abu-abu. Kelas `.hp-dark` (di `theme.css`) menandai blok gelap dan menukar semua token ke nilai gelap, termasuk token lama yang dibaca `Fleet`, di kedua tema. Mode gelap: putih menjadi navy `#0D1F3C`, blok gelap menjadi `#070F1F`.
2. **Two vessels:** foto kembali melebar sampai tepi layar (seperti desain asli), dengan sudut dalam membulat 24px (sudut yang menempel ke tepi layar tetap lurus). Di HP foto membulat penuh dengan margin. Kolom teks tetap sejajar dengan judul dan galeri interior.
3. **FAQ:** tombol "See all questions" dihapus; keenam pertanyaan langsung tampil (tetap berupa akordeon).
4. **Font diganti dari Exo 2 ke Urbanist.** Exo 2 terasa seperti "gaya AI". Pemilihan kali ini diukur: lebar 12 teks dan 5 proporsi huruf (tinggi huruf kecil, tinggi kapital, o, O, i) diukur pada Petrov Sans langsung di bluuu.tours, lalu dibandingkan dengan ±60 font Google yang punya bobot 400 dan 600. Urbanist terdekat (selisih rata-rata ±3%, peringkat 2 sekitar 4.5%; Exo 2 tidak masuk 18 besar) dan punya bobot 600 asli. Questrial secara angka mirip tetapi hanya punya satu bobot.
- Terverifikasi: `tsc --noEmit` bersih; audit kontras 158 elemen di terang dan gelap, 0 gagal; HP 390px tanpa scroll horizontal; tidak ada error console.

## Rencana: tema bluuu untuk SELURUH situs, 27 Oktober 2026

**Status: MENUNGGU PERSETUJUAN. Belum ada kode yang ditulis.**

**Permintaan:** setiap halaman memakai tema (font, warna, sudut membulat) dan **navbar yang sama dengan `/homepage-preview`**, bukan hanya homepage.

**Kenapa halaman lain belum berubah:** itu disengaja. Sesuai spec yang disetujui, tema hanya dipasang di dalam `/homepage-preview` (pembungkus `.hp-theme`) supaya situs live tidak berubah sebelum Tony melihat dulu. Pertanyaan "apakah seluruh situs ikut?" sudah dicatat sebagai pertanyaan terbuka; jawabannya sekarang: ya.

### Ukuran pekerjaan (diukur langsung dari kode)
| Hal | Jumlah |
|---|---|
| Halaman publik | 22 (semuanya memakai `Nav`; 21 memakai `Footer`) |
| File komponen halaman | 51 di `components/` |
| Warna emas tertulis di kode (hex, rgba, `var(--gold)`) | 824 kemunculan di 42 file |
| Pemakaian token lama (`--navy`, `--cream`, `--font-display`) | 605 kemunculan |
| Aturan khusus mode terang di `globals.css` | 149 aturan (file 5.055 baris) |

Artinya: **token lama (605) otomatis ikut berubah** begitu tema dipindah ke `:root` (cara yang sudah terbukti pada Navbar dan Fleet). Yang **tidak otomatis**: emas yang tertulis mati sebagai hex/rgba, sudut tajam pada kartu/foto/tombol, dan beberapa aturan mode terang yang menimpa. Itu dikerjakan per halaman.

### Cara kerja yang diusulkan (aman, bisa dibalik)
1. **Sakelar tema (`data-skin="bluuu"` pada `<html>`).** Seluruh gaya baru hanya aktif kalau sakelar menyala, dikendalikan satu variabel lingkungan. Jadi kode bisa di-deploy ke production dalam keadaan **mati** (situs tidak berubah), dicek di link preview Vercel, lalu dinyalakan dengan satu perubahan. Menyalakan dan mematikan tidak butuh kode.
2. **Navbar:** `Nav` memakai versi preview sebagai bawaan untuk semua halaman (Experiences, Yacht Charter, Blogs, Tickets, tombol tema). Link Fleet, Whale, FAQ hilang dari semua halaman (dulu mengarah ke section homepage).
3. **Tema global:** blok token `--bl-*` dan peta token lama dipindah dari `.hp-theme` ke `html[data-skin='bluuu']`; Urbanist dimuat di `layout.tsx`.
4. **Bentuk:** aturan pembulatan (kartu 12/16/24px, foto, chip, tombol pil, form) ditulis sekali untuk pola yang berulang, lalu disesuaikan per halaman.
5. **Per halaman:** perbaiki sisa emas yang tertulis mati dan cek mode terang + gelap: Charter (4), Cruise (±10), Yacht (2), About, Tickets, News + artikel, Industry, Campaign. Urutan: halaman yang dipakai iklan dulu (private/corporate/wedding charter, whale, sunset).
6. **Footer:** satu footer (gaya footer preview) untuk semua halaman, bila disetujui.
7. **Yang tidak ikut diubah:** isi/teks halaman, struktur section halaman lain, form, Kai, tracking, SEO, admin.

### Hal yang perlu kamu tahu / putuskan
1. **Halaman iklan.** Halaman charter dan cruise adalah tujuan iklan Google dan Meta yang sedang jalan. Tampilan yang berubah total di tengah kampanye bisa mengubah konversi dan skor Landing Page di Google Ads. Usul: nyalakan sakelar setelah Tony setuju dan pantau konversi beberapa hari.
2. **Homepage `/`.** Rencana ini hanya menyentuh tema dan navbar. Mengganti isi `/` dengan desain preview adalah langkah terpisah (menyalin `/homepage-preview` ke `/`). Mau digabung atau terpisah?
3. **Tema bawaan situs.** Sekarang pengunjung baru melihat **gelap**. bluuu itu terang. Mau bawaan situs jadi terang (seperti preview), atau tetap gelap?
4. **Bertahap atau sekaligus?** Usul: tahap 1 = sakelar + navbar + font + warna global + pembulatan umum (efek di 22 halaman, kasar tapi konsisten); tahap 2 = poles per halaman. Tahap 1 saja sudah membuat semua halaman terlihat satu keluarga.
5. **Footer baru** untuk semua halaman, atau footer lama tetap dengan warna baru?

### Selesai jika (tahap 1)
- `tsc --noEmit` bersih; `npm run build` lolos.
- Sakelar mati: ke-22 halaman identik dengan sebelumnya. Sakelar menyala: navbar sama dengan preview di semua halaman, font Urbanist, warna biru, tidak ada kartu atau foto bersudut tajam yang mencolok, terang dan gelap sama-sama terbaca (audit kontras otomatis per halaman).
- Tidak ada scroll horizontal di 390px; form, widget Kai, tracking telepon/email, dan JSON-LD tetap bekerja.

### Perbaikan: preview selalu terbuka putih, 27 Oktober 2026
Gejala: pemilik melihat preview serba navy (tanpa section putih). Penyebab: saat pengujian, tombol tema diklik dan mode gelap tersimpan di localStorage browser pemilik; preview menghormati pilihan tersimpan itu, dan di mode gelap section "putih" memang berwarna navy. Perbaikan: preview **selalu terbuka terang** (putih bergantian dengan navy) apa pun tema yang tersimpan di halaman lain. Hanya pilihan yang dibuat dengan tombol tema **di dalam preview pada tab itu** (sessionStorage `hp-theme`) yang dipertahankan saat reload. Skrip kecil di `page.tsx` menyetel tema sebelum cat pertama (tanpa kedipan gelap), `DefaultLight.tsx` menjaganya. Terverifikasi: dengan `localStorage.theme='dark'` preview tetap terbuka putih; tombol tema berfungsi; tanpa error console pada pemuatan bersih.

## Pelaksanaan: tema bluuu untuk SELURUH situs, tahap 1, 27 Oktober 2026

**Disetujui pemilik** ("kita aplikasikan design system baru ke semua pages yang ada sekarang"). Lima pertanyaan di rencana sebelumnya tidak dijawab satu per satu, jadi dipakai **saran saya** (semuanya bisa diubah):
1. **Sakelar:** tema aktif secara bawaan. Variabel lingkungan `NEXT_PUBLIC_SKIN=classic` mematikannya dan mengembalikan tampilan lama persis (tombol darurat). Tanpa variabel itu: tema baru.
2. **Homepage `/`:** hanya mendapat tema + navbar baru. Isinya tidak diganti dengan desain preview (langkah terpisah).
3. **Tema bawaan:** **terang** (seperti bluuu dan preview) untuk pengunjung baru; pilihan tersimpan tetap dihormati. Sebelumnya bawaan situs gelap.
4. **Bertahap:** tahap 1 = infrastruktur (token, font, navbar, footer, bentuk umum) lalu poles per halaman bila perlu.
5. **Footer:** footer lama dipertahankan (isinya membawa tautan internal untuk SEO) dan hanya diganti warna/hurufnya lewat token.

**Peringatan:** mendorong ke `master` membuat SELURUH situs live berubah (termasuk halaman tujuan iklan). Untuk melihat dulu: push ke branch terpisah (`git push origin master:nama-branch`) dan buka link preview Vercel.

### Status: tahap 1 SELESAI, 27 Oktober 2026 (belum di-commit)

**Yang dibuat**
- `app/skin-bluuu.css` (baru, diimpor di `app/layout.tsx`): token bluuu + peta ke token lama, navbar, footer, dan tambalan seluruh situs. **Seluruh gayanya hanya aktif bila `<html data-skin="bluuu">`.**
- `lib/skin.ts` (sakelar `SKIN_ON`; `NEXT_PUBLIC_SKIN=classic` mematikannya), `lib/skin-font.ts` (Urbanist; dipindah dari folder preview).
- `app/layout.tsx`: memasang `data-skin`, font, dan tema bawaan **terang** (gelap bila `classic`).
- `components/Nav.tsx`: navbar preview (Experiences, Yacht Charter, Blogs, Tickets, tombol tema; tanpa Fleet/Whale/FAQ) kini bawaan di semua halaman. Tombol enquiry di menu HP menggulir ke form bila halaman punya form; kalau tidak (semua halaman selain beranda dan preview) menuju form di beranda seperti sebelumnya.
- `app/homepage-preview/*`: `theme.css` dan `fonts.ts` dihapus (pindah ke file global); halaman memastikan `data-skin` menyala sendiri.

**Tambalan seluruh situs (di `skin-bluuu.css`)**: judul 600, eyebrow tanpa garis, tombol `.btn` berbentuk pil, footer selalu navy gelap, emas yang tertulis mati (hex/rgba/inline) dipetakan ke biru, emas di atas foto menjadi biru muda, foto/kartu/wadah foto/galeri bersudut membulat (12/16/24px), pita statistik dan chip emas menjadi biru dengan teks putih, teks krem redup di mode gelap dinaikkan.

**Terverifikasi**
- `tsc --noEmit` bersih; `npm run build` lolos (tema aktif). Build `NEXT_PUBLIC_SKIN=classic` juga lolos dan menghasilkan HTML tanpa `data-skin` dengan tema bawaan gelap. Dengan `data-skin` dicopot, beranda kembali memakai Cormorant dan emas `#c9a84c`.
- Semua 21 halaman: HTTP 200, memuat tema, tepat satu `<h1>` (SEO tidak berubah).
- HP 390px: tidak ada scroll horizontal di 10 halaman yang diuji (beranda, charter, whale, kapal, tickets, berita, about, heli, NYE, menu).
- Audit kontras otomatis (teks di luar foto, terang + gelap) pada 17 halaman: 0 gagal di semua halaman kecuali 2 elemen (jam matahari terbenam 3.1:1 di pita info beranda mode terang; penghitung halaman flipbook menu 2.5:1 mode gelap, perbaikan diterapkan setelah audit terakhir dan belum diukur ulang).
- Dilihat langsung (tampilan 3 kolom diperkecil) pada beranda, charter privat, whale, sunset, kapal Sun Goddess, About, kampanye heli.

**Keterbatasan yang diketahui**
- Widget pemesanan **Rezdy** (iframe pihak ketiga) memakai warnanya sendiri; tidak bisa diubah dari sisi kita.
- Isi dan susunan section halaman lain **tidak** diubah (hanya tema); desain ulang tata letak seperti `/homepage-preview` hanya ada di preview.
- Ratusan gaya dibuat lewat pola (atribut inline), bukan satu per satu per file: bisa tersisa elemen kecil yang masih bernuansa lama pada bagian halaman yang tidak sempat dilihat satu per satu (daftar: Riverfire, Valentine's, NYE, menu, industry, dining; hanya diaudit kontras, belum dilihat visual).
- Menu HP masih menampilkan nomor lama +61 477 667 644.
- Mendorong ke `master` membuat seluruh situs live berubah; untuk mencoba dulu push ke branch terpisah.

## Rencana: rekonstruksi layout SELURUH situs mengikuti homepage-preview, 27 Oktober 2026

**Status: MENUNGGU PERSETUJUAN. Belum ada kode yang ditulis.**

**Permintaan (pemilik):** (1) anggap `/homepage-preview` sebagai homepage utama; (2) semua halaman memakai layout dan gaya yang sama, bukan hanya warna/font; (3) footer sama seperti preview; (4) hapus mode terang/gelap; (5) rapikan UI/UX: bagian yang mepet garis, ruang tidak jelas, dan sebagainya.

**Penilaian jujur atas tahap 1:** tahap 1 hanya memindahkan *tema* (token, font, warna, sudut). Struktur section tiap halaman tetap susunan lama (kolom + sidebar akordeon + garis tipis berhimpit), sehingga hasilnya terlihat "cuma ganti CSS". Itu kekurangan, bukan keputusan. Tahap 2 ini merombak *susunan*.

### Prinsip desain (dari preview)
1. **Satu tema**: putih dan navy `#0D1F3C` bergantian (zig-zag), tidak ada mode gelap/terang. Tombol tema dihapus dari navbar.
2. **Ritme section tetap**: tiap section punya padding 112px (80px di HP), kolom isi maksimal 1120px, judul tengah (eyebrow, judul 40px dengan kata aksen biru miring, subjudul). **Tidak ada garis pemisah yang menempel ke tepi**; pemisahan dilakukan oleh pergantian warna latar dan ruang.
3. **Zig-zag otomatis**: pembungkus halaman memberi latar putih/navy bergantian pada section-section anaknya, jadi dua section bersebelahan tidak pernah sewarna dan susunan tidak bisa "lupa" selang-seling.
4. **Kartu** membulat (12/16/24px), tombol pil, foto membulat, galeri mosaik, FAQ akordeon di kiri + form enquiry di kanan.
5. **Hero** foto penuh, judul besar 600 dengan kata aksen biru muda, tombol Enquiry + Call, deret fakta/rating.
6. **Footer** sama dengan preview (navy gelap, kolom, tulisan raksasa samar), **ditambah semua tautan footer lama** (halaman SEO: Riverfire, Valentine's, NYE, Wedding, Corporate, Catering, About, News, kapal) supaya tautan internal tidak hilang.

### Cara kerja teknis
- **Kit komponen baru** di `components/site/` (subfolder, bukan folder top-level): `Section` (varian putih/navy, padding, kontainer), `ZigZag` (pembungkus selang-seling), `SectionHead`, `PageHero`, `FeatureGrid`, `PhotoCard`, `SplitSection` (teks + foto/aside), `Gallery`, `Reviews`, `FaqEnquiry`, `CtaBand`, `SiteFooter`. Dipindah dari komponen `app/homepage-preview/*` yang sudah teruji, bukan ditulis ulang dari nol.
- **Halaman dipetakan ke kit itu per template** (isi teks, harga, foto, dan tautan **dipertahankan**; yang berubah adalah susunan):
  - **Cruise (8 halaman)**: Hero + fakta → Overview + Included (kartu) → Galeri → Itinerary/detail (split) → Booking (widget Rezdy dalam kartu putih) → Ulasan → FAQ + enquiry. Dikerjakan lewat `CruiseSections.tsx` (dipakai bersama) lalu bagian khusus tiap halaman.
  - **Charter (4)**: Hero → Overview (split) → Paket (3 kartu) → Kapal (2 kartu foto) → Inklusi/Extras → Destinasi → Galeri → FAQ + enquiry. Lewat `CharterSections.tsx`.
  - **Kapal (2)**: Hero → pita spesifikasi → Overview → Galeri → Tabel spesifikasi + fitur → FAQ → tautan silang.
  - **About, Tickets, News (daftar + artikel), Industry Partnership, Menu, Kampanye Heli**: masing-masing dipetakan ke kit yang sama.
- **Satu tema**: `ThemeProvider` menjadi konstan, tombol tema dan `themeScript` dihapus, `<html data-theme>` tetap satu nilai; seluruh aturan khusus gelap/terang dan token ganda di `skin-bluuu.css` dihapus. 149 aturan `[data-theme='light']` di `globals.css` dibersihkan **di akhir** setelah halaman terakhir pindah (supaya tidak merusak halaman yang belum dirombak).
- **Beranda `/`** = susunan preview. `/homepage-preview` dialihkan ke `/` (307). Metadata, canonical, JSON-LD FAQ, dan tag Google Ads beranda lama dipindahkan. Komponen beranda lama dibiarkan di repo (tidak terpakai) sampai pemilik setuju menghapus.
- **Sakelar `NEXT_PUBLIC_SKIN=classic`** tetap ada sampai semua halaman selesai, lalu dihapus bersama kode lamanya.

### Urutan kerja (dengan titik periksa)
| Tahap | Isi | Titik periksa |
|---|---|---|
| A | Kit komponen, satu tema, footer baru, beranda = preview | lihat beranda + satu halaman contoh |
| B | Charter (4) | halaman iklan utama, dicek dulu |
| C | Cruise (8) | |
| D | Kapal (2), About, Tickets | |
| E | News + artikel, Industry, Menu, Kampanye Heli | |
| F | Pembersihan CSS mati, audit kontras, uji HP, build, tautan | laporan akhir |
Tiap tahap diverifikasi di browser (terang-saja kini): tata letak desktop + HP 390px, kontras otomatis, tidak ada scroll horizontal, tautan, satu H1.

### Risiko dan catatan
1. **SEO beranda.** Beranda preview punya lebih sedikit teks dan tautan internal daripada beranda lama (tidak ada section Whale, Charters, Destinations, About). Mitigasi bawaan: footer baru memuat semua tautan lama. Teks hero preview ("Discover the Gold Coast") berbeda dari H1 yang baru diatur tim SEO ("Luxury on the water, unforgettable."). **Pertanyaan 1** di bawah.
2. **Halaman tujuan iklan** (charter, whale, sunset) ikut berubah total. Saran: dorong ke branch dulu, lihat link preview Vercel, baru ke `master`, lalu pantau konversi.
3. **Ukuran:** ±17.000 baris kode halaman. Dikerjakan bertahap seperti di atas; hasil tiap tahap bisa dilihat sebelum lanjut.
4. **Pihak ketiga** (widget Rezdy, peta, Kai) tidak bisa diubah gayanya.
5. **Hapus mode gelap/terang** menghilangkan pilihan itu untuk semua pengunjung. Ini keputusan pemilik; tidak bisa dibalik tanpa memulihkan kode.

### Pertanyaan (jawaban bawaan saya bila tidak dijawab)
1. **Teks hero beranda untuk SEO:** pakai persis preview ("Discover the Gold Coast"), atau gabungkan: judul preview + eyebrow dari tim SEO ("Superyacht Charters · Gold Coast & Brisbane")? *Bawaan: gabungkan.*
2. **Section tambahan di beranda** untuk menjaga tautan ke charter privat/korporat/wedding/catering (4 kartu kecil setelah "cruise type"), atau persis preview? *Bawaan: persis preview, kekurangan tautan ditutup footer.*
3. **Urutan:** mulai dari charter (halaman iklan)? *Bawaan: ya (A lalu B).*
4. **Komponen beranda lama** dibiarkan sampai akhir lalu ditanyakan sebelum dihapus? *Bawaan: ya.*

### Selesai jika
- `tsc --noEmit` bersih, `npm run build` lolos, ke-21 halaman 200 dengan satu H1.
- Tidak ada tombol tema, tidak ada kode `data-theme`/`useTheme` yang tersisa.
- Setiap halaman memakai kit yang sama: zig-zag putih/navy, tanpa garis yang menempel ke tepi, footer sama dengan beranda.
- Audit kontras otomatis 0 gagal; HP 390px tanpa scroll horizontal; widget Rezdy, form, Kai, tracking telepon/email, JSON-LD masih berfungsi.

## Status: rekonstruksi layout seluruh situs, tahap A-E, 27 Oktober 2026 (belum di-commit)

Keputusan pemilik: hero beranda persis preview; beranda persis preview; mulai dari charter; komponen beranda lama dibiarkan.

**Yang dikerjakan**
- **Satu tema.** Tombol tema (navbar dan admin), `themeScript`, dan sakelar `NEXT_PUBLIC_SKIN` dihapus. `<html data-skin="bluuu" data-theme="light">` tetap. Seluruh blok `[data-theme='dark']` di `skin-bluuu.css` dihapus. `ThemeProvider` menjadi pembungkus konstan (masih dipanggil oleh komponen beranda lama yang tidak terpakai).
- **Kit komponen** `components/site/`: `SiteShell` (navbar + isi + footer), `PageHero`, `HeroActions`, `Section`, `SectionHead`, `FaqEnquiry` (FAQ kiri + form kanan, id `inquiry`), `EnquiryForm`, `PhotoCardGrid`, `GalleryStrip` (galeri geser + tampilan penuh), `SiteFooter`, `CharterTemplate`, `site.css` (kelas `st-*`), `home/*` (section beranda). Zig-zag otomatis lewat `<div className="st-zigzag">` (putih/navy bergantian menurut urutan).
- **Beranda `/`** = susunan preview. `/homepage-preview` dialihkan ke `/` (307). Kai tetap tersembunyi di beranda (daftar `HIDE_KAI_ON = ['/']` di `KaiWidget.tsx`).
- **Footer baru** di semua halaman: gaya preview + semua tautan footer lama (cruise, charter, kapal, About, News, Enquiry). Tautan "Privacy / Terms / Cookies" lama tidak punya tujuan (tidak ada halamannya) sehingga tidak dibawa.
- **Charter (privat, korporat, wedding):** `CharterTemplate`: hero, overview + kartu samping lengket, galeri, paket, kartu detail (menggantikan akordeon), kartu kapal, ajakan ketersediaan, FAQ + form. Teks asli dipertahankan (dibungkus `.st-prose`). **Catering/Menu:** hero, flipbook menu dalam kartu, ajakan, form.
- **Cruise (8 halaman):** hero kit dengan chip fakta (lewat `CruiseHero` yang kini membungkus `PageHero`; NYE, Riverfire, Valentine's memakai `PageHero` langsung); bagian tengah memakai ritme kit (`st-legacy`: zig-zag, padding seragam, tanpa garis di tepi); widget Rezdy tetap; form enquiry di akhir.
- **Kapal (2), About, News (daftar + artikel), Tickets, Industry, Kampanye Heli:** bingkai baru (navbar, footer), hero kit di semua kecuali Artikel (hero artikelnya sendiri) dan Kampanye Heli (hero video sendiri, dipertahankan); Tickets ditulis ulang; FAQ kapal dipindah ke bagian FAQ + form.

**Terverifikasi**
- `tsc --noEmit` bersih; `npm run build` lolos (75 halaman).
- 20 halaman publik: HTTP 200, satu `<h1>`, footer baru. Audit kontras (di luar teks di atas foto dan navbar): 0 gagal di semua halaman kecuali statistik hero About (false positive, di atas foto) dan tautan "Buy Tickets" di halaman lunch (diperbaiki, belum diukur ulang).
- HP 390px: tanpa scroll horizontal di 10 halaman (beranda, charter, whale, kapal, tickets, berita, about, menu, NYE, heli); beranda dan charter dilihat visual.
- Beranda, charter, whale, NYE, Sun Goddess, menu, dan kampanye heli dilihat langsung.

**Keterbatasan jujur**
1. **Bagian tengah halaman cruise, kapal, About, News, Industry, dan Heli belum disusun ulang kartu demi kartu.** Mereka memakai ritme dan hero kit, tetapi isi bagian bespoke (grid statistik, banner, kartu upgrade, dll.) masih rancangan lama yang sudah berwarna dan bersudut baru. Menyusun ulang seluruhnya (±8.000 baris) adalah pekerjaan lanjutan; urutan prioritas yang disarankan: Whale, Sunset, kapal, About.
2. **Aturan CSS lama `[data-theme='light']` (149 aturan di `globals.css`) masih ada** dan kini menjadi tema tunggal; bagian bespoke bergantung padanya, jadi belum dihapus. Dihapus setelah bagian bespoke selesai disusun ulang.
3. **Nomor telepon** di kit dan footer: +61 474 735 395 (sesuai permintaan awal). Nomor lama +61 477 667 644 masih dipakai tag penggantian nomor Google Ads (`GoogleAdsTag`), jadi pelacakan panggilan dari iklan tidak aktif sampai pemilik memutuskan nomor mana yang dipakai.
4. **Kai** tersembunyi di beranda (sesuai permintaan sebelumnya di preview).
5. **SEO beranda:** beranda baru memuat lebih sedikit teks dan tautan internal daripada beranda lama (keputusan pemilik: persis preview); footer baru menutup tautan internal.
6. Komponen beranda lama (`Hero`, `StatsBar`, `Cruises`, dll.) dan komponen charter/cruise lama yang tidak terpakai dibiarkan di repo.
7. Mendorong ke `master` membuat seluruh situs live berubah; untuk melihat dulu, push ke branch terpisah.

## Perbaikan setelah tinjauan visual pemilik, 27 Oktober 2026 (malam)

Pemilik menemukan 8 cacat yang lolos dari pengujian sebelumnya. Penyebab dan perbaikannya:

| Cacat | Penyebab | Perbaikan |
|---|---|---|
| Judul hero menabrak tombol (NYE, Wedding) | tombol langsung menempel di bawah judul/teks, tanpa jarak | `.st-hero__actions { margin-top: 36px }` |
| Pita ulasan/jadwal sesi di halaman cruise setebal satu section | normalisasi `st-legacy` memaksa padding 96px pada setiap blok, termasuk pita 2 baris | hanya `<section>` mendapat padding besar; pita ditandai `st-compact` (strip tipis 28px, abu muda, di luar selang-seling) |
| Teks form tidak terlihat di pita navy | aturan placeholder lama di `globals.css` mewarnai placeholder navy | `::placeholder` dipaksa memakai token teks pita |
| Kartu detail charter tidak simetris, satu kartu sendirian | grid 3 kolom dengan lebar tetap dan tinggi mengikuti isi | grid 6 kolom; lebar dihitung (4+2, lalu 2+2+2; sisa 1 jadi 6, sisa 2 jadi 3+3); tinggi satu baris disamakan; kartu penuh memakai teks 2 kolom |
| Tombol menabrak deskripsi (Wedding) | sama dengan jarak hero di atas | sama |
| Kartu berita menjadi lonjong + teks tak terlihat | aturan "tombol navy" yang saya tambahkan terlalu luas dan mengenai kartu | dibatasi pada tombol `inline-flex` saja |
| Tombol/kartu masih kotak | puluhan komponen lama menggambar kotak sendiri | tombol CTA inline: huruf biasa, 15px, sudut 12px; **`components/site/RoundBoxes.tsx`**: setelah halaman tampil, setiap kotak kartu/foto yang masih bersudut tajam dibulatkan (24px foto, 16px lainnya; sel dalam grid yang sudah membulat dan band penuh dilewati) |
| Tombol "Buy Tickets" putih di atas putih (lunch) | tombol berlatar `--navy` yang kini putih | tombol `inline-flex` berlatar `--navy` diberi navy asli |

**Kenapa pengujian sebelumnya melewatkan semua ini:** audit kontras lama melewati teks yang elemennya punya anak `absolute` (dianggap "di atas foto"), dan tidak ada pemeriksaan tabrakan, tinggi kartu, atau sudut. Foto ringkas 3 kolom terlalu kecil untuk memperlihatkan tabrakan.

**Pemeriksa baru** (dijalankan di browser pada semua 20 halaman; kini 0 temuan di semua kecuali kampanye heli yang temuannya diselesaikan terpisah):
1. **Tabrakan**: dua teks/tombol yang saling menimpa (akordeon tertutup dikecualikan).
2. **Baris kartu tak sama tinggi** di dalam satu grid/flex.
3. **Kotak bersudut tajam** (kartu, panel, foto berukuran 120px ke atas, bukan band penuh dan bukan sel grid yang sudah membulat).
4. **Teks sulit dibaca**, memakai latar yang benar-benar ada di bawah titik teks (`elementsFromPoint`), bukan tebakan dari nama kelas; teks di atas foto dilewati.

Tambahan: peluncur Kai tidak lagi menimpa bar pemesanan lengket halaman kampanye heli (`body:has(.skysea-stickybar) .kai-launcher`); pita statistik biru di About memakai teks putih penuh.

Terverifikasi: `tsc --noEmit` bersih; `npm run build` lolos (75 halaman); halaman yang dikeluhkan dilihat langsung dalam ukuran asli (NYE, Wedding, Charter privat, Charter korporat, Whale, Sunset, News, Heli).

## Perbaikan tahap berikutnya (4 permintaan pemilik)

| Permintaan | Perbaikan |
|---|---|
| Tombol Enquiry lebih pendek dari Call di hero | `.st-hero__actions` kini grid kolom sama lebar (desktop) dan tumpuk selebar sama (mobile, maks 320px) di semua halaman |
| Tombol "Booking Enquiry" harus rata tengah | `.st-cta .st-prose` rata tengah |
| NYE dan halaman acara: 2 section untuk info sedikit | Kotak CTA dan section `#book` di NYE, Riverfire, Valentines dihapus dan digabung ke formulir di samping FAQ (prop baru `formLead` di `FaqEnquiry`). Riverfire menyisakan satu band ringkas "About the event". NYE kini 3 section (detail, itinerary, formulir) |
| Widget Ask Kai muncul di halaman lain | `HIDE_KAI_ON = ['*']` di `components/kai/KaiWidget.tsx` menyembunyikan Kai di semua halaman. Untuk memunculkan lagi: kosongkan daftar itu atau isi daftar halaman |

Tambahan: judul hero Riverfire terpotong di HP (teks `nowrap` pada `<em>`) sudah diperbaiki dengan `text-wrap: balance`.

Terverifikasi: pemeriksa teks terpotong di lebar 393px (setelah di-scroll agar animasi selesai) bersih di 20 halaman; `tsc --noEmit` bersih; `npm run build` lolos.

---

## Video hero homepage dari bunny.net — 27 Oktober 2026 (MENUNGGU PERSETUJUAN)

### Apa ini
Hero homepage memutar video loop (tanpa suara) dari bunny.net. Foto hero (`/new-hero-img.jpg`) tetap jadi poster dan cadangan: selama video belum siap, gagal dimuat, atau pengunjung memilih "kurangi animasi", yang tampil foto seperti sekarang.

### Kondisi sekarang (sudah dicek di kode)
`components/site/PageHero.tsx` sudah punya `<video>` dan konstanta `HERO_VIDEO_URL = ''`. Dua kekurangan:
1. Kalau konstanta itu diisi, **semua halaman** yang memakai `PageHero` (cruise, charter, kapal, dll.) ikut memutar video yang sama. Yang diinginkan hanya homepage.
2. Pengunjung dengan setelan "reduce motion" tetap akan melihat video berputar.

### Perubahan (3 file kecil, tanpa folder baru)
| File | Perubahan |
|------|-----------|
| `components/site/PageHero.tsx` | Default `videoUrl` jadi kosong (hapus `HERO_VIDEO_URL`), supaya halaman lain tetap foto. |
| `app/page.tsx` | Homepage mengirim `videoUrl={process.env.NEXT_PUBLIC_HERO_VIDEO_URL}`. Env kosong = foto saja. |
| `components/site/site.css` | Di blok `prefers-reduced-motion`, sembunyikan `<video>` hero. |
| `.env.local` (+ Vercel) | Satu key baru `NEXT_PUBLIC_HERO_VIDEO_URL` berisi URL MP4 dari bunny. Ini bukan rahasia (URL video publik), jadi aman ber-prefix `NEXT_PUBLIC_`. |

Ganti video nanti = ganti satu nilai env, tanpa ubah kode.

### Layanan pihak ketiga
bunny.net Storage + CDN (Pull Zone). Tidak ada tabel Supabase baru. `next.config.ts` tidak perlu diubah (tag `<video>` tidak lewat `next/image`).

### Spesifikasi file video (disarankan)
MP4 H.264, 1920 px lebar, 10–20 detik loop, **tanpa audio**, `faststart`, target ≤ 8 MB.

### Selesai kalau
- `npm run build` lolos tanpa error TypeScript.
- Env kosong: homepage tampil foto seperti sekarang, halaman lain tidak berubah.
- Env berisi URL bunny: homepage memutar video di belakang teks hero, halaman lain tetap foto.
- "Reduce motion" aktif: hanya foto.
- Tidak ada error console.

### Disetujui 27 Oktober 2026 — dengan satu perubahan
Pemilik situs menyetujui rencana di atas, dengan tambahan: **foto hero lama (`/new-hero-img.jpg`) tidak dipakai lagi di homepage.** Cadangan sebelum video termuat (dan untuk pengunjung "reduce motion" atau yang video-nya gagal) adalah **thumbnail dari video itu sendiri**.
- File baru `public/hero-poster.jpg` = frame pertama `boattime-hero.mp4` (1920 px). Frame pertama dipilih supaya saat video mulai main tidak ada lompatan gambar.
- `app/page.tsx` memakai `/hero-poster.jpg` sebagai `image`, dan `imageAlt` diganti supaya menjelaskan isi frame itu (foto udara dek kapal), bukan paus.
- Alamat video: `https://boattime-assets.b-cdn.net/boattime-hero.mp4` (sudah dicek: HTTP 200, `video/mp4`, 9.088.954 byte).

### Bug ditemukan saat uji lokal — video berjalan tapi tidak terlihat (27 Oktober 2026)
`<video>` terputar (waktu putar maju, `paused: false`), tetapi layar tetap menampilkan thumbnail. Penyebab: `next/image` dengan `fill` bersifat `position: absolute`, sedangkan `<video>` tidak diberi `position`, sehingga elemen absolut selalu dilukis di atas elemen statis dan thumbnail menutupi video. Perbaikan: `.st-hero__bg video { position: absolute; inset: 0; }` di `components/site/site.css`. Terverifikasi di Chrome: lapisan paling atas kini `VIDEO`, dan adegan berganti saat video berjalan.

---

## Perbaikan — deploy Vercel gagal karena font Urbanist (27 Oktober 2026, DIBATALKAN)

> Pemilik situs me-redeploy dan deploy berhasil tanpa perubahan kode (gagal-sesekali dari sisi Vercel). Rencana di bawah tidak dikerjakan.

### Apa yang terjadi
Commit `14faf5c` ("redesign updates") di-push, tetapi build di Vercel gagal (`dpl_6g2ipMPJKk2b6PKH9r3PZadrn9SM`). Log Vercel (Next.js 16.2.4, Turbopack):

```
Module not found: Can't resolve '@vercel/turbopack-next/internal/font/google/font'
next/font/google queries have exactly one entry
Import trace: urbanist_92dba360.module.css → ./app/layout.tsx
```

Hanya font **Urbanist** (dipakai skin bluuu lewat `lib/skin-font.ts`) yang gagal; Cormorant dan Montserrat di `app/layout.tsx` baik-baik saja. Ini pertama kalinya Urbanist sampai ke Vercel.

### Yang sudah dicek
- `npm run build` di laptop lolos, termasuk build bersih (`.next` dihapus) dan dengan `VERCEL=1 CI=1`. Jadi bukan salah ketikan kode; masalahnya ada di cara Vercel mengambil font Google saat build.
- Semua perubahan sudah ter-commit (`git status` bersih), tidak ada file yang tertinggal.
- Deploy produksi sebelumnya tetap melayani situs; build yang gagal tidak menggantikannya.

### Perbaikan yang diusulkan
Jangan ambil Urbanist dari Google saat build. Simpan file fontnya di repo dan muat dengan `next/font/local`:
| File | Perubahan |
|------|-----------|
| `lib/fonts/Urbanist-400.woff2`, `Urbanist-600.woff2` | **baru** — subset latin, diunduh dari Google Fonts (lisensi SIL OFL, boleh dipakai dan disimpan di repo) |
| `lib/skin-font.ts` | Ganti `next/font/google` jadi `next/font/local`, variabel CSS tetap `--font-bluuu` |

Tidak ada perubahan CSS atau tampilan. Subfolder `lib/fonts/` ada di dalam folder `lib` yang sudah ada (bukan folder tingkat atas baru). Komentar di `skin-font.ts` sudah menyebut `next/font/local` sebagai jalur ke font berlisensi nanti, jadi arah ini sesuai rencana.

### Selesai kalau
- `npm run build` lolos (build bersih).
- Font bluuu tampil sama seperti sebelumnya di browser.
- Push ulang → deploy Vercel berstatus Ready.


---

## Rapikan hero & menu mobile — 27 Oktober 2026

Permintaan pemilik situs (dari screenshot iPhone 16, 393 px):
1. **Tombol hero di HP:** Enquiry dan Call tidak lagi selebar layar; keduanya selebar tombol terpanjang (Call). `components/site/site.css`: `.st-hero__actions` di `max-width: 720px` dari `width: min(100%, 320px)` jadi `width: max-content; max-width: 100%`.
2. **Tombol menu hamburger:** "Reserve a Cruise" dan "Custom Enquiry" masih bersudut tajam. `app/skin-bluuu.css`: `.mobile-drawer__cta` diberi `border-radius: var(--bl-radius-pill)` (sama dengan tombol lain di skin bluuu).
3. **Angka "05" di samping "Blogs":** sisa penomoran menu lama (5 item). Menu kini 3 item sehingga angkanya tak bermakna. `components/Nav.tsx`: atribut `data-num="05"` dihapus.

---

## Kembalikan titik keberangkatan ke Sea World Drive — 24 November 2026

**Status: SELESAI di kode (24 Nov 2026). Nama final dari pemilik situs: "Marina Mirage Seaworld Drive, Main Beach, Gold Coast". Foto meeting point dihapus sampai ada foto baru. Artikel: `content/articles/_revert-departure-to-marina-mirage.sql` (jalankan di Supabase) — artikel "Getting to Marine Stadium Jetty" dijadikan draft.**

Pemilik situs meminta titik keberangkatan "Marine Stadium Jetty & Pontoon, Main Beach" dikembalikan ke lokasi awal. Lokasi awal diambil dari commit `6c7c067 fix address` (22 Sep 2026):

| | Sekarang | Dikembalikan ke |
|---|---|---|
| Nama | Marine Stadium Jetty & Pontoon (· Doug Jennings Park), Main Beach | Sea World Drive, Main Beach, Gold Coast |
| Link Google Maps | https://maps.app.goo.gl/ef21zFGntpZDjmB17 | https://maps.app.goo.gl/YfFtWCqNqBe8wKYv9 |
| Pin peta (embed + schema geo) | -27.9407977, 153.4237125 | -27.9695146, 153.4236605 |

**Yang diubah (kode):** semua teks, metadata, FAQ, JSON-LD (`lib/schema.ts`), email template (`app/api/inquiry`, `app/api/partnership`), `public/llms.txt`, footer, nav, peta & link di `components/site/DepartureLocation.tsx` dan `components/CruisePageWhale.tsx`. Sebutan "Doug Jennings Park" ikut dihapus karena itu bagian dari lokasi Marine Stadium.

**Artikel blog:** isinya tinggal di Supabase, bukan di kode. Perubahan file di `content/articles/` tidak mengubah situs live; perlu SQL yang dijalankan pemilik situs.

**Tidak disentuh:** `CampaignSkyToSea.tsx` (alamat 74 Seaworld Drive itu milik helikopter, bukan kapal).

**Selesai bila:** nol sisa "Marine Stadium", "Doug Jennings" dan pin/link lama di kode; `npm run build` lolos; halaman cruise menampilkan pin Sea World Drive.

---

## Tampilkan lagi link Buffet Dinner & Lunch Cruise di menu, Desember 2026 — 30 November 2026

**Status: DISETUJUI pemilik situs (30 Nov 2026), tanpa saklar baru. Dimatikan lagi manual atas permintaan pemilik pada 20 Desember 2026.**

Sejak PR #46, halaman `/buffet-dinner-and-lunch-cruise` menjual dinner Sabtu 12 dan Sabtu 19 Desember 2026 (lunch tetap "Currently unavailable"). Link ke halaman itu masih disembunyikan oleh `DINING_CRUISES_AVAILABLE = false`. Pemilik situs ingin link halaman buffet saja muncul lagi; dua halaman Chef's Table tetap tersembunyi.

**Yang diubah:**
1. `lib/products.ts`: tanda `dining: true` dihapus dari produk `buffet-dinner-lunch`, jadi produk itu tidak lagi ikut disembunyikan. Produk itu juga dipindah dari daftar charter ke daftar **Experiences** (koreksi pemilik situs: buffet dijual per tiket lewat widget Rezdy; Yacht Charter khusus pesanan custom). Link muncul di dropdown "Experiences" di menu atas, hasil pencarian di hero, pilihan "Related products" di admin, dan sidebar artikel.
2. `components/YachtPageMermaidSpirit.tsx`: kartu "Dining Cruises" (menuju halaman buffet) selalu tampil.

**Tidak diubah:** dua halaman Chef's Table, footer (memang tidak punya link buffet), `DINING_CRUISES_AVAILABLE`, isi halaman buffet dari #46.

**Mematikan lagi (20 Des):** kembalikan `dining: true` pada `buffet-dinner-lunch` dan syarat `DINING_CRUISES_AVAILABLE` pada kartu "Dining Cruises".

**Selesai bila:** `npm run build` lolos; di dev server link "Buffet Dinner & Lunch Cruise" muncul di dropdown Experiences dan di halaman Mermaid Spirit, link Chef's Table tetap tidak muncul, tidak ada error di console.

---

## Halaman Gift Cards (Natal + school holidays) — 22 Desember 2026

**Status: SELESAI di kode (22 Des 2026), belum di-push. Disetujui pemilik situs dengan embed Rezdy dan 3 poster kampanye.**

**Permintaan (Tony, 22 Des):** link langsung ke gift certificates di website, tersambung ke Rezdy, untuk post Natal (whale / sunset), email Instantly, dan iklan school holidays.

**Yang dibuat:**
- Halaman `/gift-cards` (`app/gift-cards/page.tsx` + `components/GiftCardsPage.tsx`): hero (Sunset dari $79, Whale dari $69, dikirim via email, link kecil ke `/tickets`), lalu switcher Sunset / Whale (`components/GiftCardSwitcher.tsx`, satu kartu tampil sekaligus supaya pengunjung tahu ada dua pilihan), masing-masing berisi poster kampanye di samping widget gift card Rezdy:
  - Sunset: `rezdy.com/472943/gift-card-luxury-broadwater-sunset-cruise`
  - Whale: `rezdy.com/502938/gift-card-luxury-whale-watching`
- FAQ singkat (cara pengiriman, cara memilih tanggal, jadwal sunset, musim whale Mei – November) + form enquiry standar.
- Link pendek `/gift` → `/gift-cards` (redirect sementara, `next.config.ts`).
- Bagian pembuka di bawah hero: dua poster hook kampanye ("Still haven't got them a gift?" dan "Christmas Gift Card"), bisa diklik ke switcher. Hook dan switcher satu bagian putih tanpa jeda; seluruh halaman terang (tanpa zigzag navy). Poster di `public/gift-cards/`; "Christmas Gift Card" juga jadi gambar preview saat link dibagikan (OG image).
- Masuk `app/sitemap.ts`. CSS: `.gc-pair` / `.gc-poster` di `components/site/site.css`.

**Tidak dibuat:** kotak promo di halaman Whale/Sunset, link di menu atas, widget katalog tiket di halaman ini (cukup link ke `/tickets`), masa berlaku voucher (belum dikonfirmasi).

**Setelah Natal:** ganti teks hero (eyebrow "Christmas gift cards") untuk kampanye school holidays.
