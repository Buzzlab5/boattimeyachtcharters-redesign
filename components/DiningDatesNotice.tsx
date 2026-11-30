/**
 * "Dinner cruise dates" notice for the dining cruise page.
 *
 * Shown in place of DiningUnavailableNotice while a dated dinner sailing is
 * still ahead (see `lib/dining-sessions.ts`). Same look as that notice, so the
 * hero keeps its layout. Times and meeting point confirmed by the owner on
 * 30 November 2026.
 */
export default function DiningDatesNotice({ dates }: { dates: string }) {
  return (
    <div
      role="status"
      className="hr"
      style={{
        maxWidth: 560,
        marginBottom: 32,
        padding: '18px 22px',
        borderLeft: '2px solid var(--gold)',
        background: 'rgba(10,22,40,0.62)',
        backdropFilter: 'blur(10px)',
        WebkitBackdropFilter: 'blur(10px)',
      }}
    >
      <div
        style={{
          fontFamily: 'var(--font-body)',
          fontSize: 9,
          letterSpacing: '0.32em',
          textTransform: 'uppercase',
          color: 'var(--gold)',
          marginBottom: 8,
          fontWeight: 600,
        }}
      >
        Dinner cruise dates
      </div>
      <p
        style={{
          fontFamily: 'var(--font-body)',
          fontSize: 14,
          lineHeight: 1.65,
          color: 'var(--cream)',
          margin: 0,
        }}
      >
        <strong style={{ fontWeight: 600 }}>{dates}.</strong> Boarding 5:30 PM,
        departure 6:00 PM, return 8:00 PM, from Marina Mirage Seaworld Drive,
        Main Beach. The lunch cruise is currently unavailable.
      </p>
    </div>
  );
}
