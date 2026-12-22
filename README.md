# VISION X Eye Care Center

React + Vite website and manager portal for an eye-care clinic.

## Local development

```bash
npm ci
npm run dev
```

Create a local `.env.local` file with the public Supabase project settings:

```env
VITE_SUPABASE_URL=https://YOUR_PROJECT.supabase.co
VITE_SUPABASE_ANON_KEY=YOUR_SUPABASE_PUBLISHABLE_OR_ANON_KEY
```

Never put a Supabase service-role key or other privileged secret in a `VITE_*` variable. Vite exposes these values to browser code.

## Supabase security setup

Before deploying the security-hardening branch, review and apply `supabase_security_hardening.sql` in the Supabase SQL Editor. It replaces the permissive policies from the original schema.

Manager accounts must receive the trusted JWT claim `app_metadata.role = "manager"` through a server-side Supabase Admin process. Do not set this claim from browser code or user-editable metadata. Without this claim, the Manager Portal and protected database operations are denied.

The SQL migration changes database access rules; committing the file to GitHub does not apply it to the live Supabase project. Back up and verify the existing database before applying it.

## Build

```bash
npm run build
```

The project uses Vite and outputs production assets to `dist/`.
