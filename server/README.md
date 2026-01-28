SimpleChat Socket.IO Server

Run locally for testing the Flutter app.

Steps:

1. Install dependencies:

```bash
cd server
npm install
```

2. Start the server:

```bash
npm start
```

The server listens on port `3000` by default. If testing from an Android emulator use `http://10.0.2.2:3000` as the server URL in the Flutter app. From a real device on the same LAN, use your machine's LAN IP (e.g. `http://192.168.1.100:3000`).
