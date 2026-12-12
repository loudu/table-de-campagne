# Table de campagne

Plateforme de jeu de rôle pour la campagne : fiches des personnages, table de jeu commune (scènes, PNJ, dialogues, lancers de d20), combat avec initiative, bestiaire, carnet et espace du MJ.

## Fichiers

- `table_de_campagne.html` : la source unique (HTML, CSS et JavaScript). C'est aussi le contenu de l'artifact claude.ai.
- `web/` : la version autonome, hors Claude. `web/index.html` est construit par `scripts/build.sh` à partir de la source ; `web/firebase-config.js` contient la configuration Firebase.
- `firestore.rules`, `storage.rules`, `firebase.json` : règles de sécurité et hébergement Firebase.

## Deux façons de jouer

1. **Sur claude.ai** : l'artifact « Table de campagne », comme avant.
2. **En autonome** (Firebase), **sur invitation** : le MJ ajoute l'adresse d'un joueur dans « Joueurs invités » (espace Maître du jeu). Le joueur entre cette adresse sur l'écran de bienvenue, reçoit un lien de connexion et arrive à la table. Le compte est créé au premier clic sur le lien, sans mot de passe. Une adresse non invitée ne reçoit pas de lien, et les règles Firestore lui refusent toutes les données. Chaque joueur inscrit est noté dans `joueurs/`. L'adresse listée comme MJ obtient l'espace Maître du jeu.

Sans configuration Firebase, `web/index.html` tourne en aperçu local (rien n'est enregistré).

## Mise en route de la version autonome

1. Créer un projet sur https://console.firebase.google.com.
2. **Authentication** > Commencer > Mode de connexion > E-mail/Mot de passe : activer, puis activer **Lien envoyé par e-mail (connexion sans mot de passe)**.
3. **Firestore Database** > Créer une base (région europe-west, mode production).
4. Paramètres du projet > Vos applications > icône Web `</>` : copier l'objet `firebaseConfig` dans `web/firebase-config.js`, et y mettre l'e-mail du MJ.
5. Mettre le même e-mail du MJ dans `firestore.rules` et `storage.rules`.
6. Installer l'outil Firebase (`npm install -g firebase-tools`), puis :
   ```
   firebase login
   firebase use --add          # choisir le projet
   ./scripts/build.sh
   firebase deploy --only hosting,firestore
   ```
   La table est alors en ligne sur `https://<projet>.web.app`. Ce domaine est déjà autorisé pour les liens de connexion ; un autre domaine doit être ajouté dans Authentication > Paramètres > Domaines autorisés.
7. Images (cartes, portraits) : Cloud Storage demande le forfait Blaze (paiement à l'usage, quasi gratuit à cette échelle). Une fois activé : `firebase deploy --only storage`. Sans Storage, tout le reste fonctionne ; seul l'envoi d'images par le MJ est désactivé.

Après chaque modification de `table_de_campagne.html`, relancer `./scripts/build.sh` puis `firebase deploy --only hosting`.

## Données

Les documents sont rangés dans Firestore sous forme JSON (champ `_j`), avec `owner` et `t` en clair pour les règles et le tri. Les données de l'artifact claude.ai ne sont pas copiées automatiquement.
