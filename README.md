# 🦖 Serveur Dédié Ark: Survival Evolved

Bienvenue ! Ce projet contient tout le nécessaire pour lancer et gérer un serveur dédié **Ark: Survival Evolved** en quelques minutes à l'aide de **Docker Compose**. Vos amis pourront se connecter et jouer avec vous sur votre réseau local ou directement via Internet.

Ce README est divisé en deux parties :

- 🎮 **[Pour les joueurs](#-pour-les-joueurs)** — vous voulez juste rejoindre le serveur.
- 🛠️ **[Pour les administrateurs](#️-pour-les-administrateurs)** — vous installez et gérez le serveur.

---

## 🎮 Pour les joueurs

### Option A : Via Steam (recommandé)

Le jeu peut mettre du temps à apparaître dans la liste interne d'Ark, il est donc plus simple de l'ajouter directement dans Steam :

1. Lancez **Steam**.
2. Dans le menu du haut, cliquez sur **Afficher** → **Serveurs** (ou **Game Servers**).
3. Allez dans l'onglet **Favoris**.
4. Cliquez sur **Ajouter un serveur** en bas à droite.
5. Saisissez l'adresse IP du serveur suivie du port de requête `27015` (ex : `82.120.XX.XX:27015`) — demandez cette adresse à l'administrateur du serveur.
6. Cliquez sur **Ajouter aux favoris**.
7. Lancez Ark Survival Evolved, allez dans **Rejoindre Ark**, sélectionnez le filtre **Favoris** en bas à gauche, et le serveur y apparaîtra !

### Option B : Connexion directe en jeu (console)

1. Lancez Ark Survival Evolved.
2. Appuyez sur la touche **Tab** pour ouvrir la console du jeu.
3. Saisissez la commande suivante, en remplaçant par l'IP et le mot de passe du serveur (fournis par l'administrateur) :

   ```text
   open <IP_DU_SERVEUR>:7777 <MOT_DE_PASSE_SERVEUR>
   ```

   *(Exemple : `open 192.168.1.50:7777 motdepasse123`)*

> ℹ️ Si le serveur est protégé par un mot de passe, il vous sera demandé au moment de la connexion. Contactez l'administrateur si vous ne l'avez pas.

---

## 🛠️ Pour les administrateurs

### 📋 Prérequis matériels et système

Avant de lancer le serveur, assurez-vous que la machine dispose des ressources nécessaires :

- **Système d'exploitation :** Linux (Ubuntu 24.04 est parfait).
- **Processeur (CPU) :** 2 cœurs physiques minimum (4 recommandés).
- **Mémoire RAM :** **8 Go de RAM** dédiés au serveur sont recommandés (le serveur à vide consomme environ 5 à 6 Go).
- **Espace disque :** **50 Go d'espace libre** minimum (le téléchargement initial via SteamCMD fait environ 15-20 Go, et l'espace s'étend avec les sauvegardes et les mods).
- **Logiciels :** [Docker](https://docs.docker.com/engine/install/) et Docker Compose (v2). Optionnel : [Task](https://taskfile.dev/installation/) pour utiliser les raccourcis `task <commande>`.

### Étape 1 : Configuration du serveur

Créez votre fichier de configuration à partir du modèle fourni :

```bash
cp .env.example .env
```

Puis ouvrez `.env` pour l'adapter à vos préférences :

- **`SESSION_NAME`** : Le nom du serveur tel qu'il apparaîtra dans la liste des serveurs de jeu.
- **`SERVER_PASSWORD`** : Le mot de passe pour restreindre l'accès à vos amis (laissez-le vide pour un serveur public).
- **`ADMIN_PASSWORD`** : Le mot de passe administrateur pour les commandes de triche en jeu ou la console RCON.
- **`SERVER_MAP`** : La carte sur laquelle jouer (ex : `TheIsland`, `Ragnarok`, `Fjordur`, etc.).
- **`GAME_MOD_IDS`** : Identifiants des mods de l'atelier Steam à charger, séparés par des virgules (ex : `731604991,1404697612`).

> ⚠️ **Ne commitez jamais votre `.env`** — il contient vos mots de passe. Il est déjà exclu via `.gitignore`.

### Étape 2 : Lancement et commandes

Le script [`ark-control.sh`](ark-control.sh) gère le cycle de vie du serveur. Un [`Taskfile.yml`](Taskfile.yml) est aussi fourni si vous préférez des commandes plus courtes via [Task](https://taskfile.dev/) — les deux colonnes ci-dessous sont équivalentes :

| Action | `ark-control.sh` | `task` |
| :--- | :--- | :--- |
| Démarrer le serveur | `./ark-control.sh start` | `task start` |
| Arrêter proprement (avec sauvegarde) | `./ark-control.sh stop` | `task stop` |
| Redémarrer | `./ark-control.sh restart` | `task restart` |
| Voir les logs en temps réel | `./ark-control.sh logs` | `task logs` |
| Voir le statut | `./ark-control.sh status` | `task status` |
| Forcer une mise à jour | `./ark-control.sh update` | `task update` |
| Sauvegarder manuellement | `./ark-control.sh backup` | `task backup` |
| Restaurer la dernière sauvegarde | `./ark-control.sh restore` | `task restore` |
| Restaurer un fichier précis | `./ark-control.sh restore <fichier>` | `task restore -- <fichier>` |
| Envoyer une commande RCON | `./ark-control.sh rcon <cmd>` | `task rcon -- <cmd>` |
| Ouvrir un shell dans le conteneur | `./ark-control.sh shell` | `task shell` |
| Afficher l'aide | `./ark-control.sh` | `task help` |

Pour démarrer le serveur :

```bash
./ark-control.sh start
```

> ⚠️ **IMPORTANT :** Le premier démarrage prendra entre **15 et 30 minutes**, le temps que le conteneur télécharge l'intégralité des fichiers du serveur Ark via SteamCMD (environ 15 Go).

Suivez l'avancement du téléchargement avec :

```bash
./ark-control.sh logs
```

*(`Ctrl + C` quitte l'affichage des logs sans arrêter le serveur.)*

Le serveur est prêt lorsque vous voyez une ligne du type `Full Startup: ...` ou `Setting breakpad minidump AppID = 376030` dans les logs.

#### Restaurer une sauvegarde

Pour restaurer automatiquement **la sauvegarde la plus récente** :

```bash
./ark-control.sh restore
```

Pour restaurer **une sauvegarde spécifique** (chemin vers le fichier `.tar.bz2`) :

```bash
./ark-control.sh restore /app/backup/2026-07-24/main.2026-07-24_00.16.51.tar.bz2
```

> ℹ️ **Comment ça marche ?**
>
> - Une confirmation `(o/N)` vous sera demandée avant de procéder.
> - Le serveur (conteneur compris) s'arrête complètement pour éviter d'endommager la sauvegarde.
> - Le fichier archivé est extrait et appliqué.
> - Le serveur redémarre automatiquement une fois la restauration terminée.

#### Mettre à jour l'image du serveur Ark

L'image Docker (`hermsi/ark-server`) est figée par digest dans `docker-compose.yaml` plutôt que sur le tag flottant `latest`, pour éviter qu'une mise à jour amont non annoncée ne casse le serveur au prochain `pull`. Pour passer volontairement à une version plus récente :

```bash
docker pull hermsi/ark-server:latest
docker image inspect hermsi/ark-server:latest --format '{{.RepoDigests}}'
```

Copiez le digest (`sha256:...`) obtenu et remplacez-le dans `docker-compose.yaml` (ligne `image:`), puis :

```bash
./ark-control.sh stop
./ark-control.sh start
```

### Étape 3 : Autoriser vos amis à rejoindre (Internet)

Pour que vos amis se connectent depuis l'extérieur, configurez la **redirection de ports (Port Forwarding)** sur votre box internet / routeur.

#### 1. Ouvrir les ports sur votre box internet

Connectez-vous à l'interface d'administration de votre box (généralement `192.168.1.1` ou `192.168.0.1`) et configurez les redirections suivantes vers l'IP locale de votre machine Linux (ex : `192.168.1.XX`) :

| Port externe | Port interne | Protocole | Description |
| :--- | :--- | :--- | :--- |
| **7777** | 7777 | **UDP** | Port principal de jeu Ark |
| **7778** | 7778 | **UDP** | Port de socket brute (Raw Socket) |
| **27015** | 27015 | **UDP** | Port de requête Steam (Query Port) |

> 🔒 **Note de sécurité :** N'ouvrez pas le port RCON (27020) sur votre box internet, sauf besoin absolu.

#### 2. Récupérer votre adresse IP publique

Pour donner l'accès à vos amis, communiquez-leur votre adresse IP publique, trouvable sur des sites comme [monip.org](https://www.monip.org).

### ⚙️ Paramètres avancés (multiplicateurs XP, apprivoisement, etc.)

Une fois le serveur démarré au moins une fois, les fichiers de configuration officiels d'Ark apparaissent dans :
`./ark-data/server/ShooterGame/Saved/Config/LinuxServer/`

Vous y trouverez :

- **`GameUserSettings.ini`** : multiplicateurs généraux (vitesse d'apprivoisement, récolte, difficulté, vue troisième personne...).
- **`Game.ini`** : modifications plus spécifiques (multiplicateurs de stats par niveau des dinosaures, vitesse d'incubation des œufs, etc.).

*Rappel : après avoir modifié ces fichiers, redémarrez le serveur (`./ark-control.sh restart` ou `task restart`) pour appliquer les changements.*
