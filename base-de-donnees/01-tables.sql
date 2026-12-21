-- PHENO&CO · Base Supabase « PHENO&Co PHENO & COMPANY » (projet ebqxrrnezngpvewvlupr)
-- Copie de la structure des tables, exportée le 21/12/2026.
-- Ordre de lecture : 01-tables → 02-index → 03-securite (RLS) → 04-declencheurs → 05-taches-auto → 10-fonctions-*.
-- Ces fichiers décrivent la base ; ils ne contiennent aucune donnée client ni aucun secret.

create table public.salons (
  id uuid default gen_random_uuid() not null,
  slug text not null,
  name text not null,
  logo_url text,
  color_primary text default '#0B1629'::text,
  color_accent text default '#C9A84C'::text,
  address text,
  phone text,
  whatsapp text,
  timezone text default 'Europe/Paris'::text not null,
  opening_hours jsonb default '{}'::jsonb not null,
  loyalty_card_size integer default 10 not null,
  loyalty_wheel_at integer[] default '{3,6}'::integer[] not null,
  settings jsonb default '{}'::jsonb not null,
  created_at timestamp with time zone default now() not null,
  reward_valid_days integer default 15 not null,
  owner_email text,
  constraint salons_slug_key UNIQUE (slug),
  constraint salons_pkey PRIMARY KEY (id),
  constraint salons_loyalty_card_size_check CHECK (((loyalty_card_size >= 3) AND (loyalty_card_size <= 30))),
  constraint salons_reward_valid_days_check CHECK (((reward_valid_days >= 1) AND (reward_valid_days <= 365)))
);
alter table public.salons enable row level security;

create table public.salon_members (
  salon_id uuid not null,
  user_id uuid not null,
  role text default 'staff'::text not null,
  created_at timestamp with time zone default now() not null,
  constraint salon_members_pkey PRIMARY KEY (salon_id, user_id),
  constraint salon_members_salon_id_fkey FOREIGN KEY (salon_id) REFERENCES salons(id) ON DELETE CASCADE,
  constraint salon_members_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE,
  constraint salon_members_role_check CHECK ((role = ANY (ARRAY['owner'::text, 'staff'::text])))
);
alter table public.salon_members enable row level security;

create table public.salon_invites (
  salon_id uuid not null,
  email text not null,
  role text default 'staff'::text not null,
  created_at timestamp with time zone default now() not null,
  constraint salon_invites_pkey PRIMARY KEY (salon_id, email),
  constraint salon_invites_salon_id_fkey FOREIGN KEY (salon_id) REFERENCES salons(id) ON DELETE CASCADE,
  constraint salon_invites_role_check CHECK ((role = ANY (ARRAY['owner'::text, 'staff'::text])))
);
alter table public.salon_invites enable row level security;

create table public.staff (
  id uuid default gen_random_uuid() not null,
  salon_id uuid not null,
  user_id uuid,
  name text not null,
  commission_pct numeric(5,2),
  active boolean default true not null,
  created_at timestamp with time zone default now() not null,
  constraint staff_pkey PRIMARY KEY (id),
  constraint staff_salon_id_fkey FOREIGN KEY (salon_id) REFERENCES salons(id) ON DELETE CASCADE,
  constraint staff_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE SET NULL,
  constraint staff_commission_pct_check CHECK (((commission_pct >= (0)::numeric) AND (commission_pct <= (100)::numeric)))
);
alter table public.staff enable row level security;

create table public.services (
  id uuid default gen_random_uuid() not null,
  salon_id uuid not null,
  category text default 'Homme'::text not null,
  name text not null,
  price_cents integer default 0 not null,
  price_from boolean default false not null,
  duration_min integer default 30 not null,
  counts_for_loyalty boolean default true not null,
  active boolean default true not null,
  sort_order integer default 0 not null,
  created_at timestamp with time zone default now() not null,
  constraint services_pkey PRIMARY KEY (id),
  constraint services_salon_id_fkey FOREIGN KEY (salon_id) REFERENCES salons(id) ON DELETE CASCADE,
  constraint services_duration_min_check CHECK ((duration_min > 0)),
  constraint services_price_cents_check CHECK ((price_cents >= 0))
);
alter table public.services enable row level security;

