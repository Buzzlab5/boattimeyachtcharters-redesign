import Image from 'next/image';
import Link from 'next/link';
import Script from 'next/script';
import SiteShell from './site/SiteShell';
import PageHero from './site/PageHero';
import Section from './site/Section';
import SectionHead from './site/SectionHead';
import FaqEnquiry, { type FaqItem } from './site/FaqEnquiry';
import GiftCardSwitcher from './GiftCardSwitcher';

const FAQS: FaqItem[] = [
  {
    q: 'How does the gift card arrive?',
    a: 'By email, straight after you pay. Forward it, print it or tuck it in a card. No wrapping, no shipping.',
  },
  {
    q: 'How do they choose a date?',
    a: 'They book online and enter the gift card code at checkout, on any sailing that still has seats.',
  },
  {
    q: 'When does the Sunset Cruise sail?',
    a: 'Saturdays and Sundays, departing 5:00 PM from Marina Mirage Seaworld Drive, Main Beach.',
  },
  {
    q: 'When can the Whale Watching gift card be used?',
    a: 'During whale season, May to November. A card given at Christmas is used in the 2027 season.',
  },
];

export default function GiftCardsPage() {
  return (
    <SiteShell>
      {/* Rezdy plugin: sizes the booking iframes to their content */}
      <Script src="https://boattimeyachtcharters.rezdy.com/pluginJs" strategy="afterInteractive" />

      <PageHero
        image="/luxury-scenic-sunset-cruise/sunset-cruise-6.jpeg"
        imageAlt="Boattime superyacht cruising at sunset on the Gold Coast"
        eyebrow="Christmas gift cards"
        title={
          <>
            Give them a day <em>on the water</em>
          </>
        }
        lead="A Sunset Cruise or Whale Watching gift card, sent by email in minutes. They choose the date."
        note={
          <>
            Booking for yourself? <Link href="/tickets">See all cruise tickets</Link>
          </>
        }
        facts={[
          { label: 'Sunset Cruise', value: 'From $79' },
          { label: 'Whale Watching', value: 'From $69' },
          { label: 'Delivered', value: 'By email' },
        ]}
        primary={{ label: 'Choose a gift card', href: '#choose' }}
      />

      {/* one light band: the campaign hook flows straight into the gift card switcher */}
      <Section id="gift-cards" labelledBy="gc-head">
        {/* the same posters as the Instagram and email push */}
        <div className="gc-hook">
          <a href="#choose">
            <Image
              src="/gift-cards/still-need-a-gift.jpg"
              alt="Still haven't got them a gift? We've got you. A Boattime superyacht at sunset"
              width={1080}
              height={1350}
              sizes="(max-width: 760px) 50vw, 380px"
            />
          </a>
          <a href="#choose">
            <Image
              src="/gift-cards/christmas-gift-card.jpg"
              alt="Boattime Christmas gift card: Sunset Cruise from $79, Whale Watching from $69. No wrapping, no shipping"
              width={1080}
              height={1350}
              sizes="(max-width: 760px) 50vw, 380px"
            />
          </a>
        </div>

        <div id="choose" className="gc-choose">
          <SectionHead
            eyebrow="Gift cards"
            title={
              <span id="gc-head">
                Choose their <em>experience</em>
              </span>
            }
            sub="Sent by email in minutes. They pick the date."
          />
          <GiftCardSwitcher />
        </div>
      </Section>

      <FaqEnquiry faqs={FAQS} title="Gift card questions" />
    </SiteShell>
  );
}
