# BiteQueue: Animal Bite Center Queue and Follow-up System

IT 415 · Application Development and Emerging Technologies · BSIT – 4H · Davao del Norte State College

**Live site:** https://animal-bite-center-system.vercel.app
**Repository:** https://github.com/Ahdamn513/animal-bite-center-system

**Team:** Najat S. Ibrahim, Aaron Jason F. Lanos, Sherwin Adam A. Montealto
**Instructor:** Jayson Balbiran

## What the app does

Animal bite treatment centers often rely on early arrival and batch calling, so patients queue for hours and many miss their follow-up vaccine doses. BiteQueue is a web system that replaces the early-morning scramble with time slots, a live queue and a vaccine schedule that tells patients when to return.

It is built for three kinds of users:

- **Patients or guardians** book a time slot, follow the live queue, see their Day 0, 3, 7 and 28 vaccine schedule and ask the FAQ chatbot.
- **Staff (nurses or health workers)** check patients in, call the next number, add walk-ins, start a vaccine course and record each dose.
- **Admins** see reports on visits, waiting time and dose completion.

BiteQueue gives general information only. Staff make every medical decision.

## Features and pages

| Module | What it does | Page |
|---|---|---|
| User authentication | Sign up, log in, log out, and role-based access (patient, staff, admin) | `/login` |
| Booking | 14 half-hour slots a day, 5 bookings per slot, up to 14 days ahead, cancel your own booking | `/book` |
| Live queue | Shows the number being served, your number and how many people are ahead; refreshes every 10 seconds | `/queue` |
| Vaccine schedule | Day 0, 3, 7 and 28 dose dates with an on-screen reminder | `/my-doses` |
| Staff dashboard | Check in, call next, finish visit, add walk-ins, start the vaccine course, mark doses given | `/staff` |
| FAQ chatbot | English and Filipino answers with a fixed emergency reply | `/faq`, `/api/chat` |
| Admin reports | Visits recorded, average times, dose completion, comparison with a baseline | `/admin` |

## Tech stack

- **Front end:** Next.js (App Router), React, TypeScript, Tailwind CSS and custom CSS (`app/globals.css`)
- **Back end and database:** Supabase (PostgreSQL, Authentication, Row Level Security, SQL functions and triggers) and a Next.js API route for the chatbot
- **Version control:** GitHub (`main`, `dev` and `feature/*` branches with pull requests)
- **Deployment:** Vercel (a preview link for every pull request, production from `main`)

## Project structure

```
app/
  page.tsx                 Home page
  layout.tsx               Layout and navigation
  globals.css              All styling
  login/ book/ queue/ my-doses/ faq/ staff/ admin/   One folder per page
  api/chat/route.ts        Chatbot server route
components/
  NavBar.tsx               Top navigation and log out
  Guard.tsx                Login and role check for protected pages
lib/
  supabase.ts              Supabase client
  helpers.ts               Types, dates and constants
  useProfile.ts            Current user and role
supabase/
  base_tables.sql          Tables, security policies and the is_staff() helper
  prototype.sql            Walk-ins, sign-up trigger, slot limit, queue and slot functions
```

## Running it locally

**You need:** Node.js (LTS), Git, and a free Supabase project.

1. Clone the repository and install packages:

   ```bash
   git clone https://github.com/Ahdamn513/animal-bite-center-system.git
   cd animal-bite-center-system
   npm install
   ```

2. Create a file named `.env.local` in the project root (see the table below).

3. Set up the database. In the Supabase dashboard, open **SQL Editor**, then run these two files in order, pasting each file's full contents into a new query:

   1. `supabase/base_tables.sql`
   2. `supabase/prototype.sql`

4. For testing, open **Authentication → Sign In / Providers → Email** and turn **Confirm email** off. Turn it back on for a real deployment.

5. Start the app and open http://localhost:3000:

   ```bash
   npm run dev
   ```