create table public.clients (
  id uuid default gen_random_uuid() not null,
  salon_id uuid not null,
  first_name text,
  last_name text,
  phone text,
  email text,
  auth_user_id uuid,
  notes text,
  tags text[] default '{}'::text[] not null,
  registered_at timestamp with time zone default now(),
  legacy jsonb default '{}'::jsonb not null,
  no_show_count integer default 0 not null,
  created_at timestamp with time zone default now() not null,
  public_token uuid default gen_random_uuid() not null,
  relance_at timestamp with time zone,
  relance_for date,
  review_asked_at timestamp with time zone,
  no_marketing boolean default false not null,
  pin_hash text,
  pin_set_at timestamp with time zone,
  pin_fails integer default 0 not null,
  pin_locked_until timestamp with time zone,
  scan_token uuid default gen_random_uuid() not null,
  msg_blocked boolean default false not null,
  historique boolean default false not null,
  is_test boolean default false not null,
  constraint clients_salon_id_phone_key UNIQUE (salon_id, phone),
  constraint clients_pkey PRIMARY KEY (id),
  constraint clients_auth_user_id_fkey FOREIGN KEY (auth_user_id) REFERENCES auth.users(id) ON DELETE SET NULL,
  constraint clients_salon_id_fkey FOREIGN KEY (salon_id) REFERENCES salons(id) ON DELETE CASCADE
);
alter table public.clients enable row level security;

create table public.client_sessions (
  id uuid default gen_random_uuid() not null,
  client_id uuid not null,
  key_hash text not null,
  device text,
  created_at timestamp with time zone default now() not null,
  last_seen timestamp with time zone default now() not null,
  revoked_at timestamp with time zone,
  constraint client_sessions_key_hash_key UNIQUE (key_hash),
  constraint client_sessions_pkey PRIMARY KEY (id),
  constraint client_sessions_client_id_fkey FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE CASCADE
);
alter table public.client_sessions enable row level security;

create table public.client_links (
  id uuid default gen_random_uuid() not null,
  client_id uuid not null,
  token_hash text not null,
  purpose text not null,
  expires_at timestamp with time zone not null,
  used_at timestamp with time zone,
  mailed_at timestamp with time zone,
  created_at timestamp with time zone default now() not null,
  constraint client_links_token_hash_key UNIQUE (token_hash),
  constraint client_links_pkey PRIMARY KEY (id),
  constraint client_links_client_id_fkey FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE CASCADE,
  constraint client_links_purpose_check CHECK ((purpose = ANY (ARRAY['login'::text, 'pin'::text, 'handoff'::text])))
);
alter table public.client_links enable row level security;

create table public.appointments (
  id uuid default gen_random_uuid() not null,
  salon_id uuid not null,
  client_id uuid,
  staff_id uuid,
  service_id uuid,
  starts_at timestamp with time zone not null,
  ends_at timestamp with time zone,
  status text default 'scheduled'::text not null,
  estimated_cents integer,
  details jsonb default '{}'::jsonb not null,
  source text default 'site'::text not null,
  created_at timestamp with time zone default now() not null,
  constraint appointments_pkey PRIMARY KEY (id),
  constraint appointments_client_id_fkey FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE SET NULL,
  constraint appointments_salon_id_fkey FOREIGN KEY (salon_id) REFERENCES salons(id) ON DELETE CASCADE,
  constraint appointments_service_id_fkey FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE SET NULL,
  constraint appointments_staff_id_fkey FOREIGN KEY (staff_id) REFERENCES staff(id) ON DELETE SET NULL,
  constraint appointments_estimated_cents_check CHECK ((estimated_cents >= 0)),
  constraint appointments_source_check CHECK ((source = ANY (ARRAY['site'::text, 'salon'::text, 'phone'::text, 'whatsapp'::text]))),
  constraint appointments_status_check CHECK ((status = ANY (ARRAY['scheduled'::text, 'done'::text, 'cancelled'::text, 'no_show'::text])))
);
alter table public.appointments enable row level security;

