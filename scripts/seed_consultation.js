/**
 * Seed 5 orang tua (users), 5 bayi, 5 laporan konsultasi ke Firestore.
 * Jalankan: node scripts/seed_consultation.js
 * Menggunakan access token dari Firebase CLI yang sudah login.
 */

const { initializeApp, cert } = require('firebase-admin/app');
const { getFirestore, Timestamp } = require('firebase-admin/firestore');
const fs = require('fs');
const path = require('path');
const os = require('os');
const https = require('https');

const PROJECT_ID = 'bblr-smart-care';

// Ambil access token dari firebase-tools.json (Firebase CLI credentials)
function getFirebaseToken() {
  const configPath = path.join(os.homedir(), '.config', 'configstore', 'firebase-tools.json');
  if (!fs.existsSync(configPath)) throw new Error('Firebase CLI not logged in. Run: firebase login');
  const config = JSON.parse(fs.readFileSync(configPath, 'utf8'));
  return config.tokens;
}

// Refresh access token menggunakan Firebase CLI client credentials
function refreshAccessToken(refreshToken) {
  return new Promise((resolve, reject) => {
    // Firebase CLI client ID (public, dari source code firebase-tools)
    const CLIENT_ID = '563584335869-fgrhgmd47bqnekij5i8b5pr03ho849e6.apps.googleusercontent.com';
    const CLIENT_SECRET = 'j9iVZfS8ggxc0z4FlinZoota';

    const postData = new URLSearchParams({
      grant_type: 'refresh_token',
      refresh_token: refreshToken,
      client_id: CLIENT_ID,
      client_secret: CLIENT_SECRET,
    }).toString();

    const options = {
      hostname: 'oauth2.googleapis.com',
      path: '/token',
      method: 'POST',
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'Content-Length': Buffer.byteLength(postData),
      },
    };

    const req = https.request(options, (res) => {
      let data = '';
      res.on('data', (chunk) => (data += chunk));
      res.on('end', () => {
        const result = JSON.parse(data);
        if (result.access_token) resolve(result.access_token);
        else reject(new Error(`Token refresh failed: ${JSON.stringify(result)}`));
      });
    });
    req.on('error', reject);
    req.write(postData);
    req.end();
  });
}

// Seed data via Firestore REST API
async function firestoreSet(accessToken, collection, docId, data) {
  const fields = toFirestoreFields(data);
  return new Promise((resolve, reject) => {
    const body = JSON.stringify({ fields });
    const options = {
      hostname: 'firestore.googleapis.com',
      path: `/v1/projects/${PROJECT_ID}/databases/(default)/documents/${collection}/${docId}`,
      method: 'PATCH',
      headers: {
        Authorization: `Bearer ${accessToken}`,
        'Content-Type': 'application/json',
        'Content-Length': Buffer.byteLength(body),
      },
    };
    const req = https.request(options, (res) => {
      let d = '';
      res.on('data', (c) => (d += c));
      res.on('end', () => {
        if (res.statusCode >= 200 && res.statusCode < 300) resolve(JSON.parse(d));
        else reject(new Error(`HTTP ${res.statusCode}: ${d}`));
      });
    });
    req.on('error', reject);
    req.write(body);
    req.end();
  });
}

async function firestoreGet(accessToken, collection, docId) {
  return new Promise((resolve, reject) => {
    const options = {
      hostname: 'firestore.googleapis.com',
      path: `/v1/projects/${PROJECT_ID}/databases/(default)/documents/${collection}/${docId}`,
      method: 'GET',
      headers: { Authorization: `Bearer ${accessToken}` },
    };
    const req = https.request(options, (res) => {
      let d = '';
      res.on('data', (c) => (d += c));
      res.on('end', () => resolve({ status: res.statusCode, body: JSON.parse(d) }));
    });
    req.on('error', reject);
    req.end();
  });
}

