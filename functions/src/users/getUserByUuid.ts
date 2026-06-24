import {CallableContext} from "firebase-functions/v1/https";
import {RequestData} from "../types";
import {UserRecord} from "firebase-admin/auth";

export async function main(
    requestData: RequestData,
    context: CallableContext,
    admin: typeof import("firebase-admin")
) {
  const searchedUuid = requestData.uuid;

  if (!searchedUuid) {
    throw new Error("No UUID provided");
  }

  if (!context.auth) {
    throw new Error("User not authenticated");
  }

  const user = await admin.auth().getUser(searchedUuid);

  if (!user) {
    throw new Error("User not found");
  }

  return {
    displayName: user.displayName,
    photoURL: await getUserPhotoUrl(user, admin),
  };
}


async function getUserPhotoUrl(user: UserRecord, adminImport: typeof import("firebase-admin")) {
  // Check for custom profile picture in Firebase storage
  const fetchLocation = "images/users/"+user.uid+"/profilePicture/";
  
  // Get the list of files/file in the selected directory
  const [files] = await adminImport.storage().bucket().getFiles({prefix: fetchLocation});
  const downloadedFiles : object[] = [];

  for (const file of files) {
    const [fileData] = await file.download();
    const finalImage = fileData.toString("utf8");

    // file.name includes the name of the file and the directory!
    const fileNameWithDir = file.name.split("/");
    const onlyFileName = fileNameWithDir[fileNameWithDir.length-1];

    // get image url in the storage
    const onlineURL = await adminImport.storage().bucket().file(file.name).getSignedUrl({
      action: "read",
      expires: new Date().getTime() + 1000 * 60 * 60 * 24 * 7 // 1 week
    });

    downloadedFiles.push({media_name: onlyFileName, rawImage: finalImage, url: onlineURL[0]});
    break;
  }

  if (downloadedFiles.length > 0) {
    return downloadedFiles[0]["url"];
  }

  // If no custom profile picture, check for Google profile picture. If not found, return null.
  return user.photoURL;
}
