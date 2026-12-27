# Roby Surf Mod

Notre jeu de course sur rails en app iPhone, avec un gros menu de mods.

**Important : c'est notre version originale, faite par nous.** Ce n'est pas le
jeu officiel Subway Surfers, ce n'est pas une app de SYBO, et aucun modèle,
son ou image du jeu officiel n'est utilisé dedans. Le personnage, le garde,
les trains et les décors sont dessinés par le code (SwiftUI / Canvas).

## Le jeu

- Course sans fin sur 3 voies, ambiance Pôle Nord enneigée
- Swipe gauche/droite pour changer de voie, haut pour sauter, bas pour glisser
- Boutons tactiles de secours en bas de l'écran
- Trains à éviter, barrières à sauter, panneaux sous lesquels glisser
- Pièces à ramasser, score, distance, cœurs, garde + chien qui poursuivent
- Meilleur score sauvegardé sur l'iPhone
- Pause, recommencer, game over

## Le menu de mods

Bouton **MOD MENU** sur l'écran d'accueil et pendant la partie.
25 interrupteurs (invincible, bouclier 5 cœurs, aimant géant, jetpack,
sauts infinis, gravité faible, super glissade, autopilote, pas de garde,
commandes inversées, score x10/x100, pluie de pièces, pièces doubles/géantes,
aucun obstacle, turbo, ralenti, neige, nuit, trains dorés, personnage
géant/mini, néon, traînée arc-en-ciel), 7 réglages (vitesse, hauteur de saut,
caméra, taille du personnage, quantité de pièces, densité d'obstacles,
gravité) et 4 presets : Mode Dieu, Chaos Total, Noël Magique, Pilote Auto+.

## Installer l'IPA sur l'iPhone (SideStore)

L'IPA produit par GitHub Actions n'est **pas signé**. Il faut le signer avec
SideStore (ou AltStore) sur l'iPhone, comme RobyOS et Dolphy :

1. Télécharger `RobySurfMod.ipa` depuis l'artefact **RobySurfMod-IPA**
   du build GitHub Actions.
2. L'ouvrir / l'importer dans SideStore.
3. L'installer : en compte gratuit, la signature dure **7 jours**, puis il
   faut rafraîchir dans SideStore (automatique si SideStore est bien réglé).

## Construire l'IPA (GitHub Actions)

Le projet utilise XcodeGen (`Project.yml`) et un workflow GitHub Actions
(`.github/workflows/ios.yml`, build non signé sur `macos-26-intel`).

Étapes :

1. Dépôt public GitHub **robz1234-dev/Roby-sbs-mod** (déjà créé par Roby,
   branche `main` ; l'intégration Muse ne peut pas créer de dépôt).
2. Pousser tout le contenu de ce dossier sur la branche `main`,
   **sauf** le fichier workflow au premier push si l'intégration le refuse.
3. Ajouter `.github/workflows/ios.yml` : soit directement sur GitHub
   (bouton « Add file »), soit par Muse connecté dans le navigateur
   comme pour RobyOS.
4. Le push sur `main` lance le build **Build Roby Surf Mod IPA**.
   À la fin, l'artefact **RobySurfMod-IPA** contient `RobySurfMod.ipa`.
5. Vérifier dans le log du build que `AppIcon1024.png` est bien dans
   l'app (étape « Check app icon is in the bundle »), puis télécharger
   l'IPA et l'envoyer à Roby directement dans le chat.

## Fichiers

- `RobySurfModApp.swift` : point d'entrée de l'app
- `GameView.swift` : écrans (accueil, HUD, pause, game over) et menu de mods
- `GameEngine.swift` : logique du jeu (physique, obstacles, pièces, collisions)
- `Mods.swift` : tous les mods, réglages et presets
- `Drawing.swift` : dessin original de la scène en Canvas
- `GenerateIcon.py` : génère l'icône 1024x1024 pendant le build
- `Project.yml` : projet XcodeGen (iOS 17+, SwiftUI, portrait plein écran)
- `Info.plist` : nom affiché « Roby Surf Mod », icône, plein écran
- `.github/workflows/ios.yml` : build de l'IPA non signé

Version 1.0 (build 1), bundle id `com.roby.robysurfmod`.