create table public.payments (
  id uuid default gen_random_uuid() not null,
  salon_id uuid not null,
  client_id uuid,
  appointment_id uuid,
  staff_id uuid,
  service_id uuid,
  label text not null,
  amount_cents integer not null,
  cash_cents integer default 0 not null,
  card_cents integer default 0 not null,
  method text not null,
  counts_for_loyalty boolean default true not null,
  paid_at timestamp with time zone default now() not null,
  voided boolean default false not null,
  created_at timestamp with time zone default now() not null,
  constraint payments_pkey PRIMARY KEY (id),
  constraint payments_appointment_id_fkey FOREIGN KEY (appointment_id) REFERENCES appointments(id) ON DELETE SET NULL,
  constraint payments_client_id_fkey FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE SET NULL,
  constraint payments_salon_id_fkey FOREIGN KEY (salon_id) REFERENCES salons(id) ON DELETE CASCADE,
  constraint payments_service_id_fkey FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE SET NULL,
  constraint payments_staff_id_fkey FOREIGN KEY (staff_id) REFERENCES staff(id) ON DELETE SET NULL,
  constraint payments_amount_cents_check CHECK ((amount_cents > 0)),
  constraint payments_card_cents_check CHECK ((card_cents >= 0)),
  constraint payments_cash_cents_check CHECK ((cash_cents >= 0)),
  constraint payments_check CHECK (((cash_cents + card_cents) = amount_cents)),
  constraint payments_method_check CHECK ((method = ANY (ARRAY['cash'::text, 'card'::text, 'mixed'::text, 'transfer'::text])))
);
alter table public.payments enable row level security;

create table public.expenses (
  id uuid default gen_random_uuid() not null,
  salon_id uuid not null,
  amount_cents integer not null,
  reason text not null,
  note text,
  method text default 'cash'::text not null,
  spent_at timestamp with time zone default now() not null,
  created_at timestamp with time zone default now() not null,
  constraint expenses_pkey PRIMARY KEY (id),
  constraint expenses_salon_id_fkey FOREIGN KEY (salon_id) REFERENCES salons(id) ON DELETE CASCADE,
  constraint expenses_amount_cents_check CHECK ((amount_cents > 0)),
  constraint expenses_method_check CHECK ((method = ANY (ARRAY['cash'::text, 'transfer'::text, 'card'::text])))
);
alter table public.expenses enable row level security;

create table public.loyalty_cards (
  id uuid default gen_random_uuid() not null,
  salon_id uuid not null,
  client_id uuid not null,
  cycle integer default 1 not null,
  stamps integer default 0 not null,
  wheel_tokens integer default 0 not null,
  wheel_granted integer[] default '{}'::integer[] not null,
  total_visits integer default 0 not null,
  last_stamp_at timestamp with time zone,
  created_at timestamp with time zone default now() not null,
  constraint loyalty_cards_salon_id_client_id_key UNIQUE (salon_id, client_id),
  constraint loyalty_cards_pkey PRIMARY KEY (id),
  constraint loyalty_cards_client_id_fkey FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE CASCADE,
  constraint loyalty_cards_salon_id_fkey FOREIGN KEY (salon_id) REFERENCES salons(id) ON DELETE CASCADE,
  constraint loyalty_cards_stamps_check CHECK ((stamps >= 0)),
  constraint loyalty_cards_wheel_tokens_check CHECK ((wheel_tokens >= 0))
);
alter table public.loyalty_cards enable row level security;

