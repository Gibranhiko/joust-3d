import { isGuest, type GuestProfile, type Round } from './progress';

type SavedRound = Round & { version: 1 };
const counters = [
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
];

function validRound(value: unknown): value is SavedRound {
  if (!value || typeof value !== 'object') return false;
  const r = value as SavedRound;
  return (
    r.version === 1 &&
    typeof r.id === 'string' &&
    /^[a-f0-9]{32}$/.test(r.id) &&
    Number.isSafeInteger(r.score) &&
    r.score >= 0 &&
    Number.isInteger(r.place) &&
    r.place >= 1 &&
    r.place <= 8 &&
    !!r.stats &&
    Number.isFinite(r.stats.height) &&
    r.stats.height >= 0 &&
    Object.keys(r.stats).length === counters.length + 1 &&
    counters.every(k => Number.isSafeInteger(r.stats[k]) && r.stats[k] >= 0)
  );
}

// Early guests only had an ID. Newer versions must never be downgraded.
export function migrateGuest(value: unknown) {
  if (!isGuest(value)) throw new Error('Invalid guest');
  return {
    version: 1 as const,
    id: value.id,
    rounds: value.rounds ?? 0,
    plumes: value.plumes ?? 0,
  };
}

export function makeBackup(guest: GuestProfile, records: unknown[]) {
  const profile = migrateGuest(guest);
  const ids = new Set<string>();
  let plumes = 0;
  const rounds = records.map(record => {
    if (!validRound(record) || ids.has(record.id)) throw new Error('Invalid round');
    ids.add(record.id);
    plumes += record.stats.plumes;
    const { id, version, score, place, stats } = record;
    return { id, version, score, place, stats };
  });
  if (profile.rounds !== rounds.length || profile.plumes !== plumes)
    throw new Error('Inconsistent totals');
  return { format: 'eggbound', version: 1, profile, rounds };
}

export function readBackup(data: unknown) {
  if (!data || typeof data !== 'object') throw new Error('Invalid file');
  const file = data as Partial<ReturnType<typeof makeBackup>>;
  if (
    file.format !== 'eggbound' ||
    file.version !== 1 ||
    !isGuest(file.profile) ||
    !Array.isArray(file.rounds)
  )
    throw new Error('Unsupported backup');
  return makeBackup(file.profile, file.rounds);
}

export type Backup = ReturnType<typeof makeBackup>;

export function mergeBackup(local: Backup, incoming: Backup) {
  if (local.profile.id !== incoming.profile.id && local.rounds.length)
    throw new Error('Different guest');
  const existing = new Map(local.rounds.map(r => [r.id, r]));
  let plumes = local.profile.plumes;
  const added = incoming.rounds.filter(r => {
    const prior = existing.get(r.id);
    if (!prior) {
      plumes += r.stats.plumes;
      return true;
    }
    if (
      prior.score !== r.score ||
      prior.place !== r.place ||
      Object.keys(r.stats).some(k => prior.stats[k] !== r.stats[k])
    )
      throw new Error('Conflicting round');
    return false;
  });
  const profile = migrateGuest({
    ...incoming.profile,
    rounds: existing.size + added.length,
    plumes,
  });
  return { profile, added };
}
