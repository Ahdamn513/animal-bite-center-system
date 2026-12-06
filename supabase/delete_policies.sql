-- Delete rules for appointments. Run this AFTER prototype.sql.

-- Patients can delete their own CANCELLED bookings.
drop policy if exists "patients delete own cancelled bookings" on public.appointments;
create policy "patients delete own cancelled bookings"
  on public.appointments for delete
  using (patient_id = auth.uid() and status = 'cancelled');

-- Staff and admins can delete unfinished entries (booked, arrived or cancelled),
-- for example a walk-in added by mistake. Finished visits can never be deleted,
-- so the reports stay accurate.
drop policy if exists "staff delete unfinished entries" on public.appointments;
create policy "staff delete unfinished entries"
  on public.appointments for delete
  using (public.is_staff() and status in ('booked','arrived','cancelled'));
