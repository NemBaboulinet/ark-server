#!/bin/bash

# ==============================================================================
# SCRIPT DE GESTION DU SERVEUR ARK: SURVIVAL EVOLVED
# ==============================================================================
# Ce script permet de gérer facilement le serveur via Docker Compose et arkmanager.

# Couleurs pour le terminal
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # Pas de couleur

# Nom du conteneur défini dans docker-compose.yaml
CONTAINER_NAME="ark-server"

# Détecter la commande docker compose
if docker compose version >/dev/null 2>&1; then
    DOCKER_COMPOSE="docker compose"
elif docker-compose version >/dev/null 2>&1; then
    DOCKER_COMPOSE="docker-compose"
else
    echo -e "${RED}[ERREUR] Docker Compose n'est pas installé sur ce système.${NC}"
    exit 1
fi

# Fonction d'affichage d'aide
show_help() {
    echo -e "${BLUE}Usage : ./ark-control.sh [commande]${NC}"
    echo -e ""
    echo -e "Commandes disponibles :"
    echo -e "  ${GREEN}start${NC}     : Lance le serveur en arrière-plan"
    echo -e "  ${GREEN}stop${NC}      : Arrête le serveur proprement (avec sauvegarde automatique)"
    echo -e "  ${GREEN}restart${NC}   : Redémarre le serveur proprement"
    echo -e "  ${GREEN}logs${NC}      : Affiche les journaux du serveur en temps réel"
    echo -e "  ${GREEN}status${NC}    : Affiche l'état du conteneur et du serveur Ark"
    echo -e "  ${GREEN}update${NC}    : Force la mise à jour des fichiers du jeu via SteamCMD"
    echo -e "  ${GREEN}backup${NC}    : Effectue une sauvegarde immédiate du monde"
    echo -e "  ${GREEN}restore [file]${NC}: Restaure la sauvegarde la plus récente ou un fichier précis (arrête et redémarre le serveur)"
    echo -e "  ${GREEN}rcon [cmd]${NC}: Envoie une commande d'administration (ex: ./ark-control.sh rcon ListPlayers)"
    echo -e "  ${GREEN}shell${NC}     : Ouvre un terminal bash interactif dans le conteneur"
}

# Vérifier si le conteneur est en cours d'exécution
is_running() {
    if [ "$(docker ps -q -f name=^/${CONTAINER_NAME}$)" ]; then
        return 0 # En cours d'exécution
    else
        return 1 # Arrêté
    fi
}

