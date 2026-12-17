export type GuestProfile = { version: 1; id: string; rounds?: number; plumes?: number };
type Round = {
  id: string;
  score: number;
  place: number;
  stats: { plumes: number } & Record<string, number>;
};

export function randomId() {
  const bytes = crypto.getRandomValues(new Uint8Array(16));
  return Array.from(bytes, b => b.toString(16).padStart(2, '0')).join('');
}

function newGuest(): GuestProfile {
  return { version: 1, id: randomId() };
}

// Read the latest totals inside the same transaction, even across tabs.
function loadGuest(update?: { owner: string; round: Round }): Promise<GuestProfile> {
  return new Promise((resolve, reject) => {
    const open = indexedDB.open('eggbound', 1);
    open.onupgradeneeded = () => open.result.createObjectStore('profiles');
    open.onerror = () => reject(open.error);
    open.onsuccess = () => {
      const db = open.result;
      try {
        const tx = db.transaction('profiles', 'readwrite');
        const store = tx.objectStore('profiles');
        const read = store.get('guest');
        let profile: GuestProfile;
        read.onsuccess = () => {
          const data = read.result;
          if (data === undefined && !update) {
            profile = newGuest();
            store.add(profile, 'guest');
          } else if (
            data?.version === 1 &&
            typeof data.id === 'string' &&
            /^[a-f0-9]{32}$/.test(data.id) &&
            [data.rounds, data.plumes].every(
              v => v === undefined || (Number.isSafeInteger(v) && v >= 0)
            )
          ) {
            profile = data;
            if (!update) return;
            if (profile.id !== update.owner) return tx.abort();
            const { round } = update;
            const key = ['round', profile.id, round.id];
            const prior = store.getKey(key);
            prior.onsuccess = () => {
              if (prior.result !== undefined) return;
              store.add({ ...round, version: 1 }, key);
              profile.rounds = (profile.rounds ?? 0) + 1;
              profile.plumes = (profile.plumes ?? 0) + round.stats.plumes;
              store.put(profile, 'guest');
            };
          } else {
            tx.abort(); // Preserve unknown versions or damaged records for recovery.
          }
        };
        tx.oncomplete = () => resolve(profile);
        tx.onabort = () => reject(tx.error);
      } catch (error) {
        reject(error);
      } finally {
        db.close();
      }
    };
  });
}

export function saveRound(owner: string, round: Round) {
  return loadGuest({ owner, round });
}

export async function guestSession() {
  try {
    return { profile: await loadGuest(), local: true };
  } catch {
    return { profile: newGuest(), local: false };
  }
}