// Convert JS object to Firestore REST API fields format
function toFirestoreFields(obj) {
  const fields = {};
  for (const [key, value] of Object.entries(obj)) {
    fields[key] = toFirestoreValue(value);
  }
  return fields;
}

function toFirestoreValue(value) {
  if (value === null || value === undefined) return { nullValue: null };
  if (typeof value === 'boolean') return { booleanValue: value };
  if (typeof value === 'number') return Number.isInteger(value) ? { integerValue: String(value) } : { doubleValue: value };
  if (typeof value === 'string') return { stringValue: value };
  if (value instanceof Date) return { timestampValue: value.toISOString() };
  if (Array.isArray(value)) return { arrayValue: { values: value.map(toFirestoreValue) } };
  if (typeof value === 'object') return { mapValue: { fields: toFirestoreFields(value) } };
  return { stringValue: String(value) };
}

// Data seed
const users = [
  { uid: 'seed-user-001', name: 'Siti Rahayu', email: 'siti.rahayu@example.com', phone: '081234567001', role: 'Orang Tua', birthDate: new Date('1995-03-15') },
  { uid: 'seed-user-002', name: 'Dewi Lestari', email: 'dewi.lestari@example.com', phone: '081234567002', role: 'Orang Tua', birthDate: new Date('1993-07-22') },
  { uid: 'seed-user-003', name: 'Rina Wulandari', email: 'rina.wulandari@example.com', phone: '081234567003', role: 'Orang Tua', birthDate: new Date('1997-11-08') },
  { uid: 'seed-user-004', name: 'Ani Susanti', email: 'ani.susanti@example.com', phone: '081234567004', role: 'Orang Tua', birthDate: new Date('1994-05-30') },
  { uid: 'seed-user-005', name: 'Yuni Kartika', email: 'yuni.kartika@example.com', phone: '081234567005', role: 'Orang Tua', birthDate: new Date('1996-09-12') },
];

const babies = [
  { id: 'baby-seed-user-001', userId: 'seed-user-001', name: 'Bayi Siti', birthDate: new Date('2025-11-10'), birthWeight: 1800, gender: 'Perempuan' },
  { id: 'baby-seed-user-002', userId: 'seed-user-002', name: 'Bayi Dewi', birthDate: new Date('2025-10-05'), birthWeight: 1650, gender: 'Laki-laki' },
  { id: 'baby-seed-user-003', userId: 'seed-user-003', name: 'Bayi Rina', birthDate: new Date('2025-12-01'), birthWeight: 1900, gender: 'Perempuan' },
  { id: 'baby-seed-user-004', userId: 'seed-user-004', name: 'Bayi Ani', birthDate: new Date('2025-09-20'), birthWeight: 1750, gender: 'Laki-laki' },
  { id: 'baby-seed-user-005', userId: 'seed-user-005', name: 'Bayi Yuni', birthDate: new Date('2025-11-25'), birthWeight: 1600, gender: 'Perempuan' },
];

