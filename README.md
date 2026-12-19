# Table de campagne

Plateforme de jeu de rôle pour la campagne : fiches des personnages, table de jeu commune (scènes, PNJ, dialogues, lancers de d20), combat avec initiative, bestiaire, carnet et espace du MJ.

## Fichiers

- `table_de_campagne.html` : la source unique (HTML, CSS et JavaScript). C'est aussi le contenu de l'artifact claude.ai.
- `web/` : la version autonome, hors Claude. `web/index.html` est construit par `scripts/build.sh` à partir de la source ; `web/supabase-config.js` contient l'adresse du projet Supabase.
- `supabase/schema.sql` : base de données, droits, inscription sur invitation et dossier d'images, à exécuter une fois dans Supabase.
- `netlify.toml` : hébergement sur Netlify (dossier `web`).

## Deux façons de jouer

1. **Sur claude.ai** : l'artifact « Table de campagne », comme avant.
2. **En autonome** (Supabase), **sur invitation** : le MJ ajoute l'adresse d'un joueur dans « Joueurs invités » (espace Maître du jeu). Le joueur entre cette adresse sur l'écran de bienvenue, reçoit un lien de connexion et arrive à la table, sans mot de passe. Une adresse non invitée ne reçoit pas de lien, ne peut pas créer de compte, et la base lui refuse toutes les données. L'adresse listée comme MJ obtient l'espace Maître du jeu. Les cartes et portraits envoyés par le MJ vont dans le dossier d'images Supabase.

Sans configuration, `web/index.html` tourne en aperçu local (rien n'est enregistré).

## Mise en route de la version autonome

1. **Projet** : sur https://supabase.com, créer un projet (région Europe, par exemple Paris ou Francfort).
2. **Base** : SQL Editor > New query. Coller `supabase/schema.sql` après y avoir remplacé les deux `adresse-du-mj@exemple.fr` par l'e-mail du MJ, puis Run.
3. **Clés** : Project Settings > API (ou bouton « Connect ») : copier l'URL du projet et la clé publique (`anon` / `publishable`) dans `web/supabase-config.js`. L'e-mail du MJ n'est que dans la base (étape 2), il n'apparaît pas sur le site. Ne jamais y mettre la clé `service_role` / `secret`.
4. **Envoi des e-mails** : le service d'e-mail intégré de Supabase n'envoie qu'aux membres de l'équipe du projet, avec un très petit quota. Pour les joueurs, brancher un SMTP gratuit (par exemple Brevo, 300 e-mails/jour) dans Authentication > Emails > SMTP Settings.
5. **Hébergement** : sur https://netlify.com, « Add new site » > « Import from GitHub » > ce dépôt. Netlify lit `netlify.toml` (dossier `web`, aucune commande de build). Le site obtient une adresse du type `https://<nom>.netlify.app`.
6. **Adresse du site** : Supabase > Authentication > URL Configuration : mettre l'adresse Netlify dans « Site URL » et dans « Redirect URLs ».

Après chaque modification de `table_de_campagne.html`, relancer `./scripts/build.sh` et pousser sur GitHub : Netlify remet le site à jour tout seul.

## Bon à savoir

- Un projet Supabase gratuit se met en pause après une semaine sans activité ; on le relance d'un clic dans le tableau de bord (les données sont conservées).
- Le lien de connexion peut être ouvert sur n'importe quel appareil ; il remplace la session déjà ouverte dans ce navigateur.
- Les données de l'artifact claude.ai ne sont pas copiées automatiquement.
