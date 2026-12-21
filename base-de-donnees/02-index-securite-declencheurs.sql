-- PHENO&CO · Index, règles de sécurité (RLS), déclencheurs et tâches automatiques. Export du 21/12/2026.

-- ═════ INDEX (accélèrent les recherches) ═════
CREATE INDEX appointments_client_id_idx ON public.appointments USING btree (client_id);
CREATE INDEX appointments_salon_id_starts_at_idx ON public.appointments USING btree (salon_id, starts_at);
CREATE INDEX appointments_salon_start ON public.appointments USING btree (salon_id, starts_at); -- doublon du précédent, sans gravité
CREATE INDEX chair_rentals_salon_id_starts_at_idx ON public.chair_rentals USING btree (salon_id, starts_at);
CREATE INDEX client_links_client ON public.client_links USING btree (client_id, created_at);
CREATE INDEX client_sessions_client ON public.client_sessions USING btree (client_id);
CREATE INDEX clients_auth_user_id_idx ON public.clients USING btree (auth_user_id);
CREATE UNIQUE INDEX clients_public_token_key ON public.clients USING btree (public_token);
CREATE INDEX clients_salon_id_email_idx ON public.clients USING btree (salon_id, email);
CREATE INDEX clients_salon_id_idx ON public.clients USING btree (salon_id);
CREATE UNIQUE INDEX clients_scan_token_key ON public.clients USING btree (scan_token);
CREATE INDEX closures_salon_dates ON public.closures USING btree (salon_id, date_from, date_to);
CREATE INDEX expenses_salon_id_spent_at_idx ON public.expenses USING btree (salon_id, spent_at);
CREATE INDEX loyalty_events_client_id_created_at_idx ON public.loyalty_events USING btree (client_id, created_at DESC);
CREATE INDEX messages_client ON public.messages USING btree (client_id, created_at DESC);
CREATE INDEX messages_salon ON public.messages USING btree (salon_id, created_at DESC);
CREATE INDEX payments_client_id_idx ON public.payments USING btree (client_id);
CREATE INDEX payments_salon_id_paid_at_idx ON public.payments USING btree (salon_id, paid_at);
CREATE INDEX rewards_client_id_idx ON public.rewards USING btree (client_id);
CREATE INDEX salon_members_user_id_idx ON public.salon_members USING btree (user_id);
CREATE INDEX services_salon_id_idx ON public.services USING btree (salon_id);
CREATE INDEX staff_salon_id_idx ON public.staff USING btree (salon_id);

-- ═════ SÉCURITÉ (RLS) ═════
-- Principe : le gérant connecté (membre du salon) voit et modifie les données de SON salon.
-- Les clients n'accèdent jamais directement aux tables : ils passent par les fonctions card_* / site_* (fichiers 10-fonctions).
-- Tables sans règle = fermées à tout accès direct (client_sessions, client_links, push_subscriptions,
-- staff_push_subscriptions, site_content, agenda_keys) : seules les fonctions sécurisées y touchent.
create policy appt_self_read on public.appointments as PERMISSIVE for SELECT to authenticated using ((client_id IN ( SELECT my_client_ids() AS my_client_ids)));
create policy appt_staff_all on public.appointments as PERMISSIVE for ALL to authenticated using (is_salon_member(salon_id)) with check (is_salon_member(salon_id));
create policy chair_staff_all on public.chair_rentals as PERMISSIVE for ALL to authenticated using (is_salon_member(salon_id)) with check (is_salon_member(salon_id));
create policy clients_self_read on public.clients as PERMISSIVE for SELECT to authenticated using ((auth_user_id = ( SELECT auth.uid() AS uid)));
create policy clients_staff_all on public.clients as PERMISSIVE for ALL to authenticated using (is_salon_member(salon_id)) with check (is_salon_member(salon_id));
create policy closures_staff_all on public.closures as PERMISSIVE for ALL to authenticated using (is_salon_member(salon_id)) with check (is_salon_member(salon_id));
create policy expenses_staff_all on public.expenses as PERMISSIVE for ALL to authenticated using (is_salon_member(salon_id)) with check (is_salon_member(salon_id));
create policy cards_self_read on public.loyalty_cards as PERMISSIVE for SELECT to authenticated using ((client_id IN ( SELECT my_client_ids() AS my_client_ids)));
create policy cards_staff_all on public.loyalty_cards as PERMISSIVE for ALL to authenticated using (is_salon_member(salon_id)) with check (is_salon_member(salon_id));
create policy events_self_read on public.loyalty_events as PERMISSIVE for SELECT to authenticated using ((client_id IN ( SELECT my_client_ids() AS my_client_ids)));
create policy events_staff_all on public.loyalty_events as PERMISSIVE for ALL to authenticated using (is_salon_member(salon_id)) with check (is_salon_member(salon_id));
create policy broadcasts_staff_all on public.message_broadcasts as PERMISSIVE for ALL to authenticated using (is_salon_member(salon_id)) with check (is_salon_member(salon_id));
create policy messages_staff_all on public.messages as PERMISSIVE for ALL to authenticated using (is_salon_member(salon_id)) with check (is_salon_member(salon_id));
create policy payments_staff_all on public.payments as PERMISSIVE for ALL to authenticated using (is_salon_member(salon_id)) with check (is_salon_member(salon_id));
create policy rewards_self_read on public.rewards as PERMISSIVE for SELECT to authenticated using ((client_id IN ( SELECT my_client_ids() AS my_client_ids)));
create policy rewards_staff_all on public.rewards as PERMISSIVE for ALL to authenticated using (is_salon_member(salon_id)) with check (is_salon_member(salon_id));
create policy invites_owner_all on public.salon_invites as PERMISSIVE for ALL to authenticated using (is_salon_owner(salon_id)) with check (is_salon_owner(salon_id));
create policy members_owner_write on public.salon_members as PERMISSIVE for ALL to authenticated using (is_salon_owner(salon_id)) with check (is_salon_owner(salon_id));
create policy members_self_read on public.salon_members as PERMISSIVE for SELECT to authenticated using (((user_id = ( SELECT auth.uid() AS uid)) OR is_salon_owner(salon_id)));
create policy salons_owner_update on public.salons as PERMISSIVE for UPDATE to authenticated using (is_salon_owner(id)) with check (is_salon_owner(id));
create policy salons_public_read on public.salons as PERMISSIVE for SELECT to anon, authenticated using (true);
create policy services_public_read on public.services as PERMISSIVE for SELECT to anon, authenticated using (active);
create policy services_staff_all on public.services as PERMISSIVE for ALL to authenticated using (is_salon_member(salon_id)) with check (is_salon_member(salon_id));
create policy staff_staff_all on public.staff as PERMISSIVE for ALL to authenticated using (is_salon_member(salon_id)) with check (is_salon_member(salon_id));

