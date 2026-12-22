'use client';

import { useState } from 'react';
import Image from 'next/image';
import Link from 'next/link';

const GIFT_CARDS = [
  {
    id: 'sunset',
    label: 'Sunset Cruise',
    title: (
      <>
        Give them a <em>sunset</em>
      </>
    ),
    sub: 'Two and a half hours on the Broadwater aboard Sun Goddess, our 34 metre superyacht. They pick the evening.',
    price: 'From $79',
    image: '/gift-cards/sunset-cruise-gift-card.jpg',
    imageAlt: 'Sun Goddess cruising into the sunset, Sunset Cruise gift card from $79',
    widget: 'https://boattimeyachtcharters.rezdy.com/472943/gift-card-luxury-broadwater-sunset-cruise?iframe=true',
    more: { label: 'About the Sunset Cruise', href: '/luxury-broadwater-cruise' },
  },
  {
    id: 'whale',
    label: 'Whale Watching',
    title: (
      <>
        Give them <em>whale season</em>
      </>
    ),
    sub: 'Humpbacks off the Gold Coast from May to November. A gift to look forward to, booked for the day they choose.',
    price: 'From $69',
    image: '/gift-cards/whale-watching-gift-card.jpg',
    imageAlt: 'Humpback whale surfacing beside a Boattime yacht, Whale Watching gift card from $69',
    widget: 'https://boattimeyachtcharters.rezdy.com/502938/gift-card-luxury-whale-watching?iframe=true',
    more: { label: 'About Whale Watching', href: '/cruise-tickets-luxury-whale-watching' },
  },
];

/** Sunset / Whale toggle: one gift card at a time, so neither is missed below the fold. */
export default function GiftCardSwitcher() {
  const [activeId, setActiveId] = useState(GIFT_CARDS[0].id);
  const g = GIFT_CARDS.find((c) => c.id === activeId) ?? GIFT_CARDS[0];

  return (
    <>
      <div className="gc-switch" aria-label="Choose a gift card">
        {GIFT_CARDS.map((c) => (
          <button
            key={c.id}
            type="button"
            aria-pressed={c.id === activeId}
            onClick={() => setActiveId(c.id)}
          >
            {c.label}
            <small>{c.price}</small>
          </button>
        ))}
      </div>

      <div className="gc-pair">
        <div className="gc-poster">
          <Image key={g.id} src={g.image} alt={g.imageAlt} width={1080} height={1350} sizes="(max-width: 1024px) 100vw, 400px" />
          <p className="gc-poster__meta">
            <strong>{g.price}</strong>
            <Link href={g.more.href}>{g.more.label}</Link>
          </p>
        </div>
        <div>
          <h3 className="gc-title">{g.title}</h3>
          <p className="gc-sub">{g.sub}</p>
          <div className="st-widget">
            {/* keyed so switching loads the other Rezdy product */}
            <iframe
              key={g.id}
              width="100%"
              height="1000px"
              frameBorder="0"
              className="rezdy"
              title={`${g.label} gift card`}
              src={g.widget}
              style={{ display: 'block' }}
            />
          </div>
        </div>
      </div>
    </>
  );
}
