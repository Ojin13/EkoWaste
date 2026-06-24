// Import functions for internal logic
import * as cloudFunctions from "firebase-functions";
import {adminImport} from "./firebaseAdminSDK";
import {CallableContext} from "firebase-functions/v1/https";

// Import types from the client
import {ServerAction, RequestData, ResponseData} from "./types";

// User related endpoints
import * as getUserByUuid from "./users/getUserByUuid";

// Keep always at least 1 instances warm to avoid cold starts.
const runtimeOptions : cloudFunctions.RuntimeOptions = {
  minInstances: 1,
  maxInstances: 2,
  memory: "128MB"
};


/**
 * This is the core firebase callable function, named "API". It is the only
 * instance of a cloud function in the project as it significantly reduces
 * cost and prevents delays caused by cold starts.
 * 
 * @param data {RequestData} - Data sent from the client
 * @param context {CallableContext} - Context of the function, which holds authentication data
 * @return {Promise<ResponseData>} - Response data to be sent back to the client. 
 *
 * "error" attribute is returned as part of the data in case of an error.
 * 
 * For more information about Firebase callable functions, see:
 * https://firebase.google.com/docs/functions/callable
 *
 * For more information about cloud function cold starts, see:
 * https://firebase.google.com/docs/functions/tips#performance
 * https://www.youtube.com/watch?v=v3eG9xpzNXM
 */
export const API = cloudFunctions.runWith(runtimeOptions).https.onCall((data : RequestData, context : CallableContext) => {
  return main(data, context)
      .then(async (result) : Promise<ResponseData> => {
        return {data: result};
      })
      .catch(async (e) => {
        return {error: e.message};
      });
});


/**
 * Helper function to check authenticated endpoints
 * @param {RequestData} requestData - Data sent from the client
 * @param {CallableContext} context - Context of the function, which holds authentication data
 * @param {ServerAction} action - Action to be performed
 * @return {Promise<unknown>} - Response data to be sent back to the client or null if no match for the action is found.
 */
async function checkAuthenticatedEndpoints(requestData : RequestData, context : CallableContext, action : ServerAction) {
  if (action == ServerAction.getUserByUuid) {
    const answer = await getUserByUuid.main(requestData, context, adminImport);
    return answer;
  }

  return null;
}


/**
 * This function serves as a switch for individual endpoint logic
 * which is determined by the "action" parameter in the requestData object.
 * @param {RequestData} requestData - Data sent from the client
 * @param {CallableContext} context - Context of the function, which holds authentication data
 * @return {Promise<unknown>} - Response data to be sent back to the client.
 */
async function main(requestData : RequestData, context : CallableContext) {
  // Check if action is specified
  if (!requestData.action) {
    throw new Error("Action not specified!");
  }

  if (!context.auth) {
    throw new Error("Authentication Required!");
  } else {
    const authenticatedResponse = await checkAuthenticatedEndpoints(requestData.payload, context, requestData.action as ServerAction);
    if (authenticatedResponse) {
      return authenticatedResponse;
    }
  }

  throw new Error("Unknown action: " + requestData.action);
}