6. Create an account on the **Log in** page. To make yourself an admin, run this in the Supabase SQL Editor, using the email you signed up with:

   ```sql
   update public.profiles set role = 'admin'
     where contact = 'your-email@example.com';
   ```

   Refresh the app and the **Staff** and **Reports** pages appear. To create a staff account, use `role = 'staff'` instead.

### Environment variables

| Variable | Required | Where it runs | Notes |
|---|---|---|---|
| `NEXT_PUBLIC_SUPABASE_URL` | Yes | Browser and server | Your Supabase project URL |
| `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY` | Yes | Browser and server | Your Supabase publishable key (starts with `sb_publishable_`). Access is limited by Row Level Security |
| `AI_API_KEY` | No | Server only | Turns on the generative AI chatbot mode. Without it, the chatbot answers from its built-in FAQ |
| `AI_MODEL` | No | Server only | Chooses the AI model |
| `SUPABASE_SECRET_KEY` | No | Server only | Lets the chat route save chat logs. Never put `NEXT_PUBLIC_` in front of it |

`.env.local` is ignored by Git, so keys are never committed.

### Scripts

| Command | What it does |
|---|---|
| `npm run dev` | Start the development server |
| `npm run build` | Create a production build |
| `npm start` | Run the production build |
| `npm run lint` | Check the code with ESLint |

## Data model

| Table | Main columns | Relationships |
|---|---|---|
| `profiles` | `id`, `full_name`, `contact`, `role`, `created_at` | `id` links to Supabase Auth users |
| `appointments` | `id`, `patient_id`, `walk_in_name`, `slot_time`, `queue_number`, `status`, `arrived_at`, `called_at`, `finished_at` | `patient_id` links to `profiles`; either `patient_id` or `walk_in_name` is required |
| `vaccine_doses` | `id`, `patient_id`, `dose_number`, `scheduled_date`, `given_at` | `patient_id` links to `profiles` |
| `chat_logs` | `id`, `question`, `answer`, `created_at` | None (anonymous log for staff review) |

Appointment `status` is one of `booked`, `arrived`, `called`, `done` or `cancelled`.

**Database functions and triggers**

- `is_staff()` returns true for staff and admin users and is used by the security policies.
- A trigger creates a profile when someone signs up.
- A trigger rejects a sixth online booking for the same time slot.
- `queue_board()` returns today's queue numbers and statuses without names.
- `slot_counts(date)` returns how many bookings each slot has.

## Access control

Row Level Security is on for every table.

| Table | Patients | Staff and admins |
|---|---|---|
| `profiles` | Create and read their own row | Read all rows |
| `appointments` | Book, read and cancel their own rows | Read all rows, add walk-ins, update |
| `vaccine_doses` | Read their own rows | Read all rows, create and update |
| `chat_logs` | No access | Read |

## Deployment

The project is deployed on Vercel and connected to this repository. Every pull request gets a preview link, and merging into `main` deploys to production. Add `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY` under **Settings → Environment Variables** in Vercel, then redeploy.

**Note:** Supabase pauses free projects after about a week of low activity. If the site shows "Failed to fetch", open the Supabase dashboard and click **Resume project**.

## Chatbot modes

- **FAQ mode (default):** answers first-aid, booking, schedule and "what to bring" questions in English or Filipino. Questions about a bite to the face or head, heavy bleeding or a sick animal always get a fixed reply telling the person to go to the center now.
- **AI mode (optional):** when `AI_API_KEY` is set, the server route sends the question to a generative AI API with a safety prompt. The key stays on the server. Emergency questions never go to the AI.

## Known limitations

- Reminders are shown on screen only. Email and SMS reminders are not built.
- The queue refreshes every 10 seconds instead of updating instantly.
- Cancelled bookings are kept as records with the status `cancelled`.
- The slot limit (5 per slot) and opening hours are set in the code and SQL, not in an admin screen.

## AI-assisted development

AI tools were used during development and are documented in the project documentation, with prompt records, an evaluation of each response and what the team changed.