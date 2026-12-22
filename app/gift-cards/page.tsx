import type { Metadata } from 'next';
import GiftCardsPage from '@/components/GiftCardsPage';
import JsonLd from '@/components/JsonLd';
import { breadcrumbSchema } from '@/lib/schema';

const PATH = '/gift-cards';
const TITLE = 'Cruise Gift Cards Gold Coast';
const DESCRIPTION =
  'Give a Sunset Cruise from $79 or Whale Watching from $69. Gold Coast cruise gift cards, sent by email in minutes. They choose the date.';
const IMAGE = {
  url: '/gift-cards/christmas-gift-card.jpg',
  width: 1080,
  height: 1350,
  alt: 'Boattime Christmas gift card: Sunset Cruise from $79, Whale Watching from $69',
};

export const metadata: Metadata = {
  title: TITLE,
  description: DESCRIPTION,
  alternates: { canonical: `https://www.boattimeyachtcharters.com${PATH}` },
  openGraph: { title: TITLE, description: DESCRIPTION, url: PATH, images: [IMAGE] },
  twitter: { title: TITLE, description: DESCRIPTION, images: [IMAGE.url] },
};

export default function Page() {
  return (
    <>
      <JsonLd schemas={[breadcrumbSchema([{ name: 'Gift Cards', path: PATH }])]} />
      <GiftCardsPage />
    </>
  );
}
