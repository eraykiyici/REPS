# REPS

Workout, nutrition and body weight tracking in one app. The interface is in Turkish.

**[Open the app](https://antrenman-takip-nu.vercel.app)**

![Workout, nutrition and weekly summary screens](screenshot.png)

## Features

- **Workouts:** log sets by day, see last session's numbers and get a suggestion for the next weight
- **Progress:** personal records, exercise history and week-over-week comparison
- **Nutrition:** calorie and protein goals, food search and barcode scanning
- **Body weight:** weight trend next to calorie intake over the last 28 days
- **Offline:** installs to the home screen, opens without a connection and syncs when back online

## Built with

Plain HTML, CSS and JavaScript in a single file, with no build step. Supabase handles sign-in and sync, with row level security so each user can only access their own data. Food data comes from a built-in list and [Open Food Facts](https://world.openfoodfacts.org).

## Run your own

1. Create a Supabase project and run `schema.sql` in the SQL editor.
2. Set `SUPABASE_URL` and `SUPABASE_KEY` (the publishable key) in `index.html`. Leave both empty to keep data on the device only.
3. Serve the folder with any static host.
