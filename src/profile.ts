export type GuestProfile = { version: 1; id: string };

function newGuest(): GuestProfile {
  const bytes = crypto.getRandomValues(new Uint8Array(16));
  return { version: 1, id: Array.from(bytes, b => b.toString(16).padStart(2, '0')).join('') };
}

// A single read/write transaction serializes first launch across tabs.
function loadGuest(): Promise<GuestProfile> {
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
          if (data === undefined) {
            profile = newGuest();
            store.add(profile, 'guest');
          } else if (
            data?.version === 1 &&
            typeof data.id === 'string' &&
            /^[a-f0-9]{32}$/.test(data.id)
          ) {
            profile = data;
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

export async function guestSession() {
  try {
    return { profile: await loadGuest(), local: true };
  } catch {
    return { profile: newGuest(), local: false };
  }
}