case "$1" in
    start)
        echo -e "${YELLOW}[INFO] Lancement du conteneur Ark...${NC}"
        $DOCKER_COMPOSE up -d ark-server
        echo -e "${GREEN}[SUCCÈS] Conteneur démarré.${NC}"
        echo -e "${YELLOW}[NOTE] Le premier démarrage peut prendre entre 15 et 30 minutes (téléchargement d'Ark via SteamCMD).${NC}"
        echo -e "Pour suivre le téléchargement, utilisez : ${BLUE}./ark-control.sh logs${NC}"
        ;;
        
    stop)
        echo -e "${YELLOW}[INFO] Arrêt propre du serveur Ark (sauvegarde en cours...)${NC}"
        if is_running; then
            echo -e "${YELLOW}[INFO] Demande de sauvegarde du monde via arkmanager...${NC}"
            docker exec -u steam ${CONTAINER_NAME} arkmanager saveworld >/dev/null 2>&1
            sleep 5
        fi
        $DOCKER_COMPOSE stop ark-server
        echo -e "${GREEN}[SUCCÈS] Le serveur Ark a été arrêté proprement.${NC}"
        echo -e "${YELLOW}[INFO] Envoi de la notification Discord d'arret...${NC}"
        $DOCKER_COMPOSE rm -f notify-stop
        $DOCKER_COMPOSE run --rm notify-stop
        ;;
        
    restart)
        echo -e "${YELLOW}[INFO] Redémarrage propre du serveur...${NC}"
        if is_running; then
            docker exec -u steam ${CONTAINER_NAME} arkmanager saveworld >/dev/null 2>&1
            sleep 2
        fi
        $DOCKER_COMPOSE restart ark-server
        echo -e "${GREEN}[SUCCÈS] Serveur redémarré.${NC}"
        ;;
        
    logs)
        if is_running; then
            echo -e "${YELLOW}[INFO] Affichage des logs (Ctrl+C pour quitter)...${NC}"
            $DOCKER_COMPOSE logs -f
        else
            echo -e "${RED}[ERREUR] Le conteneur n'est pas en cours d'exécution.${NC}"
            echo -e "Lancez-le avec : ${BLUE}./ark-control.sh start${NC}"
        fi
        ;;
        
    status)
        echo -e "${YELLOW}=== État du conteneur Docker ===${NC}"
        if is_running; then
            echo -e "Conteneur : ${GREEN}En cours d'exécution${NC}"
            docker stats ${CONTAINER_NAME} --no-stream --format "CPU: {{.CPUPerc}} | RAM: {{.MemUsage}} / {{.MemLimit}}"
            
            echo -e "\n${YELLOW}=== État du serveur Ark (via arkmanager) ===${NC}"
            docker exec -u steam ${CONTAINER_NAME} arkmanager status
        else
            echo -e "Conteneur : ${RED}Arrêté${NC}"
        fi
        ;;
        
    update)
        if is_running; then
            echo -e "${YELLOW}[INFO] Lancement de la mise à jour forcée...${NC}"
            docker exec -it -u steam ${CONTAINER_NAME} arkmanager update --force
        else
            echo -e "${RED}[ERREUR] Le serveur doit être démarré pour lancer une mise à jour.${NC}"
        fi
        ;;
        
    backup)
        if is_running; then
            echo -e "${YELLOW}[INFO] Sauvegarde du monde en cours...${NC}"
            if docker exec -u steam ${CONTAINER_NAME} arkmanager backup;
                then
                    echo -e "${GREEN}[SUCCÈS] Sauvegarde effectuée.${NC}"
                else
                    echo -e "${RED}[ERREUR] La sauvegarde a échoué.${NC}"
                    exit 1
                fi
            else
                echo -e "${RED}[ERREUR] Le serveur doit être démarré pour effectuer une sauvegarde.${NC}"
                exit 1
            fi
            ;;
        
    restore)
        if is_running; then
            BACKUP_FILE="$2"
            if [ -n "$BACKUP_FILE" ]; then
                echo -e "${YELLOW}[ATTENTION] La restauration du fichier : ${BLUE}${BACKUP_FILE}${YELLOW} va arrêter le serveur Ark.${NC}"
            else
                echo -e "${YELLOW}[ATTENTION] La restauration de la dernière sauvegarde la plus récente va arrêter le serveur Ark.${NC}"
            fi
            read -p "Êtes-vous sûr de vouloir continuer ? (o/N) " -n 1 -r
            echo
            if [[ $REPLY =~ ^[Oo]$ ]]; then
                echo -e "${YELLOW}[INFO] Arrêt du processus Ark pour libérer les fichiers...${NC}"
                $DOCKER_COMPOSE stop ark-server
                $DOCKER_COMPOSE rm -f notify-stop
                $DOCKER_COMPOSE run --rm notify-stop

                if [ -n "$BACKUP_FILE" ]; then
                    echo -e "${YELLOW}[INFO] Restauration du fichier spécifié (${BACKUP_FILE})...${NC}"
                    $DOCKER_COMPOSE run --rm --no-deps --name ark-server-restore --entrypoint /bin/bash ark-server -c '
                        rm -rf /etc/arkmanager
                        ln -s "$ARK_TOOLS_DIR" /etc/arkmanager
                        exec gosu "$STEAM_USER" arkmanager restore "$1"
                        ' bash "${BACKUP_FILE}"
                    RESTORE_STATUS=$?
                else
                    echo -e "${YELLOW}[INFO] Restauration de la toute dernière sauvegarde...${NC}"
                    $DOCKER_COMPOSE run --rm --no-deps --name ark-server-restore --entrypoint /bin/bash ark-server -c '
                        rm -rf /etc/arkmanager
                        ln -s "$ARK_TOOLS_DIR" /etc/arkmanager
                        exec gosu "$STEAM_USER" arkmanager restore
                        '
                    RESTORE_STATUS=$?
                fi

                echo -e "${YELLOW}[INFO] Redémarrage du container et du server ARK en cours ... ${NC}"
                $DOCKER_COMPOSE rm -f notify-start
                $DOCKER_COMPOSE run --rm notify-start
                $DOCKER_COMPOSE up -d --no-deps ark-server

                if [ $RESTORE_STATUS -eq 0 ]; then
                    echo -e "${GREEN}[SUCCÈS] Restauration terminée et serveur redémarré avec succés!${NC}"
                else
                    echo -e "${RED}[ERREUR] La restauration a échouée. Le serveur a redémarré mais les données n'ont peut être pas été restaurées.${NC}"
                    exit 1
                fi
            fi
        else
            echo -e "${RED}[ERREUR] Le conteneur n'est pas démarré. Lancez-le avec './ark-control.sh start' avant d'effectuer une restauration.${NC}"
            exit 1
        fi
        ;;
        
    rcon)
        if is_running; then
            if [ -z "$2" ]; then
                echo -e "${RED}[ERREUR] Vous devez spécifier une commande RCON. Exemple : ./ark-control.sh rcon \"broadcast Bonjour\"${NC}"
                exit 1
            fi
            shift # Enlever "rcon" des arguments
            cmd="$*"
            echo -e "${YELLOW}[RCON] Envoi de la commande : ${cmd}${NC}"
            docker exec -u steam ${CONTAINER_NAME} arkmanager rconcmd "${cmd}"
        else
            echo -e "${RED}[ERREUR] Le serveur doit être démarré pour utiliser RCON.${NC}"
        fi
        ;;
        
    shell)
        if is_running; then
            echo -e "${YELLOW}[INFO] Connexion au terminal du conteneur en tant qu'utilisateur steam...${NC}"
            docker exec -it -u steam ${CONTAINER_NAME} /bin/bash
        else
            echo -e "${RED}[ERREUR] Le conteneur n'est pas démarré.${NC}"
        fi
        ;;
        
    *)
        show_help
        ;;
esac
