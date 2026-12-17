export type GuestProfile = { version: 1; id: string; rounds?: number; plumes?: number };
export type Round = {
  id: string;
  score: number;
  place: number;
  stats: { plumes: number } & Record<string, number>;
};

export function isGuest(data: unknown): data is GuestProfile {
  if (!data || typeof data !== 'object') return false;
  const guest = data as Partial<GuestProfile>;
  return (
    guest.version === 1 &&
    typeof guest.id === 'string' &&
    /^[a-f0-9]{32}$/.test(guest.id) &&
    [guest.rounds, guest.plumes].every(v => v === undefined || (Number.isSafeInteger(v) && v >= 0))
  );
}

// Called only after the storage adapter verifies owner and round uniqueness.
export function applyRound(profile: GuestProfile, round: Round) {
  const rounds = (profile.rounds ?? 0) + 1;
  const plumes = (profile.plumes ?? 0) + round.stats.plumes;
  if (
    !Number.isSafeInteger(round.stats.plumes) ||
    round.stats.plumes < 0 ||
    !Number.isSafeInteger(rounds) ||
    !Number.isSafeInteger(plumes)
  )
    return undefined;
  return {
    profile: { ...profile, rounds, plumes },
    summary: { ...round, version: 1 as const },
  };
}
