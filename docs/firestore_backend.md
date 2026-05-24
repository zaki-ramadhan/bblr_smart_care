# Firestore Backend

## Project

- Firebase project: `bblr-smart-care`
- Database: Cloud Firestore `(default)`

## Collection structure

### `users/{userId}`

```json
{
  "displayName": "Ibu Aini",
  "email": "ibu.aini@example.com",
  "role": "parent",
  "activeBabyId": "baby-001",
  "babyIds": ["baby-001"],
  "createdAt": "serverTimestamp",
  "updatedAt": "serverTimestamp"
}
```

### `babies/{babyId}`

```json
{
  "name": "Aini Zhafira",
  "ageDays": 28,
  "categoryLabel": "BBLR",
  "targetMinGainGram": 20,
  "targetMaxGainGram": 30,
  "caregiverIds": ["user-parent-001"],
  "createdAt": "serverTimestamp",
  "updatedAt": "serverTimestamp"
}
```

### `babies/{babyId}/weight_entries/{entryId}`

```json
{
  "babyId": "baby-001",
  "measuredAt": "timestamp",
  "weightGram": 2190,
  "note": "Bayi tenang, sesi timbang berjalan baik.",
  "createdAt": "serverTimestamp",
  "updatedAt": "serverTimestamp"
}
```

### `babies/{babyId}/reminder_settings/daily`

```json
{
  "babyId": "baby-001",
  "hour": 8,
  "minute": 0,
  "timezone": "Asia/Jakarta",
  "enabled": true,
  "repeatDaily": true,
  "updatedAt": "serverTimestamp"
}
```

### `babies/{babyId}/alerts/{alertId}`

```json
{
  "title": "Kenaikan 2 hari perlu dipantau",
  "message": "Pastikan sesi timbang dilakukan pada jam yang sama setiap hari.",
  "severity": "medium",
  "resolved": false,
  "createdAt": "timestamp",
  "updatedAt": "serverTimestamp"
}
```

### `babies/{babyId}/notification_inbox/{notificationId}`

```json
{
  "title": "Pengingat aktif",
  "message": "Jadwal timbang harian aktif pukul 08:00.",
  "channel": "localReminder",
  "unread": true,
  "createdAt": "timestamp",
  "updatedAt": "serverTimestamp"
}
```

## Files

- Rules: `firestore.rules`
- Indexes: `firestore.indexes.json`
- Seed payload: `firestore_seed.json`

## Deploy

```bash
firebase use bblr-smart-care
firebase deploy --only firestore:rules,firestore:indexes
```

## Seeding

- Seed payload ada di `firestore_seed.json`.
- Jalankan seed melalui console manual atau script internal setelah app Firebase config atau service account tersedia.
