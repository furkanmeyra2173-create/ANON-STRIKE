# ANON STRIKE Firebase Auth prototype

This is a browser-based test UI for Firebase Email/Password Authentication. It is not yet connected to the Xash3D in-game UI.

## Configure

1. Copy `../firebase-config.example.js` to `../firebase-config.js`.
2. Fill in the Firebase Web App values from Firebase Console.
3. Keep the real config file out of public commits if the repository is public.
4. Serve this folder over HTTPS or localhost (opening the HTML as a file may block module imports).
5. In Firebase Console, confirm Authentication > Sign-in method > Email/Password is enabled.

## Features

- Create account
- Sign in
- Password reset email
- Sign out
- Auth state display

The prototype uses Firebase's modular Web SDK via Google's CDN. It does not write to Firestore yet. The native Xash3D game still needs a separate HTTPS integration layer before these accounts can be used inside the game.
