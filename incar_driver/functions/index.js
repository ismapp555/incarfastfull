const functions = require("firebase-functions");
const admin = require("firebase-admin");
admin.initializeApp();

exports.notifyPassengerOnAccept = functions.firestore
  .document("rideRequests/{rideId}")
  .onUpdate(async (change, context) => {
    const before = change.before.data();
    const after = change.after.data();

    if (before.status !== "accepted" && after.status === "accepted") {
      const passengerSnapshot = await admin.firestore()
        .collection("passengers")
        .doc(after.passengerId)
        .get();

      const passengerToken = passengerSnapshot.data()?.fcmToken;
      if (!passengerToken) return null;

      const payload = {
        notification: {
          title: "Votre chauffeur arrive",
          body: `Chauffeur: ${after.driverId}`,
        },
        token: passengerToken,
      };

      return admin.messaging().send(payload);
    }
    return null;
  });

exports.notifyDriversOnRequest = functions.firestore
  .document("rideRequests/{rideId}")
  .onCreate(async (snap, context) => {
    const rideRequest = snap.data();

    if (rideRequest.status !== "pending") {
      return null;
    }

    const driversSnapshot = await admin.firestore()
      .collection("drivers")
      .where("isAvailable", "==", true)
      .where("vehicleType", "==", rideRequest.vehicleType)
      .get();

    if (driversSnapshot.empty) {
      console.log("No available drivers found.");
      return null;
    }

    const tokens = [];
    driversSnapshot.forEach((doc) => {
      const driver = doc.data();
      if (driver.fcmToken) {
        tokens.push(driver.fcmToken);
      }
    });

    if (tokens.length === 0) {
      console.log("No FCM tokens for available drivers.");
      return null;
    }

    const payload = {
      notification: {
        title: "Nouvelle demande de course",
        body: `Course vers ${rideRequest.pickupAddress}`,
      },
      tokens: tokens,
    };

    return admin.messaging().sendMulticast(payload);
  });
