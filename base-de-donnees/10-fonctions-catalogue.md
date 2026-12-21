# Catalogue des fonctions de la base (106 fonctions, au 21/12/2026)

Chaque fonction de la base Supabase, avec son rôle en une ligne.
Toutes tournent en « security definer » avec `search_path = ''` : elles vérifient elles-mêmes qui appelle.

**Copie complète du code :** une commande suffit à un développeur pour exporter le code exact de toutes ces fonctions depuis la base en ligne :

```
supabase db dump --project-ref ebqxrrnezngpvewvlupr --schema public -f base-de-donnees/schema-complet.sql
```

(à lancer avec le Supabase CLI, connecté au compte phenoandco@gmail.com). Le fichier `schema-complet.sql` obtenu doit être ajouté ici à chaque grosse évolution.

## Règle de nommage

| Début du nom | Qui l'utilise | Sécurité |
|---|---|---|
| `card_…` | le hub / la carte de fidélité du client | clé de session du client (`p_key`) ou lien unique |
| `site_…` | le site de réservation | slug du salon, données publiques limitées |
| `pro_…` | Pheno Pro (dashboard du gérant) | gérant connecté, vérifié par `_my_salon()` / `is_salon_owner()` |
| `_…` | outils internes appelés par les autres fonctions | jamais appelées directement par une appli |
| `on_… / …_notify` | déclencheurs automatiques | — |

## Outils internes
- `_broadcast_pick`, `_broadcast_targets` : choisissent les destinataires d'un message groupé (exclut bloqués, cartes test, refus promo).
- `_expire_rewards` : passe en « expirée » les coupes offertes de plus de 15 jours et prévient le client par message.
- `_h` : empreinte SHA-256 (on ne stocke jamais une clé en clair).
- `_link_new` : crée un lien à usage unique (connexion, PIN, passage d'appareil) et envoie l'e-mail si besoin.
- `_mail_hint`, `_mail_ok` : masquent / vérifient une adresse e-mail.
- `_msg_notify`, `_msg_notify_staff` : envoient la notification push (client ou gérant) quand un message arrive.
- `_my_salon` : renvoie le salon du gérant connecté.
- `_pin_ok`, `_rand` : contrôle d'un code PIN, génération de clés aléatoires.
- `_session_client`, `_session_new` : retrouvent / créent la session d'un client (carte ouverte sur son téléphone).
- `_test_on`, `_test_reset` : mode test (carte de test) et remise à zéro.

## Carte de fidélité et hub (client)
- `add_stamp` : ajoute un tampon (1 par jour, roue au 3e, coupe offerte au 9e, nouveau cycle ensuite).
- `card_create`, `card_open`, `card_signup`, `card_setup_nomail` : création / ouverture de carte par numéro de téléphone.
- `card_get`, `card_get_k` : tout le contenu de la carte (tampons, récompenses, historique, messagerie).
- `card_login`, `card_logout`, `card_magic`, `card_handoff`, `card_upgrade` : connexion du client et passage d'un appareil à l'autre.
- `card_forgot`, `card_set_pin`, `card_pin_reset` : ancien code PIN (désactivé depuis le 06/11/2026, conservé).
- `card_consent` : accepte / refuse les messages promo.
- `card_msgs`, `card_msg_send`, `card_unread` : messagerie côté client.
- `card_push_save`, `card_push_off`, `card_push_status` : notifications du téléphone du client.
- `card_rdv`, `card_rdv_k`, `card_rdv_cancel`, `card_rdv_cancel_k` : prochain RDV affiché dans la carte, annulation.
- `card_self_stamp` : tampon en libre-service avec le QR du comptoir (horaires + position du salon).
- `card_spin`, `card_spin_k` : la roue.
- `card_test_action` : actions de la carte de test (tamponner, roue, remise à zéro).
- `card_mail_payload` : contenu des e-mails de la carte.
- `redeem_reward` : utilisation d'une récompense (coupe offerte, boisson…).

## Site de réservation
- `site_availability` : créneaux libres (horaires, fermetures, 2 personnes par créneau).
- `site_book` : enregistre une réservation.
- `site_content_get` : textes, photos et tarifs du site (modifiés depuis Pheno Pro).
- `site_login`, `site_me`, `site_me_k` : reconnaissance du client (« Déjà client ? »).
- `client_is_fidele`, `client_last_visit` : tarif fidèle et dernière visite.
- `hub_settings` : réglages du hub (boutons affichés ou non).
- `salon_day_hours` : horaires d'un jour donné.
- `rdv_mail_link`, `rdv_mail_mark`, `rdv_mail_notify`, `rdv_mail_payload` : e-mails de confirmation / annulation de RDV.
- `agenda_feed` : flux d'agenda privé (Google Agenda / Calendrier iPhone).
- `appointment_stamp_cancel` : note la date d'annulation d'un RDV.
- `review_due`, `client_mail_mark` : demandes d'avis Google et relances par e-mail.

## Pheno Pro (gérant)
- `pro_add_stamp` : tamponner à la main depuis la fiche client.
- `pro_scan` : scanner le QR d'un client.
- `pro_client_delete` : **supprimer un doublon** et transférer son historique (passages, encaissements, RDV) sur le profil gardé — ajouté le 16/12/2026.
- `pro_client_set_historique` : marquer un client « historique » (tarif fidèle).
- `pro_set_no_marketing`, `pro_pin_reset` : préférences et ancien PIN d'un client.
- `pro_msg_send`, `pro_msg_thread`, `pro_msg_inbox`, `pro_msg_block` : messagerie côté gérant.
- `pro_msg_broadcast`, `pro_msg_broadcast_pick`, `pro_msg_count`, `pro_msg_count_pick` : messages groupés.
- `pro_msg_set_open` : ouvrir / fermer la messagerie de tout le monde.
- `pro_reward_msg_set` : message automatique quand une coupe offerte expire.
- `pro_open_today` : ouvrir la réservation le jour même.
- `pro_counter_code`, `pro_counter_qr` : QR du comptoir (tampon libre-service).
- `pro_set_salon_geo`, `pro_set_salon_position` : position GPS du salon.
- `pro_set_setting` : interrupteurs et réglages du dashboard.
- `pro_site_save` : enregistre les textes / photos / tarifs du site (écrans Site & SEO, Parcours & tarifs, Photos du site, Apparence).
- `pro_test_mode`, `pro_test_reset` : mode test.
- `pro_push_save`, `pro_push_off`, `push_gone`, `push_key`, `msg_push_payload`, `msg_mail_mark` : notifications du gérant.
- `pro_relance_list` : liste des clients à relancer.

## Sécurité et déclencheurs
- `is_salon_member`, `is_salon_owner`, `my_client_ids` : utilisées par les règles de sécurité (fichier 02).
- `norm_phone` : met les numéros au même format (+33…), base de la détection des doublons.
- `on_auth_user_created` : relie un nouveau compte gérant à son salon.
- `on_payment_add_stamp` : un encaissement payé ajoute le tampon.
- `on_reward_set_expiry` : fixe la date limite de la coupe offerte.
