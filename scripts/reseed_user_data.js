const https = require('https');

const API_KEY = 'AIzaSyAfOMYuCm1EVVwk8nqeALoQ3ZF1mbkPlEc';
const PROJECT_ID = 'bblr-smart-care';

function postJson(url, data, token) {
  return new Promise((resolve, reject) => {
    const body = JSON.stringify(data);
    const parsedUrl = new URL(url);
    const headers = {
      'Content-Type': 'application/json',
      'Content-Length': Buffer.byteLength(body),
    };
    if (token) {
      headers['Authorization'] = `Bearer ${token}`;
    }
    const options = {
      hostname: parsedUrl.hostname,
      path: parsedUrl.pathname + parsedUrl.search,
      method: 'POST',
      headers,
    };
    const req = https.request(options, (res) => {
      let d = '';
      res.on('data', (c) => (d += c));
      res.on('end', () => {
        try {
          resolve({ status: res.statusCode, body: JSON.parse(d) });
        } catch (e) {
          resolve({ status: res.statusCode, rawBody: d, error: e });
        }
      });
    });
    req.on('error', reject);
    req.write(body);
    req.end();
  });
}

function getJson(url, token) {
  return new Promise((resolve, reject) => {
    const parsedUrl = new URL(url);
    const options = {
      hostname: parsedUrl.hostname,
      path: parsedUrl.pathname + parsedUrl.search,
      method: 'GET',
      headers: {
        'Authorization': `Bearer ${token}`
      },
    };
    const req = https.request(options, (res) => {
      let d = '';
      res.on('data', (c) => (d += c));
      res.on('end', () => {
        try {
          resolve({ status: res.statusCode, body: JSON.parse(d) });
        } catch (e) {
          resolve({ status: res.statusCode, rawBody: d, error: e });
        }
      });
    });
    req.on('error', reject);
    req.end();
  });
}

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
  if (typeof value === 'string') {
    if (/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d+)?Z$/.test(value)) {
      return { timestampValue: value };
    }
    return { stringValue: value };
  }
  if (value instanceof Date) return { timestampValue: value.toISOString() };
  if (Array.isArray(value)) return { arrayValue: { values: value.map(toFirestoreValue) } };
  if (typeof value === 'object') return { mapValue: { fields: toFirestoreFields(value) } };
  return { stringValue: String(value) };
}

async function listDocuments(token, collectionPath) {
  const url = `https://firestore.googleapis.com/v1/projects/${PROJECT_ID}/databases/(default)/documents/${collectionPath}`;
  const res = await getJson(url, token);
  if (res.status === 200 && res.body && res.body.documents) {
    return res.body.documents.map(d => d.name);
  }
  return [];
}

