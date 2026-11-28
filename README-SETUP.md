# LabDesk – Supabase migration starter

This package contains your existing LabDesk HTML, renamed to `index.html`, plus a
starter Supabase schema and setup notes.

## What this package does and does not do

- Preserves your current LabDesk HTML/CSS/JavaScript as the starting frontend.
- Provides a Supabase table for testing shared state across signed-in users.
- Provides a profile table to map Supabase Auth accounts to `admin` / `staff`.
- It does **not yet replace** the Claude-specific `claude.use('db')` and
  `claude.use('downloads')` calls in your HTML.
- It does **not** yet provide production-grade per-role permissions.

Do not enter patient-identifiable, confidential, or real operational data using
this starter schema. The shared JSON state is readable and writable by every
authenticated account. A production version should move workload, leave, roster,
procurement, inventory, and user records into separate tables with table-specific
Row Level Security (RLS).

## A. Create your Supabase project

1. Visit https://supabase.com/ and create a free account.
2. Select **New project**.
3. Name it `labdesk`.
4. Set a strong database password and save it somewhere safe.
5. Choose a nearby region, then create the project.
6. Wait until the project is ready.

## B. Create the starter database tables

1. In Supabase, open **SQL Editor**.
2. Choose **New query**.
3. Open `supabase-schema.sql` from this package.
4. Copy all its contents into the SQL Editor.
5. Click **Run**.
6. Confirm that `labdesk_state` and `labdesk_profiles` appear under **Table Editor**.

## C. Enable email/password authentication

1. Open **Authentication → Sign In / Providers**.
2. Ensure **Email** is enabled.
3. For an initial test, create accounts from **Authentication → Users → Add user**.
4. Create one admin account and one staff test account.
5. Confirm each account's email if Supabase requests it.

For each account, add one row in `labdesk_profiles` using its Auth user UUID:
- `user_id`: the UUID shown in Authentication → Users
- `display_name`: the staff member's display name
- `username`: a unique lowercase username
- `role`: `admin` or `staff`

Do not expose the Supabase service-role key in HTML, JavaScript, GitHub, or this package.
Only the project URL and anon/publishable key belong in browser code, and only
when the database's RLS policies are correctly configured.

## D. GitHub Pages

Your repository is `https://github.com/apc-lab-om/lab-demo`.

1. Upload this package's `index.html` to the repository root (replace the old file).
2. Commit the change.
3. Open **Settings → Pages**.
4. Select **Deploy from a branch**, branch `main`, folder `/(root)`.
5. Save and wait for deployment.

Your site URL should be:
https://apc-lab-om.github.io/lab-demo/

## E. Next conversion step

The current HTML still contains Claude Artifact calls:
- `claude.use('db')` in the data-loading/saving path.
- `claude.use('downloads')` in the Excel/PDF export path.

Those calls must be replaced with Supabase Auth + database operations and browser-based
file generation. The current starter SQL is intentionally a temporary shared-state
bridge, not the final secure schema.

Before the final integration, confirm the intended permissions:
- Staff: record workload, apply for leave, view their roster and shared schedules.
- Admin: approve/reject leave, generate/regenerate rosters, manage staff, procurement,
  inventory, and reports.

A production build should enforce these permissions in Supabase RLS or trusted
server-side functions, not only by hiding buttons in JavaScript.