-- Photos du site (dossier de stockage « site-photos », public en lecture) : seul le gérant ajoute / modifie / supprime.
create policy site_photos_ajout_gerant on storage.objects as PERMISSIVE for INSERT to authenticated with check (((bucket_id = 'site-photos'::text) AND (EXISTS ( SELECT 1 FROM salon_members m WHERE ((m.user_id = auth.uid()) AND (m.role = 'owner'::text) AND ((m.salon_id)::text = (storage.foldername(objects.name))[1]))))));
create policy site_photos_modif_gerant on storage.objects as PERMISSIVE for UPDATE to authenticated using (((bucket_id = 'site-photos'::text) AND (EXISTS ( SELECT 1 FROM salon_members m WHERE ((m.user_id = auth.uid()) AND (m.role = 'owner'::text) AND ((m.salon_id)::text = (storage.foldername(objects.name))[1]))))));
create policy site_photos_suppr_gerant on storage.objects as PERMISSIVE for DELETE to authenticated using (((bucket_id = 'site-photos'::text) AND (EXISTS ( SELECT 1 FROM salon_members m WHERE ((m.user_id = auth.uid()) AND (m.role = 'owner'::text) AND ((m.salon_id)::text = (storage.foldername(objects.name))[1]))))));

-- ═════ DÉCLENCHEURS (actions automatiques quand une ligne change) ═════
CREATE TRIGGER appointment_stamp_cancel BEFORE UPDATE OF status ON public.appointments FOR EACH ROW EXECUTE FUNCTION appointment_stamp_cancel();  -- RDV annulé → retire le tampon lié
CREATE TRIGGER rdv_mail_after_cancel AFTER UPDATE OF status ON public.appointments FOR EACH ROW EXECUTE FUNCTION rdv_mail_notify();             -- e-mail d'annulation
CREATE TRIGGER rdv_mail_after_insert AFTER INSERT ON public.appointments FOR EACH ROW EXECUTE FUNCTION rdv_mail_notify();                       -- e-mail de confirmation
CREATE TRIGGER messages_notify AFTER INSERT ON public.messages FOR EACH ROW WHEN (((new.sender = 'salon'::text) AND (new.broadcast_id IS NULL))) EXECUTE FUNCTION _msg_notify();   -- notif au client
CREATE TRIGGER messages_notify_staff AFTER INSERT ON public.messages FOR EACH ROW WHEN ((new.sender = 'client'::text)) EXECUTE FUNCTION _msg_notify_staff();                     -- notif au gérant
CREATE TRIGGER payments_add_stamp AFTER INSERT ON public.payments FOR EACH ROW EXECUTE FUNCTION on_payment_add_stamp();   -- encaissement → tampon
CREATE TRIGGER rewards_set_expiry BEFORE INSERT ON public.rewards FOR EACH ROW EXECUTE FUNCTION on_reward_set_expiry();    -- coupe offerte : date limite (15 jours)

-- ═════ TÂCHES AUTOMATIQUES (pg_cron) ═════
-- avis-google-quotidien   : tous les jours à 9h30 (UTC) → fonction Edge « client-mail » (kind = avis), demande d'avis Google
--   select net.http_post(url := 'https://ebqxrrnezngpvewvlupr.supabase.co/functions/v1/client-mail', headers := '{"Content-Type":"application/json"}'::jsonb, body := '{"kind":"avis"}'::jsonb)
-- coupe-offerte-expiration : tous les jours à 7h07 (UTC) → select public._expire_rewards()

-- Extensions utilisées : plpgsql, pg_stat_statements, uuid-ossp, pgcrypto, supabase_vault, pg_net, pg_cron
-- Stockage : dossier « site-photos »
