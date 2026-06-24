// Keep single instance of admin to boost performance
import * as admin from "firebase-admin";
const serviceAccount = require("../serviceAccountKey.json");

admin.initializeApp({
  projectId: "ecowaste-3d738",
  credential: admin.credential.cert(serviceAccount),
  storageBucket: "ecowaste-3d738.firebasestorage.app"
});

export const adminImport: typeof admin = admin;