const weightEntries = [
  // Minggu 1 (April 21 - April 27)
  { id: 'w-01', date: '2026-04-21T08:00:00Z', weightGram: 2700, note: 'Pemantauan hari ke-1.' },
  { id: 'w-02', date: '2026-04-22T08:00:00Z', weightGram: 2715, note: 'Kondisi baik, ASI lancar.' },
  { id: 'w-03', date: '2026-04-23T08:00:00Z', weightGram: 2710, note: 'Menyusu aktif.' },
  { id: 'w-04', date: '2026-04-24T08:00:00Z', weightGram: 2730, note: 'Berat stabil.' },
  { id: 'w-05', date: '2026-04-25T08:00:00Z', weightGram: 2745, note: 'Tidur nyenyak.' },
  { id: 'w-06', date: '2026-04-26T08:00:00Z', weightGram: 2760, note: 'Refleks hisap bagus.' },
  { id: 'w-07', date: '2026-04-27T08:00:00Z', weightGram: 2780, note: 'Evaluasi akhir Minggu 1.' },
  
  // Minggu 2 (April 28 - May 4)
  { id: 'w-08', date: '2026-04-28T08:00:00Z', weightGram: 2795, note: 'Awal Minggu 2.' },
  { id: 'w-09', date: '2026-04-29T08:00:00Z', weightGram: 2790, note: 'Nafsu makan sedikit menurun.' },
  { id: 'w-10', date: '2026-04-30T08:00:00Z', weightGram: 2780, note: 'Pemantauan ketat.' },
  { id: 'w-11', date: '2026-05-01T08:00:00Z', weightGram: 2775, note: 'Berat sedikit turun.' },
  { id: 'w-12', date: '2026-05-02T08:00:00Z', weightGram: 2790, note: 'Mulai membaik.' },
  { id: 'w-13', date: '2026-05-03T08:00:00Z', weightGram: 2810, note: 'ASI lebih sering.' },
  { id: 'w-14', date: '2026-05-04T08:00:00Z', weightGram: 2835, note: 'Evaluasi akhir Minggu 2.' },
  
  // Minggu 3 (May 5 - May 11)
  { id: 'w-15', date: '2026-05-05T08:00:00Z', weightGram: 2850, note: 'Awal Minggu 3.' },
  { id: 'w-16', date: '2026-05-06T08:00:00Z', weightGram: 2870, note: 'Sangat aktif.' },
  { id: 'w-17', date: '2026-05-07T08:00:00Z', weightGram: 2895, note: 'Kenaikan bagus.' },
  { id: 'w-18', date: '2026-05-08T08:00:00Z', weightGram: 2920, note: 'Peningkatan berat badan signifikan.' },
  { id: 'w-19', date: '2026-05-09T08:00:00Z', weightGram: 2950, note: 'Pemberian ASI lancar.' },
  { id: 'w-20', date: '2026-05-10T08:00:00Z', weightGram: 2980, note: 'Perkembangan optimal.' },
  { id: 'w-21', date: '2026-05-11T08:00:00Z', weightGram: 3015, note: 'Evaluasi akhir Minggu 3.' },
  
  // Minggu 4 (May 12 - May 18)
  { id: 'w-22', date: '2026-05-12T08:00:00Z', weightGram: 3030, note: 'Awal Minggu 4.' },
  { id: 'w-23', date: '2026-05-13T08:00:00Z', weightGram: 3020, note: 'Sedikit demam pasca imunisasi.' },
  { id: 'w-24', date: '2026-05-14T08:00:00Z', weightGram: 3015, note: 'Pemantauan suhu tubuh.' },
  { id: 'w-25', date: '2026-05-15T08:00:00Z', weightGram: 3040, note: 'Mulai aktif kembali.' },
  { id: 'w-26', date: '2026-05-16T08:00:00Z', weightGram: 3070, note: 'Pemulihan pasca demam.' },
  { id: 'w-27', date: '2026-05-17T08:00:00Z', weightGram: 3105, note: 'Kenaikan berat kembali.' },
  { id: 'w-28', date: '2026-05-18T08:00:00Z', weightGram: 3150, note: 'Evaluasi akhir pemantauan.' }
];

const alerts = [
  { id: 'alert-1', title: 'Kenaikan berat di bawah target', message: 'Minggu ke-4 mengalami penurunan sebesar 70 gram. Silakan hubungi dokter atau bidan.', severity: 'high', resolved: false, createdAt: '2026-05-18T09:00:00Z' },
  { id: 'alert-2', title: 'Kenaikan berat sangat baik', message: 'Minggu ke-3 mengalami kenaikan sebesar 180 gram, pulih dari penurunan sebelumnya.', severity: 'low', resolved: false, createdAt: '2026-05-08T09:00:00Z' },
  { id: 'alert-3', title: 'Perhatian: Berat badan menurun', message: 'Minggu ke-2 berat badan bayi turun 30 gram dari awal minggu.', severity: 'high', resolved: false, createdAt: '2026-05-01T09:00:00Z' },
  { id: 'alert-4', title: 'Awal pemantauan timbang', message: 'Minggu ke-1 kenaikan awal 30 gram. Tetap jaga pola menyusu.', severity: 'medium', resolved: true, createdAt: '2026-04-24T09:00:00Z' }
];

const notifications = [
  { id: 'notif-1', title: 'Pengingat timbang mingguan', message: 'Waktunya menimbang Aini Zhafira minggu ini.', createdAt: '2026-05-18T08:00:00Z', channel: 'localReminder', unread: true },
  { id: 'notif-2', title: 'Grafik menunjukkan penurunan', message: 'Berat badan Aini Zhafira terdeteksi menurun di akhir minggu ke-4.', createdAt: '2026-05-18T08:30:00Z', channel: 'inApp', unread: false },
  { id: 'notif-3', title: 'Kenaikan berat berhasil', message: 'Aini Zhafira menunjukkan tren kenaikan berat yang bagus di minggu ke-3.', createdAt: '2026-05-08T08:05:00Z', channel: 'inApp', unread: false },
  { id: 'notif-4', title: 'Pengingat aktif', message: 'Jadwal timbang mingguan aktif pukul 08:00.', createdAt: '2026-05-04T07:30:00Z', channel: 'localReminder', unread: false },
  { id: 'notif-5', title: 'Demam teratasi', message: 'Pemantauan dilanjutkan setelah pulih dari pasca demam.', createdAt: '2026-05-18T09:00:00Z', channel: 'inApp', unread: false }
];

