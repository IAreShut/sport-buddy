# Sport Buddy Admin

This folder contains the Sport Buddy web admin prototype. The database is hosted by Supabase; this folder contains the client app and the SQL security policies, not a copy of hosted database records.

## Start on a new Windows laptop

1. Install Node.js (LTS) if it is not already installed.
2. Open this folder in VS Code.
3. Copy `.env.example` and name the copy `.env.local`.
4. In `.env.local`, enter the Supabase project URL and publishable key for the existing Sport Buddy project. Find them in the Supabase dashboard under **Connect**. Do not use a secret/service-role key in this browser app.
5. Open a VS Code terminal in this folder and run:

   ```powershell
   npm.cmd install
   npm.cmd run dev
   ```

6. Open the local address shown in the terminal (normally `http://127.0.0.1:3000`).

The `.env.local` file is intentionally not included in this transfer archive. Do not run the SQL policy script again unless you intend to change the existing database policies.
