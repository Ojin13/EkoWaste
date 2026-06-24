/**
 * This file contains all Typescript custom types, interfaces etc
 * used in the Firebase functions.
 */

export interface RequestData {
    action: string,
    [key: string]: any
}

export interface ResponseData {
    data: unknown,
    [key: string]: any
}

export enum ServerAction {
    getUserByUuid = "getUserByUuid",
}
