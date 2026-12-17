import { applyRound, isGuest, type GuestProfile, type Adventure } from './core/progress';
import { makeBackup, mergeBackup, migrateGuest, type Backup } from './core/backup';

export function randomId() {
  const bytes = crypto.getRandomValues(new Uint8Array(16));
  return Array.from(bytes, b => b.toString(16).padStart(2, '0')).join('');
}

function request<T>(req: IDBRequest<T>): Promise<T> {
  return new Promise((resolve, reject) => {
    req.onsuccess = () => resolve(req.result);
    req.onerror = () => reject(req.error);
  });
}

// Only await requests from this transaction inside work. Resolve after commit, never on put.
async function transaction<T>(work: (store: IDBObjectStore) => Promise<T>): Promise<T> {
  const open = indexedDB.open('eggbound', 1);
  open.onupgradeneeded = () => open.result.createObjectStore('profiles');
  const db = await request(open);
  try {
    const tx = db.transaction('profiles', 'readwrite');
    const done = new Promise<void>((resolve, reject) => {
      tx.oncomplete = () => resolve();
      tx.onabort = () => reject(tx.error);
    });
    try {
      const value = await work(tx.objectStore('profiles'));
      await done;
      return value;
    } catch (error) {
      try {
        tx.abort();
      } catch {
        /* Already aborted by IndexedDB. */
      }
      await done.catch(() => {});
      throw error;
    }
  } finally {
    db.close();
  }
}

function writeGuest(store: IDBObjectStore, profile: GuestProfile) {
  store.put(profile, 'guest');
  // Keep a second header. Both point to the same versioned session records.
  store.put({ profile }, 'backup');
}

async function snapshot(store: IDBObjectStore, profile: GuestProfile) {
  const range = IDBKeyRange.bound(['round', profile.id], ['round', profile.id, []]);
  return makeBackup(profile, await request(store.getAll(range)));
}

async function current(store: IDBObjectStore, owner: string) {
  const guest = migrateGuest(await request(store.get('guest')));
  if (guest.id !== owner) throw new Error('Profile changed');
  return guest;
}

export async function guestSession() {
  try {
    return await transaction(async store => {
      const data = await request(store.get('guest'));
      const backup = await request(store.get('backup'));
      let profile: GuestProfile;
      let recovered = false;
      if (data?.version > 2 || backup?.profile?.version > 2) throw new Error('Newer version');
      if (isGuest(data)) {
        profile = migrateGuest(data);
        if (!isGuest(backup?.profile)) {
          // Check existing history once before creating the first recovery copy.
          await snapshot(store, profile);
        } else {
          const copy = migrateGuest(backup.profile);
          if (
            copy.id !== profile.id ||
            copy.rounds !== profile.rounds ||
            copy.plumes !== profile.plumes ||
            copy.xp !== profile.xp ||
            copy.discoveries !== profile.discoveries
          ) {
            try {
              await snapshot(store, profile);
            } catch {
              profile = (await snapshot(store, copy)).profile;
              recovered = true;
            }
          } else if (data.version === 2 && backup.profile.version === 2) {
            return { profile, local: true, recovered };
          }
        }
      } else if (isGuest(backup?.profile)) {
        profile = (await snapshot(store, backup.profile)).profile;
        recovered = true;
      } else if (
        data === undefined &&
        backup === undefined &&
        (await request(store.count())) === 0
      ) {
        profile = migrateGuest({ version: 1, id: randomId() });
      } else throw new Error('Damaged guest');
      writeGuest(store, profile);
      return { profile, local: true, recovered };
    });
  } catch {
    return {
      profile: migrateGuest({ version: 1, id: randomId() }),
      local: false,
      recovered: false,
    };
  }
}

export function saveRound(owner: string, round: Adventure) {
  return transaction(async store => {
    const profile = await current(store, owner);
    const key = ['round', owner, round.id];
    const prior = await request(store.get(key));
    const updated = applyRound(profile, round, prior);
    if (!updated) return profile;
    store.put(round, key);
    writeGuest(store, updated);
    return updated;
  });
}

export function exportBackup(owner: string) {
  return transaction(async store => snapshot(store, await current(store, owner)));
}

export function restoreBackup(owner: string, incoming: Backup) {
  return transaction(async store => {
    const local = await snapshot(store, await current(store, owner));
    const { profile, added } = mergeBackup(local, incoming);
    for (const record of added) store.put(record, ['round', profile.id, record.id]);
    writeGuest(store, profile);
    return { profile, count: added.length };
  });
}