const consultations = [
  {
    id: 'seed-consult-001',
    userId: 'seed-user-001', babyId: 'baby-seed-user-001',
    userName: 'Siti Rahayu', babyName: 'Bayi Siti',
    consultDate: new Date('2026-05-10'),
    topic: 'Berat badan bayi tidak naik selama 3 hari',
    notes: 'Bayi terlihat kurang aktif menyusu. Sudah dicoba berbagai posisi menyusui namun belum ada perubahan signifikan.',
    photoUrls: [],
  },
  {
    id: 'seed-consult-002',
    userId: 'seed-user-002', babyId: 'baby-seed-user-002',
    userName: 'Dewi Lestari', babyName: 'Bayi Dewi',
    consultDate: new Date('2026-05-12'),
    topic: 'Cara melakukan Kangaroo Mother Care (KMC) yang benar',
    notes: 'Ingin memastikan posisi KMC sudah tepat dan durasi yang dianjurkan per hari.',
    photoUrls: [],
  },
  {
    id: 'seed-consult-003',
    userId: 'seed-user-003', babyId: 'baby-seed-user-003',
    userName: 'Rina Wulandari', babyName: 'Bayi Rina',
    consultDate: new Date('2026-05-15'),
    topic: 'Bayi tampak kuning (ikterus) sejak hari ke-3',
    notes: 'Warna kuning terlihat di wajah dan dada. Sudah dijemur pagi hari selama 15 menit.',
    photoUrls: [],
  },
  {
    id: 'seed-consult-004',
    userId: 'seed-user-004', babyId: 'baby-seed-user-004',
    userName: 'Ani Susanti', babyName: 'Bayi Ani',
    consultDate: new Date('2026-05-18'),
    topic: 'Jadwal kontrol rutin dan imunisasi untuk BBLR',
    notes: 'Ingin mengetahui jadwal kontrol yang tepat dan apakah imunisasi perlu ditunda karena berat badan masih rendah.',
    photoUrls: [],
  },
  {
    id: 'seed-consult-005',
    userId: 'seed-user-005', babyId: 'baby-seed-user-005',
    userName: 'Yuni Kartika', babyName: 'Bayi Yuni',
    consultDate: new Date('2026-05-20'),
    topic: 'Cara menjaga suhu tubuh bayi di rumah tanpa inkubator',
    notes: 'Bayi baru pulang dari RS. Ingin tahu cara menjaga kehangatan bayi menggunakan metode yang aman di rumah.',
    photoUrls: [],
  },
];

async function seed() {
  const tokens = getFirebaseToken();
  let accessToken = tokens.access_token;

  // Cek apakah token masih valid dengan test request
  const testRes = await firestoreGet(accessToken, 'users', 'test-check-token-validity');
  if (testRes.status === 401) {
    console.log('Access token expired, refreshing...');
    accessToken = await refreshAccessToken(tokens.refresh_token);
  }

  const now = new Date();

  // Seed users
  console.log('\n📋 Seeding users...');
  for (const u of users) {
    const existing = await firestoreGet(accessToken, 'users', u.uid);
    if (existing.status === 200) {
      console.log(`  ~ user exists: ${u.name}`);
      continue;
    }
    await firestoreSet(accessToken, 'users', u.uid, {
      name: u.name, email: u.email, phone: u.phone,
      role: u.role, birthDate: u.birthDate, createdAt: now,
    });
    console.log(`  ✓ user: ${u.name}`);
  }

  // Seed babies
  console.log('\n👶 Seeding babies...');
  for (const b of babies) {
    const existing = await firestoreGet(accessToken, 'babies', b.id);
    if (existing.status === 200) {
      console.log(`  ~ baby exists: ${b.name}`);
      continue;
    }
    await firestoreSet(accessToken, 'babies', b.id, {
      userId: b.userId, name: b.name, birthDate: b.birthDate,
      birthWeight: b.birthWeight, gender: b.gender, createdAt: now,
    });
    console.log(`  ✓ baby: ${b.name}`);
  }

  // Seed consultation_reports
  console.log('\n📝 Seeding consultation_reports...');
  for (const c of consultations) {
    const existing = await firestoreGet(accessToken, 'consultation_reports', c.id);
    if (existing.status === 200) {
      console.log(`  ~ consultation exists: ${c.id}`);
      continue;
    }
    await firestoreSet(accessToken, 'consultation_reports', c.id, {
      userId: c.userId, babyId: c.babyId,
      userName: c.userName, babyName: c.babyName,
      consultDate: c.consultDate, topic: c.topic,
      notes: c.notes, photoUrls: c.photoUrls,
      createdAt: now, updatedAt: now,
    });
    console.log(`  ✓ consultation: ${c.topic.substring(0, 45)}...`);
  }

  console.log('\n✅ Seeding selesai!');
  console.log(`   ${users.length} users, ${babies.length} bayi, ${consultations.length} konsultasi`);
}

seed().catch(console.error).finally(() => process.exit());