create table public.loyalty_events (
  id uuid default gen_random_uuid() not null,
  salon_id uuid not null,
  client_id uuid not null,
  card_id uuid,
  kind text not null,
  payment_id uuid,
  stamp_no integer,
  cycle integer,
  detail jsonb default '{}'::jsonb not null,
  created_at timestamp with time zone default now() not null,
  constraint loyalty_events_pkey PRIMARY KEY (id),
  constraint loyalty_events_card_id_fkey FOREIGN KEY (card_id) REFERENCES loyalty_cards(id) ON DELETE CASCADE,
  constraint loyalty_events_client_id_fkey FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE CASCADE,
  constraint loyalty_events_payment_id_fkey FOREIGN KEY (payment_id) REFERENCES payments(id) ON DELETE SET NULL,
  constraint loyalty_events_salon_id_fkey FOREIGN KEY (salon_id) REFERENCES salons(id) ON DELETE CASCADE,
  constraint loyalty_events_kind_check CHECK ((kind = ANY (ARRAY['stamp'::text, 'bonus_stamp'::text, 'wheel_token'::text, 'wheel_spin'::text, 'reward'::text, 'redeem'::text])))
);
alter table public.loyalty_events enable row level security;

create table public.rewards (
  id uuid default gen_random_uuid() not null,
  salon_id uuid not null,
  client_id uuid not null,
  type text not null,
  label text not null,
  code text default ('PNC-'::text || upper(substr(md5((gen_random_uuid())::text), 1, 6))) not null,
  status text default 'available'::text not null,
  earned_at timestamp with time zone default now() not null,
  used_at timestamp with time zone,
  expires_at timestamp with time zone,
  constraint rewards_code_key UNIQUE (code),
  constraint rewards_pkey PRIMARY KEY (id),
  constraint rewards_client_id_fkey FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE CASCADE,
  constraint rewards_salon_id_fkey FOREIGN KEY (salon_id) REFERENCES salons(id) ON DELETE CASCADE,
  constraint rewards_status_check CHECK ((status = ANY (ARRAY['available'::text, 'used'::text, 'expired'::text])))
);
alter table public.rewards enable row level security;

create table public.message_broadcasts (
  id uuid default gen_random_uuid() not null,
  salon_id uuid not null,
  kind text not null,
  audience text not null,
  body text not null,
  recipients integer default 0 not null,
  created_by uuid default auth.uid(),
  created_at timestamp with time zone default now() not null,
  constraint message_broadcasts_pkey PRIMARY KEY (id),
  constraint message_broadcasts_salon_id_fkey FOREIGN KEY (salon_id) REFERENCES salons(id) ON DELETE CASCADE,
  constraint message_broadcasts_audience_check CHECK ((audience = ANY (ARRAY['all'::text, 'today'::text, 'week'::text, 'yesterday'::text, 'pick'::text]))),
  constraint message_broadcasts_body_check CHECK (((length(body) >= 1) AND (length(body) <= 1000))),
  constraint message_broadcasts_kind_check CHECK ((kind = ANY (ARRAY['annonce'::text, 'promo'::text])))
);
alter table public.message_broadcasts enable row level security;

create table public.messages (
  id uuid default gen_random_uuid() not null,
  salon_id uuid not null,
  client_id uuid not null,
  sender text not null,
  kind text default 'info'::text not null,
  quick text,
  body text not null,
  broadcast_id uuid,
  created_at timestamp with time zone default now() not null,
  read_at timestamp with time zone,
  seen_at timestamp with time zone,
  pushed_at timestamp with time zone,
  mailed_at timestamp with time zone,
  constraint messages_pkey PRIMARY KEY (id),
  constraint messages_broadcast_id_fkey FOREIGN KEY (broadcast_id) REFERENCES message_broadcasts(id) ON DELETE SET NULL,
  constraint messages_client_id_fkey FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE CASCADE,
  constraint messages_salon_id_fkey FOREIGN KEY (salon_id) REFERENCES salons(id) ON DELETE CASCADE,
  constraint messages_body_check CHECK (((length(body) >= 1) AND (length(body) <= 1000))),
  constraint messages_kind_check CHECK ((kind = ANY (ARRAY['info'::text, 'rdv'::text, 'annonce'::text, 'promo'::text, 'reply'::text]))),
  constraint messages_quick_check CHECK ((quick = ANY (ARRAY['ok'::text, 'move'::text, 'cancel'::text]))),
  constraint messages_sender_check CHECK ((sender = ANY (ARRAY['salon'::text, 'client'::text])))
);
alter table public.messages enable row level security;

