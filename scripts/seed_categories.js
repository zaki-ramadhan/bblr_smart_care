const { initializeApp, cert } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');

initializeApp({ projectId: 'bblr-smart-care' });

const db = getFirestore();

const categories = [
  'Pemberian ASI',
  'Kangaroo Mother Care (KMC)',
  'Tanda Bahaya Bayi',
  'Jadwal Kontrol Rutin',
  'Perawatan di Rumah',
  'Monitoring Berat Badan',
  'Menjaga Suhu Tubuh',
  'Pemantauan Kondisi Bayi',
];

async function seed() {
  const col = db.collection('education_categories');
  const snap = await col.get();
  if (!snap.empty) {
    console.log(`Collection already has ${snap.size} docs. Skipping.`);
    return;
  }
  const batch = db.batch();
  categories.forEach((name, i) => {
    batch.set(col.doc(name), { order: i });
  });
  await batch.commit();
  console.log(`Seeded ${categories.length} categories.`);
}

seed().catch(console.error).finally(() => process.exit());