async function main() {
  console.log('Signing in...');
  const authUrl = `https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=${API_KEY}`;
  const authRes = await postJson(authUrl, {
    email: 'user@bblr.test',
    password: 'User1234!',
    returnSecureToken: true
  });

  if (authRes.status !== 200) {
    console.error('Auth failed:', authRes.status, authRes.body);
    return;
  }

  const { idToken, localId } = authRes.body;
  const babyId = `baby-${localId}`;
  console.log(`Auth success. UID: ${localId}, BabyID: ${babyId}`);

  console.log('Listing existing subcollections to clear old data...');
  const oldWeightEntries = await listDocuments(idToken, `babies/${babyId}/weight_entries`);
  const oldAlerts = await listDocuments(idToken, `babies/${babyId}/alerts`);
  const oldNotifications = await listDocuments(idToken, `babies/${babyId}/notification_inbox`);

  console.log(`Found ${oldWeightEntries.length} old weight entries, ${oldAlerts.length} old alerts, ${oldNotifications.length} old notifications.`);

  const writes = [];

  // Delete old docs
  oldWeightEntries.forEach(name => writes.push({ delete: name }));
  oldAlerts.forEach(name => writes.push({ delete: name }));
  oldNotifications.forEach(name => writes.push({ delete: name }));

  const nowStr = new Date().toISOString();

  // Baby profile
  writes.push({
    update: {
      name: `projects/${PROJECT_ID}/databases/(default)/documents/babies/${babyId}`,
      fields: toFirestoreFields({
        name: 'Aini Zhafira',
        ageDays: 42,
        categoryLabel: 'BBLR',
        targetMinGainGram: 140,
        targetMaxGainGram: 210,
        updatedAt: nowStr
      })
    }
  });

  // Reminder settings
  writes.push({
    update: {
      name: `projects/${PROJECT_ID}/databases/(default)/documents/babies/${babyId}/reminder_settings/daily`,
      fields: toFirestoreFields({
        hour: 8,
        minute: 0,
        timezone: 'Asia/Jakarta',
        enabled: true,
        repeatDaily: true,
        babyId: babyId,
        updatedAt: nowStr
      })
    }
  });

  // Weight entries
  weightEntries.forEach(w => {
    writes.push({
      update: {
        name: `projects/${PROJECT_ID}/databases/(default)/documents/babies/${babyId}/weight_entries/${w.id}`,
        fields: toFirestoreFields({
          babyId: babyId,
          measuredAt: w.date,
          weightGram: w.weightGram,
          note: w.note,
          createdAt: nowStr,
          updatedAt: nowStr
        })
      }
    });
  });

  // Alerts
  alerts.forEach(a => {
    writes.push({
      update: {
        name: `projects/${PROJECT_ID}/databases/(default)/documents/babies/${babyId}/alerts/${a.id}`,
        fields: toFirestoreFields({
          title: a.title,
          message: a.message,
          severity: a.severity,
          resolved: a.resolved,
          createdAt: a.createdAt,
          updatedAt: nowStr
        })
      }
    });
  });

  // Notifications
  notifications.forEach(n => {
    writes.push({
      update: {
        name: `projects/${PROJECT_ID}/databases/(default)/documents/babies/${babyId}/notification_inbox/${n.id}`,
        fields: toFirestoreFields({
          title: n.title,
          message: n.message,
          createdAt: n.createdAt,
          channel: n.channel,
          unread: n.unread,
          babyId: babyId,
          updatedAt: nowStr
        })
      }
    });
  });

  console.log(`Committing batch with ${writes.length} writes...`);
  const commitUrl = `https://firestore.googleapis.com/v1/projects/${PROJECT_ID}/databases/(default)/documents:commit`;
  const commitRes = await postJson(commitUrl, { writes }, idToken);

  if (commitRes.status !== 200) {
    console.error('Commit failed:', commitRes.status, JSON.stringify(commitRes.body || commitRes.rawBody, null, 2));
  } else {
    console.log('Successfully seeded 28 weight entries, alerts, notifications, and settings directly into Firestore!');
  }
}

main().catch(console.error);
