export type GuestProfile = {
  version: 1 | 2;
  id: string;
  rounds?: number;
  plumes?: number;
  xp?: number;
  discoveries?: number;
};
export type Round = {
  id: string;
  score: number;
  place: number;
  stats: { plumes: number } & Record<string, number>;
};
export type Adventure = Round & {
  version: 2;
  revision: number;
  closed: boolean;
  seconds: number;
  discoveries: number;
};
export type RecordEntry = (Round & { version: 1 }) | Adventure;
const count = (v: unknown) => Number.isSafeInteger(v) && Number(v) >= 0;
export function isGuest(data: unknown): data is GuestProfile {
  if (!data || typeof data !== 'object') return false;
  const g = data as Partial<GuestProfile>;
  return (
    typeof g.id === 'string' &&
    /^[a-f0-9]{32}$/.test(g.id) &&
    (g.version === 1
      ? [g.rounds, g.plumes].every(v => v === undefined || count(v))
      : g.version === 2 &&
        [g.rounds, g.plumes, g.xp, g.discoveries].every(count) &&
        g.discoveries! < 128)
  );
}

export function validRound(value: unknown): value is RecordEntry {
  if (!value || typeof value !== 'object') return false;
  const r = value as RecordEntry;
  return (
    (r.version === 1 ||
      (r.version === 2 &&
        count(r.revision) &&
        r.revision > 0 &&
        typeof r.closed === 'boolean' &&
        count(r.seconds) &&
        count(r.discoveries) &&
        r.discoveries < 128)) &&
    typeof r.id === 'string' &&
    /^[a-f0-9]{32}$/.test(r.id) &&
    count(r.score) &&
    Number.isInteger(r.place) &&
    r.place >= 1 &&
    r.place <= 8 &&
    !!r.stats &&
    Number.isFinite(r.stats.height) &&
    r.stats.height >= 0 &&
    Object.keys(r.stats).length === 11 &&
    [
      'kills',
      'falls',
      'eggs',
      'best',
      'uses',
      'plumes',
      'crystals',
      'explore',
      'escaped',
      'caught',
    ].every(k => count(r.stats[k]))
  );
}

// A session contributes only its positive delta. A closed session is immutable.
export function applyRound(profile: GuestProfile, next: RecordEntry, previous?: RecordEntry) {
  if (!validRound(next) || (previous && (!validRound(previous) || previous.id !== next.id)))
    throw Error('Invalid session');
  if (previous) {
    if (previous.version !== next.version) throw Error('Session conflict');
    const rev = (r: RecordEntry) => (r.version === 1 ? 1 : r.revision);
    if (rev(next) < rev(previous)) return;
    if (rev(next) === rev(previous)) {
      if (
        previous.place !== next.place ||
        previous.score !== next.score ||
        Object.keys(next.stats).some(k => previous.stats[k] !== next.stats[k]) ||
        (previous.version === 2 &&
          next.version === 2 &&
          (next.closed !== previous.closed ||
            next.seconds !== previous.seconds ||
            next.discoveries !== previous.discoveries))
      )
        throw Error('Revision conflict');
      return;
    }
    if (previous.version === 1 || previous.closed) return;
    if (
      next.version !== 2 ||
      next.score < previous.score ||
      next.seconds < previous.seconds ||
      (previous.discoveries & next.discoveries) !== previous.discoveries ||
      Object.keys(next.stats).some(k => previous.stats[k] > next.stats[k])
    )
      throw Error('Non-monotonic session');
  }
  const updated = {
    ...profile,
    version: 2 as const,
    rounds: (profile.rounds ?? 0) + Number(next.version === 1 || next.closed),
    plumes: (profile.plumes ?? 0) + (next.stats.plumes - (previous?.stats.plumes ?? 0)),
    xp: (profile.xp ?? 0) + (next.version === 2 ? next.score - (previous?.score ?? 0) : 0),
    discoveries: (profile.discoveries ?? 0) | (next.version === 2 ? next.discoveries : 0),
  };
  if (!isGuest(updated)) throw Error('Invalid totals');
  return updated;
}
