# ayiw.share

A glassmorphism folder for sharing text, links, photos, video, audio, and files behind a private link. Sharing does not require an account. Optional sign-in keeps a cross-device history of folders created while signed in.

## Supabase setup (free tier)

1. Create a project at [supabase.com](https://supabase.com). Save the database password somewhere private.
2. In the project dashboard, open **SQL Editor** and run the SQL files in `supabase/migrations` in timestamp order. If you already ran the first migration, run only [`supabase/migrations/20261223000001_service_role_table_grants.sql`](supabase/migrations/20261223000001_service_role_table_grants.sql) now. It grants the server-only `service_role` the table operations used by `get-share`; the owner RLS policies stay enabled.
3. Install the [Supabase CLI](https://supabase.com/docs/guides/cli), then from this project folder run:

   ```sh
   supabase login
   supabase link --project-ref YOUR_PROJECT_REF
   supabase functions deploy get-share --no-verify-jwt
   ```

   Find `YOUR_PROJECT_REF` in **Project Settings → General**. The function uses Supabase's server-side `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY`. Never put the service role key in a `VITE_` variable or commit it to Git.
4. In **Project Settings → API**, copy the Project URL and the `anon` / publishable key. Copy `.env.example` to `.env.local` and fill in:

   ```dotenv
   VITE_SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co
   VITE_SUPABASE_ANON_KEY=YOUR_PUBLISHABLE_OR_ANON_KEY
   ```

5. Run locally:

   ```sh
   npm install
   npm run dev
   ```

Optional sign-in setup: in **Authentication → Users**, use **Add user** to create your owner account. In **Authentication → Settings / Auth Providers**, disable **Allow new users to sign up**. This only controls optional history sign-in; sharing links continues to work without signing in.

## Deploy to Cloudflare Pages (free tier)

Push this project to GitHub, then create a Cloudflare Pages project using **Connect to Git**. Select the repository and set build command to `npm run build`, build output directory to `dist`, and root directory to `/` (the repository root contains this README and `package.json`). Add `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` under **Settings → Environment variables** for Production, then deploy. With no `404.html` file, Pages serves the SPA entry point for deep links such as `/s/:token`. The app's public links use the deployed Pages hostname automatically.

For local checks:

```sh
npm run typecheck
npm run build
```

## Sharing behavior and limits

- Folder tokens are server-generated 192-bit random hexadecimal strings.
- Expiry choices are 5 minutes, 15 minutes, 1 hour, 6 hours, 12 hours, and 24 hours. The server enforces a 24-hour maximum.
- The private `shares` bucket and function reject files larger than 50 MB. The function checks an aggregate 1 GB storage ceiling.
- Anonymous uploads use one-file signed upload URLs. Public viewers can only retrieve folders through `get-share`; file URLs expire after five minutes.
- Expired published and pending folders and their files are cleaned up when the function is called.
- Shared text is returned as plain text. Links are limited to HTTP/HTTPS, and unknown file types are served as downloads.
- Anyone can create anonymous links, so the link itself is a bearer secret. The current app does not enforce per-person rate limits.

Live Supabase checks (file transfer, expiry, and RLS isolation) require a configured project and have not been performed in this repository environment.
