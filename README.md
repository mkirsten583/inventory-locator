# Inventory Locator

Single-file web page (`index.html`) for keeping track of where things are stored. Live at https://mkirsten583.github.io/inventory-locator/

Since v2.0 the data lives in Supabase (project "Browser Tools"): items and container images in two tables, photos in a private storage bucket. OneDrive is used only for backups (the Backup button) and a one-time copy of the old OneDrive files.

- `index.html` is the whole app.
- `inventory-setup.sql` creates the tables, the private `inventory-files` bucket and the row-level-security rules. Run it once in Supabase > SQL Editor (safe to run again).
- `icon-182.png` is the home-screen icon.

This repository is public: never put data, passwords or secret keys in it. The publishable key inside `index.html` is meant to be public.
