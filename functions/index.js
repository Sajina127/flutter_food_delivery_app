/**
 * Firebase Cloud Functions – Food Delivery App
 *
 * Triggers on every new order document in the "orders" collection and:
 *   1. Sends an SMS to the user's phone number via Twilio.
 *   2. Sends a push notification to the user's device via FCM.
 *
 * SETUP BEFORE DEPLOYING
 * ──────────────────────
 * 1. Install Firebase CLI:  npm install -g firebase-tools
 * 2. Login:                 firebase login
 * 3. Set Twilio secrets:
 *      firebase functions:secrets:set TWILIO_ACCOUNT_SID
 *      firebase functions:secrets:set TWILIO_AUTH_TOKEN
 *      firebase functions:secrets:set TWILIO_PHONE_NUMBER
 *    (enter the values when prompted)
 * 4. Install deps:          cd functions && npm install
 * 5. Deploy:                firebase deploy --only functions
 */

const { onDocumentCreated } = require("firebase-functions/v2/firestore");
const { defineSecret } = require("firebase-functions/params");
const admin = require("firebase-admin");
const twilio = require("twilio");

admin.initializeApp();

const twilioSid = defineSecret("TWILIO_ACCOUNT_SID");
const twilioToken = defineSecret("TWILIO_AUTH_TOKEN");
const twilioPhone = defineSecret("TWILIO_PHONE_NUMBER");

/**
 * Triggered when a new document is created in the "orders" collection.
 */
exports.onOrderPlaced = onDocumentCreated(
  {
    document: "orders/{orderId}",
    secrets: [twilioSid, twilioToken, twilioPhone],
  },
  async (event) => {
    const order = event.data.data();
    const orderId = event.params.orderId;

    const {
      userId,
      email,
      phone,
      address,
      total,
      paymentMethod,
      items = [],
    } = order;

    const itemSummary = items
      .map((i) => `${i.name} x${i.quantity}`)
      .join(", ");

    const message =
      `Hi! Your order has been placed successfully.\n` +
      `Order ID: ${orderId}\n` +
      `Items: ${itemSummary}\n` +
      `Total: $${Number(total).toFixed(2)}\n` +
      `Payment: ${paymentMethod?.toUpperCase() ?? "N/A"}\n` +
      `Delivery to: ${address}\n` +
      `Thank you for ordering with us!`;

    // ── 1. Send SMS via Twilio ──────────────────────────────────────────────
    if (phone && phone.trim() !== "") {
      try {
        const client = twilio(twilioSid.value(), twilioToken.value());
        await client.messages.create({
          body: message,
          from: twilioPhone.value(),
          to: phone.trim().startsWith("+") ? phone.trim() : `+977${phone.trim()}`,
        });
        console.log(`SMS sent to ${phone} for order ${orderId}`);
      } catch (err) {
        console.error("Twilio SMS error:", err.message);
      }
    }

    // ── 2. Send FCM push notification ──────────────────────────────────────
    if (userId) {
      try {
        const profileSnap = await admin
          .firestore()
          .collection("user_profiles")
          .doc(userId)
          .get();

        const fcmToken = profileSnap.data()?.fcmToken;

        if (fcmToken) {
          await admin.messaging().send({
            token: fcmToken,
            notification: {
              title: "Order Placed!",
              body: `Your order of $${Number(total).toFixed(2)} has been placed. We'll deliver it to ${address}.`,
            },
            data: {
              orderId,
              screen: "orders",
            },
          });
          console.log(`FCM push sent to user ${userId} for order ${orderId}`);
        }
      } catch (err) {
        console.error("FCM push error:", err.message);
      }
    }

    return null;
  }
);
