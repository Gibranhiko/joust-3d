import { applyRound, isGuest, type GuestProfile, type Round } from './core/progress';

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
          } else if (isGuest(data)) {
            profile = data;
            if (!update) return;
            if (profile.id !== update.owner) return tx.abort();
            const { round } = update;
            const key = ['round', profile.id, round.id];
            const prior = store.getKey(key);
            prior.onsuccess = () => {
              if (prior.result !== undefined) return;
              const updated = applyRound(profile, round);
              if (!updated) return tx.abort();
              profile = updated.profile;
              store.add(updated.summary, key);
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