create table public.push_subscriptions (
  id uuid default gen_random_uuid() not null,
  client_id uuid not null,
  endpoint text not null,
  p256dh text not null,
  auth text not null,
  created_at timestamp with time zone default now() not null,
  last_ok timestamp with time zone,
  constraint push_subscriptions_endpoint_key UNIQUE (endpoint),
  constraint push_subscriptions_pkey PRIMARY KEY (id),
  constraint push_subscriptions_client_id_fkey FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE CASCADE
);
alter table public.push_subscriptions enable row level security;

create table public.staff_push_subscriptions (
  id uuid default gen_random_uuid() not null,
  salon_id uuid not null,
  user_id uuid not null,
  endpoint text not null,
  p256dh text not null,
  auth text not null,
  created_at timestamp with time zone default now() not null,
  last_ok timestamp with time zone,
  constraint staff_push_subscriptions_endpoint_key UNIQUE (endpoint),
  constraint staff_push_subscriptions_pkey PRIMARY KEY (id),
  constraint staff_push_subscriptions_salon_id_fkey FOREIGN KEY (salon_id) REFERENCES salons(id) ON DELETE CASCADE
);
alter table public.staff_push_subscriptions enable row level security;

create table public.closures (
  id uuid default gen_random_uuid() not null,
  salon_id uuid not null,
  date_from date not null,
  date_to date not null,
  time_from time without time zone,
  time_to time without time zone,
  reason text default ''::text not null,
  created_at timestamp with time zone default now() not null,
  constraint closures_pkey PRIMARY KEY (id),
  constraint closures_salon_id_fkey FOREIGN KEY (salon_id) REFERENCES salons(id) ON DELETE CASCADE,
  constraint closures_check CHECK ((date_to >= date_from))
);
alter table public.closures enable row level security;

create table public.chair_rentals (
  id uuid default gen_random_uuid() not null,
  salon_id uuid not null,
  renter_name text not null,
  renter_phone text,
  formula text default 'liberte'::text not null,
  duration_kind text,
  pack text,
  starts_at timestamp with time zone not null,
  ends_at timestamp with time zone not null,
  amount_cents integer,
  status text default 'requested'::text not null,
  notes text,
  created_at timestamp with time zone default now() not null,
  seat smallint,
  constraint chair_rentals_pkey PRIMARY KEY (id),
  constraint chair_rentals_salon_id_fkey FOREIGN KEY (salon_id) REFERENCES salons(id) ON DELETE CASCADE,
  constraint chair_rentals_amount_cents_check CHECK ((amount_cents >= 0)),
  constraint chair_rentals_formula_check CHECK ((formula = ANY (ARRAY['liberte'::text, 'partenaire'::text]))),
  constraint chair_rentals_seat_check CHECK (((seat >= 1) AND (seat <= 9))),
  constraint chair_rentals_status_check CHECK ((status = ANY (ARRAY['requested'::text, 'confirmed'::text, 'cancelled'::text, 'done'::text])))
);
alter table public.chair_rentals enable row level security;

create table public.site_content (
  salon_id uuid not null,
  content jsonb default '{}'::jsonb not null,
  updated_at timestamp with time zone default now() not null,
  constraint site_content_pkey PRIMARY KEY (salon_id),
  constraint site_content_salon_id_fkey FOREIGN KEY (salon_id) REFERENCES salons(id) ON DELETE CASCADE
);
alter table public.site_content enable row level security;

create table public.agenda_keys (
  salon_id uuid not null,
  secret text default encode(gen_random_bytes(24), 'hex'::text) not null,
  created_at timestamp with time zone default now(),
  constraint agenda_keys_secret_key UNIQUE (secret),
  constraint agenda_keys_pkey PRIMARY KEY (salon_id),
  constraint agenda_keys_salon_id_fkey FOREIGN KEY (salon_id) REFERENCES salons(id) ON DELETE CASCADE
);
alter table public.agenda_keys enable row level security;
