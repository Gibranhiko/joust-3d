import { applyRound, isGuest, validRound, type GuestProfile, type RecordEntry } from './progress';

export function migrateGuest(value: unknown) {
  if (!isGuest(value)) throw Error('Invalid guest');
  return {
    version: 2 as const,
    id: value.id,
    rounds: value.rounds ?? 0,
    plumes: value.plumes ?? 0,
    xp: value.version === 2 ? value.xp! : 0,
    discoveries: value.version === 2 ? value.discoveries! : 0,
  };
}

export function makeBackup(guest: GuestProfile, records: unknown[]) {
  const profile = migrateGuest(guest);
  const ids = new Set<string>();
  let totals = migrateGuest({ version: 1, id: profile.id });
  const rounds = records.map(record => {
    if (!validRound(record) || ids.has(record.id) || (guest.version === 1 && record.version !== 1))
      throw Error('Invalid round');
    ids.add(record.id);
    totals = applyRound(totals, record)!;
    return record;
  });
  if (
    profile.rounds !== totals.rounds ||
    profile.plumes !== totals.plumes ||
    profile.xp !== totals.xp ||
    profile.discoveries !== totals.discoveries
  )
    throw Error('Inconsistent totals');
  return { format: 'eggbound', version: 2, profile, rounds };
}
export type Backup = ReturnType<typeof makeBackup>;
export function readBackup(data: unknown) {
  if (!data || typeof data !== 'object') throw Error('Invalid file');
  const file = data as {
    format?: string;
    version?: number;
    profile?: GuestProfile;
    rounds?: unknown[];
  };
  if (
    file.format !== 'eggbound' ||
    !isGuest(file.profile) ||
    file.version !== file.profile.version ||
    !Array.isArray(file.rounds)
  )
    throw Error('Unsupported backup');
  return makeBackup(file.profile, file.rounds);
}
export function mergeBackup(local: Backup, incoming: Backup) {
  if (local.profile.id !== incoming.profile.id && local.rounds.length)
    throw Error('Different guest');
  const existing = new Map(local.rounds.map(r => [r.id, r]));
  const added: RecordEntry[] = [];
  let profile = { ...local.profile, id: incoming.profile.id };
  for (const record of incoming.rounds) {
    const prior = existing.get(record.id);
    if (prior?.version === 2 && record.version === 2 && prior.revision !== record.revision) {
      const [older, newer] = prior.revision < record.revision ? [prior, record] : [record, prior];
      if (older.closed) throw Error('Closed session conflict');
      // Validate either direction before ignoring an older checkpoint.
      if (older === record) applyRound(migrateGuest({ version: 1, id: profile.id }), newer, older);
    }
    const next = applyRound(profile, record, prior);
    if (next) {
      profile = next;
      added.push(record);
    }
  }
  return { profile, added };
}
