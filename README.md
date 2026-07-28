# 🦖 Serveur Dédié Ark: Survival Evolved - Guide d'Installation

Bienvenue ! Ce projet contient tout le nécessaire pour lancer et gérer votre propre serveur dédié **Ark: Survival Evolved** en quelques secondes à l'aide de **Docker Compose**. Vos amis pourront se connecter et jouer avec vous sur votre réseau local ou directement via Internet.

---

## 📋 Prérequis matériels et système

Avant de lancer le serveur, assurez-vous que votre ordinateur dispose des ressources nécessaires :
- **Système d'exploitation :** Linux (Ubuntu 24.04 installé sur votre machine est parfait).
- **Processeur (CPU) :** 2 cœurs physiques minimum (4 recommandés).
- **Mémoire RAM :** **8 Go de RAM** dédiés au serveur sont recommandés (le serveur à vide consomme environ 5 à 6 Go).
- **Espace disque :** **50 Go d'espace libre** minimum (le téléchargement initial via SteamCMD fait environ 15-20 Go, et l'espace s'étend avec les sauvegardes et les mods).

---

## 🛠️ Étape 1 : Configuration du Serveur

Toute la configuration de base de votre serveur se trouve dans le fichier [**.env**](file:///home/baboulinet/ark-server/.env). 

Ouvrez-le pour modifier les options suivantes selon vos préférences :
- **`SESSION_NAME` :** Le nom de votre serveur tel qu'il apparaîtra dans la liste des serveurs de jeu.
- **`SERVER_PASSWORD` :** Le mot de passe pour restreindre l'accès à vos copains (laissez-le vide si vous voulez un serveur public).
- **`ADMIN_PASSWORD` :** Le mot de passe administrateur pour utiliser les commandes de triche en jeu ou vous connecter à la console administrative.
- **`SERVER_MAP` :** La carte sur laquelle vous voulez jouer (ex: `TheIsland`, `Ragnarok`, `Fjordur`, etc.).
- **`GAME_MOD_IDS` :** Si vous voulez ajouter des mods de l'atelier Steam (Steam Workshop), ajoutez leurs identifiants ici, séparés par des virgules (ex: `731604991,1404697612`).

---

## 🚀 Étape 2 : Lancement et Commandes

Un script d'administration [**`ark-control.sh`**](file:///home/baboulinet/ark-server/ark-control.sh) est fourni pour vous simplifier la vie.

### Démarrer le serveur :
```bash
./ark-control.sh start
```
> ⚠️ **IMPORTANT :** Le premier démarrage prendra entre **15 et 30 minutes** car le conteneur doit télécharger l'intégralité des fichiers du serveur Ark via SteamCMD (environ 15 Go de téléchargement).

### Consulter l'avancement du téléchargement et les logs :
```bash
./ark-control.sh logs
```
*(Appuyez sur `Ctrl + C` pour quitter l'affichage des logs. Cela n'arrête pas le serveur).*

Le serveur est prêt lorsque vous voyez une ligne similaire à :
`Full Startup: ...` ou `Setting breakpad minidump AppID = 376030` dans les logs.

### Vérifier le statut du serveur :
```bash
./ark-control.sh status
```

### Arrêter le serveur proprement :
```bash
./ark-control.sh stop
```
*(Cette commande lance une sauvegarde automatique du monde dans le jeu avant d'arrêter le conteneur pour éviter toute perte de progression).*

### Sauvegarder manuellement le serveur :
```bash
./ark-control.sh backup
```

### Restaurer une sauvegarde (Backup) :
Pour restaurer automatiquement **la sauvegarde la plus récente** :
```bash
./ark-control.sh restore
```

Pour restaurer **une sauvegarde spécifique** (en indiquant le chemin vers le fichier `.tar.bz2`) :
```bash
./ark-control.sh restore /app/backup/2026-07-24/main.2026-07-24_00.16.51.tar.bz2
```
> ℹ️ **Comment ça marche ?**
> - La commande vous demandera une confirmation `(o/N)` avant de procéder.
> - Le serveur s'arrêtera automatiquement pour éviter d'endommager la carte.
> - La dernière sauvegarde archivée sera extraite et appliquée.
> - Le serveur redémarrera automatiquement une fois la restauration terminée.

---

## 🌐 Étape 3 : Autoriser vos copains à rejoindre (Internet)

Pour que vos amis puissent se connecter depuis l'extérieur (via Internet), vous devez configurer la **redirection de ports (Port Forwarding)** sur votre box internet / routeur.

### 1. Ouvrir les ports sur votre Box Internet
Connectez-vous à l'interface d'administration de votre box (généralement accessible via `192.168.1.1` ou `192.168.0.1` sur votre navigateur web) et configurez les redirections suivantes vers l'adresse IP locale de votre machine Linux (ex: `192.168.1.XX`) :

| Port Externe | Port Interne | Protocole | Description |
| :--- | :--- | :--- | :--- |
| **7777** | 7777 | **UDP** | Port principal de jeu Ark |
| **7778** | 7778 | **UDP** | Port de socket brute (Raw Socket) |
| **27015** | 27015 | **UDP** | Port de requête Steam (Query Port) |

> 🔒 *Note de sécurité :* N'ouvrez pas le port RCON (27020) sur votre box internet pour des raisons de sécurité, sauf si vous en avez un besoin absolu.

### 2. Récupérer votre adresse IP publique
Pour donner l'accès à vos amis, vous devez leur communiquer votre adresse IP publique. Vous pouvez la trouver sur des sites comme [monip.org](https://www.monip.org).

---

## 🎮 Étape 4 : Connexion au serveur en jeu

### Option A : Via Steam (Recommandé)
Puisque le jeu peut mettre du temps à apparaître dans la liste interne d'Ark, il est plus simple de l'ajouter dans Steam :
1. Lancez **Steam**.
2. Dans le menu du haut, cliquez sur **Afficher** -> **Serveurs** (ou **Game Servers**).
3. Allez dans l'onglet **Favoris**.
4. Cliquez sur **Ajouter un serveur** en bas à droite.
5. Saisissez votre adresse IP (ou votre IP publique pour vos amis) suivie du port de requête `27015` (ex: `82.120.XX.XX:27015`).
6. Cliquez sur **Ajouter aux favoris**.
7. Lancez Ark Survival Evolved, allez dans **Rejoindre Ark**, sélectionnez le filtre **Favoris** en bas à gauche, et votre serveur y apparaîtra !

### Option B : Connexion directe en jeu (Console)
1. Lancez Ark Survival Evolved.
2. Appuyez sur la touche **Tab** pour ouvrir la console du jeu.
3. Saisissez la commande suivante en remplaçant par votre IP et mot de passe de serveur :
   ```text
   open <IP_DU_SERVEUR>:7777 <MOT_DE_PASSE_SERVEUR>
   ```
   *(Exemple : `open 192.168.1.50:7777 motdepasse123`)*

---

## ⚙️ Paramètres avancés (Multiplicateurs XP, Apprivoisement, etc.)

Une fois que le serveur a démarré au moins une fois, les fichiers de configuration officiels d'Ark apparaissent sur votre machine dans le dossier :
`./ark-data/server/ShooterGame/Saved/Config/LinuxServer/`

Vous y trouverez :
- **`GameUserSettings.ini` :** Pour modifier les multiplicateurs généraux (vitesse d'apprivoisement, récolte, difficulté, vue troisième personne...).
- **`Game.ini` :** Pour des modifications plus spécifiques (multiplicateurs de stats par niveau des dinosaures, vitesse d'incubation des œufs, etc.).

*Rappel : Après avoir modifié ces fichiers de configuration INI, vous devez redémarrer le serveur à l'aide de la commande `./ark-control.sh restart` pour appliquer les modifications.*
