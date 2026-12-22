# Carnet de bord PHENO&CO

Ce carnet est le mode d'emploi de tout le système PHENO&CO, en français simple.
Il dit ce qui existe, où ça se trouve, à quoi ça sert et quel interrupteur le contrôle.
**On le complète à chaque nouvelle fonctionnalité** (date + une ligne).

---

## 1. Les 4 morceaux du système

| Morceau | Adresse | Pour qui | Code (GitHub juvenalfabien-afk) |
|---|---|---|---|
| **Site de réservation** | [phenoandco.netlify.app](https://phenoandco.netlify.app) | les clients | dépôt `phenoandco-site-APP` |
| **Hub client (icône PHENO&CO)** + carte de fidélité | [phenoandco-carte.netlify.app](https://phenoandco-carte.netlify.app) | les clients | dépôt du hub |
| **Pheno Pro** (dashboard du gérant) | [dashboard-phenoandco.netlify.app](https://dashboard-phenoandco.netlify.app) | Pheno | **ce dépôt** (`index.html`, `fidelite.html`) |
| **Base de données** Supabase « PHENO&Co PHENO & COMPANY » | projet `ebqxrrnezngpvewvlupr` (compte phenoandco@gmail.com) | les 3 applis | dossier [`base-de-donnees/`](base-de-donnees/) |

Toutes les applis lisent et écrivent dans **la même base**. Un changement fait dans Pheno Pro (photo, tarif, texte) apparaît sur le site dès qu'on appuie sur **Enregistrer**, sans publication.
Chaque envoi sur GitHub publie automatiquement l'appli sur Netlify.

Ancien site encore en service : **phenoandco.com** (WordPress + Bookly, hébergé par le développeur chez Hostinger). Le RDV y arrive aussi dans le Google Agenda reservation.phenoandco@gmail.com.

---

## 2. Pheno Pro — les écrans du menu

| Écran | À quoi il sert |
|---|---|
| Accueil | résumé du jour |
| Agenda | les RDV du site |
| Annulations | les RDV annulés (pastille) |
| Messagerie carte | les messages des clients, messages groupés, bouton pour fermer la messagerie de tous |
| Clients | la base clients |
| Carte de fidélité client | chercher un client, tamponner sans scanner, encaisser (espèces / SumUp), **supprimer un doublon** |
| **Côté gérant Hub** | tout ce que le client voit dans le hub : photos du catalogue, tarifs affichés, textes, horaires (les mêmes que l'écran Horaires), liens. Interrupteurs pour cacher tarifs, catalogue et horaires |
| Caisse | encaissements et dépenses |
| Statistiques | chiffres |
| Relances | clients à faire revenir |
| Avis Google | demandes d'avis |
| Location de fauteuils | Formule Liberté / Partenaire |
| Vacances et fermetures | jours fermés |
| Horaires | horaires d'ouverture |
| Messages | modèles de messages |
| Site & SEO | textes de l'accueil, galerie « Nos coupes parlent », référencement Google |
| Parcours & tarifs | parcours de réservation : coiffures, formules, options, prix, tarif fidèle |
| **Photos du site** | photos du catalogue Homme / Femme / Enfant et de la galerie : remplacer, renommer, afficher / cacher, supprimer |
| Apparence | couleurs, fond de l'accueil |
| Réglages (en bas) | interrupteurs généraux : réservations du nouveau site, bouton dans le hub, mode test, notifications d'agenda… |

---

## 3. Règles du salon inscrites dans le système

- Carte de fidélité : **9 coupes payées = la 10e offerte**. Roue au **3e tampon**. 1 tampon par jour maximum.
- Coupe offerte valable **15 jours**. Expirée = perdue, la carte repart à zéro (message automatique au client).
- Rien n'est compté (tampon, chiffre d'affaires) **si le client n'a pas payé**.
- Accès à la carte : **numéro de téléphone seul** (code PIN abandonné le 06/11/2026).
- Réservation : jusqu'à la veille 23h59, le jour même ouvert à la main ; **2 personnes par créneau**.
- Client « historique » (inscrit avant le 01/09/2026) : tarif fidèle sur la coupe seule.

---

## 4. Journal des ajouts

| Date | Ajout | Où |
|---|---|---|
| 18/10/2026 | Nouvelle carte de fidélité avec roue (remplace l'ancienne 6 coupes) | hub + base |
| 31/10/2026 | Prochain RDV dans la carte, annulation, ajout à l'agenda | hub |
| 05/11/2026 | Messagerie salon ↔ clients + notifications | hub + Pheno Pro |
| 06/12/2026 | Tampon en libre-service (QR du comptoir) | hub + Pheno Pro |
| 16/12/2026 | Bouton **Supprimer ce profil (doublon)** avec transfert de l'historique vers le profil gardé (fonction `pro_client_delete`) | Pheno Pro › Carte de fidélité client |
| 19/12/2026 | Interrupteur **Réservations** (pause du nouveau site) | Pheno Pro › menu |
| 21/12/2026 | Écran **Photos du site** : remplacer / renommer / afficher-cacher / supprimer les coiffures, galerie de l'accueil | Pheno Pro › Photos du site |
| 21/12/2026 | Dossier `base-de-donnees/` + ce carnet | GitHub |
| 21/12/2026 | Pheno Pro se met à jour tout seul : nouvelle version détectée automatiquement, rechargée au retour dans l'appli si aucune saisie n'est en cours (sinon bandeau « Actualiser ») | Pheno Pro |
| 21/12/2026 | Bouton **Se déconnecter** + interrupteur **Mot de passe à chaque ouverture** (réglage propre au téléphone), en bas du menu | Pheno Pro |
| 21/12/2026 | **Cadrage des photos** (glisser + zoom + Recentrer) : coiffures et galerie dans Photos du site, bouton « Cadrer » dans Site & SEO (galerie, histoire, trouver). Le site applique le cadrage (`frames` dans le contenu du site) | Pheno Pro + site |
| 22/12/2026 | **Nouveau hub** (Déjà client en haut, rubriques Tarifs / Catalogue / Horaires qui s'ouvrent) + écran **Côté gérant Hub**. Contenu dans `site_content.content.hub`, horaires lus dans `salons.opening_hours`. Aucun changement de la base | hub + Pheno Pro |

## 5. En préparation
- Carte dans le **Wallet** (Google gratuit, Apple ~99 €/an) — maquette validée le 21/12/2026.
- Relance automatique « ça fait X semaines » avec interrupteur.
- Photo de la coupe choisie dans le RDV (Pheno Pro + carte du client).
- Bascule de phenoandco.com vers le nouveau site (redirection par le développeur, ancien site gardé en secours).

---

## 6. Règles de travail (pour tout développeur)
1. **Jamais de SQL collé à la main sans trace** : chaque changement de la base passe par une migration Supabase nommée, puis est noté dans ce carnet.
2. Toute nouvelle fonctionnalité a son **interrupteur activer / désactiver** dans Pheno Pro.
3. Le gérant voit une **maquette** avant tout changement d'écran.
4. On regroupe les changements en **une seule publication** (chaque envoi sur GitHub = une publication Netlify).
5. Aucun secret (clé, mot de passe) dans le code ni dans ce dépôt : ils restent dans Supabase (coffre « vault » et secrets des fonctions Edge).
