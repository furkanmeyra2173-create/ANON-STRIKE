# ANON STRIKE Firebase setup

Firebase project: `anon-strike`

## Current scope

This folder prepares the Firebase side of ANON STRIKE. It does **not** yet connect the Xash3D native game module to Firebase. The current game is a mod launched inside Xash3D FWGS, not a standalone Android application, so adding the Firebase Android SDK to the mod folder is not possible.

The first integration milestone should be a small authenticated HTTPS bridge (for example, Firebase Authentication REST API plus a trusted Cloud Function for profile/room operations). The native game module must never contain a Firebase Admin SDK credential or service-account private key.

## Firebase products

- Authentication: Email/Password sign-in.
- Cloud Firestore: player profiles, friend requests, and lobby metadata.
- App Check: enable when a supported client integration is available.
- Cloud Functions: use for trusted operations such as username uniqueness and matchmaking decisions.

## Configuration safety

Use `firebase-config.example.js` as a template only. Keep real local configuration out of public commits. Firebase Web API keys are client identifiers, not service-account secrets, but restrict the key in Google Cloud and use Firebase security rules/App Check.

Never put any of these in the game or repository:
- Service-account JSON files
- Firebase Admin private keys
- Server credentials or signing secrets

## Suggested Firestore layout

- `players/{uid}`: public player profile fields only (username, level, XP, wins, losses, createdAt).
- `friendRequests/{requestId}`: fromUid, toUid, status, createdAt.
- `rooms/{roomId}`: hostUid, status, region, mode, player UIDs, team assignments, createdAt.

Do not store passwords in Firestore. Firebase Authentication owns credentials.

## Next implementation steps

1. Build and test email/password registration and login against Firebase Authentication.
2. Add profile creation after successful sign-in.
3. Add validated Cloud Functions for unique usernames and room operations.
4. Connect the native Xash3D client/module to the HTTPS endpoints.

Do not deploy broad Firestore permissions. Review and test rules in the Firebase Emulator before production use.
