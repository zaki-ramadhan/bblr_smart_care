const { onDocumentCreated } = require("firebase-functions/v2/firestore");
const { logger } = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();

const db = admin.firestore();
const messaging = admin.messaging();

exports.pushAlertToAndroidDevices = onDocumentCreated(
  "babies/{babyId}/alerts/{alertId}",
  async (event) => {
    const snapshot = event.data;
    if (!snapshot) {
      return;
    }

    const data = snapshot.data() || {};
    await sendPushToBabyCaregivers({
      babyId: event.params.babyId,
      title: data.title || "Peringatan Baru",
      body: data.message || "Ada kondisi bayi yang perlu diperhatikan.",
      type: "alert",
      documentPath: snapshot.ref.path,
    });
  },
);

exports.pushInboxNotificationToAndroidDevices = onDocumentCreated(
  "babies/{babyId}/notification_inbox/{notificationId}",
  async (event) => {
    const snapshot = event.data;
    if (!snapshot) {
      return;
    }

    const data = snapshot.data() || {};
    if (data.channel !== "push") {
      return;
    }

    await sendPushToBabyCaregivers({
      babyId: event.params.babyId,
      title: data.title || "Notifikasi Baru",
      body: data.message || "Ada update terbaru untuk Anda.",
      type: "notification_inbox",
      documentPath: snapshot.ref.path,
    });
  },
);

async function sendPushToBabyCaregivers({
  babyId,
  title,
  body,
  type,
  documentPath,
}) {
  const tokenRecords = await getActiveAndroidTokens(babyId);
  if (tokenRecords.length === 0) {
    logger.info("No active Android tokens found", { babyId, type });
    return;
  }

  const chunks = chunk(tokenRecords, 500);
  for (const chunkRecords of chunks) {
    const response = await messaging.sendEachForMulticast({
      tokens: chunkRecords.map((record) => record.token),
      notification: {
        title,
        body,
      },
      data: {
        title,
        body,
        type,
        babyId,
        documentPath,
      },
      android: {
        priority: "high",
        notification: {
          channelId: "push_updates_channel",
          priority: "high",
          defaultSound: true,
        },
      },
    });

    await deactivateInvalidTokens(chunkRecords, response.responses);
    logger.info("Push dispatch finished", {
      babyId,
      type,
      sent: response.successCount,
      failed: response.failureCount,
    });
  }
}

async function getActiveAndroidTokens(babyId) {
  const babySnapshot = await db.collection("babies").doc(babyId).get();
  if (!babySnapshot.exists) {
    return [];
  }

  const babyData = babySnapshot.data() || {};
  const caregiverIds = Array.isArray(babyData.caregiverIds)
    ? babyData.caregiverIds
    : [];
  const fallbackOwnerId = babyId.startsWith("baby-") ? babyId.slice(5) : null;
  const uniqueUserIds = [...new Set([...caregiverIds, fallbackOwnerId].filter(Boolean))];

  const tokenRecords = [];
  for (const userId of uniqueUserIds) {
    const tokenSnapshot = await db
      .collection("users")
      .doc(userId)
      .collection("device_tokens")
      .where("active", "==", true)
      .where("platform", "==", "android")
      .get();

    for (const doc of tokenSnapshot.docs) {
      const data = doc.data() || {};
      const token = typeof data.token === "string" ? data.token.trim() : "";
      if (!token) {
        continue;
      }

      if (data.babyId && data.babyId !== babyId) {
        continue;
      }

      tokenRecords.push({
        ref: doc.ref,
        token,
      });
    }
  }

  return tokenRecords;
}

async function deactivateInvalidTokens(tokenRecords, responses) {
  const batch = db.batch();
  let dirty = false;

  for (let index = 0; index < responses.length; index += 1) {
    const response = responses[index];
    if (response.success) {
      continue;
    }

    const code = response.error?.code || "";
    const invalid =
      code === "messaging/registration-token-not-registered" ||
      code === "messaging/invalid-registration-token";

    if (!invalid) {
      logger.warn("Push send failed", {
        code,
        message: response.error?.message,
      });
      continue;
    }

    batch.set(
      tokenRecords[index].ref,
      {
        active: false,
        invalidatedAt: admin.firestore.FieldValue.serverTimestamp(),
      },
      { merge: true },
    );
    dirty = true;
  }

  if (dirty) {
    await batch.commit();
  }
}

function chunk(items, size) {
  const chunks = [];
  for (let index = 0; index < items.length; index += size) {
    chunks.push(items.slice(index, index + size));
  }
  return chunks;
}
