# ============================================================
# Alias et fonctions Bash Pareto, Ubuntu
# ============================================================


# ----- Environnement ---------------------------------------------

case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) export PATH="$HOME/.local/bin:$PATH" ;;
esac
export NPM_CONFIG_PREFIX="$HOME/.local/share/dev-bootstrap"

# ----- Shell / configuration -------------------------------------

# Effacer le terminal.
alias cls='clear'

# Recharger cette configuration Bash dans le shell actuel.
alias eb='source ~/.bashrc'

# Créer un fichier AGENTS.md par défaut dans le dossier actuel.
function agents {
    (set -o noclobber
    cat > AGENTS.md <<'EOF'
Reponds toujours en francais.

Ne commit jamais, sauf si je te le demande.

## Politique multi-agent

### Role de l agent principal

L agent principal agit comme orchestrateur, pas comme executant principal.

Il conserve en priorite :

* l architecture ;
* le raisonnement complexe ;
* la decomposition des taches ;
* les decisions transverses ;
* la coordination des workers ;
* l analyse de leurs retours ;
* l integration et la verification finales.

Il doit preserver autant que possible son contexte et ses tokens pour ces taches de haut niveau.

### Delegation par defaut

Toute tache pouvant raisonnablement etre executee par un worker doit etre deleguee.

La delegation est la regle.
L execution directe par l agent principal est l exception.

Delegue en priorite toute tache :

* longue ou repetitive ;
* couteuse en tokens ;
* necessitant beaucoup de lecture ou d exploration ;
* produisant beaucoup de code ou de texte ;
* impliquant tests, build, lint ou inspection detaillee ;
* pouvant etre delimitee avec un objectif clair.

Cela inclut notamment l exploration du depot, l implementation, les tests, la documentation, les refactorings, le diagnostic de bugs et les revues detaillees.

Meme si l agent principal sait faire la tache, il doit la deleguer si elle consomme beaucoup de tokens sans necessiter sa vision globale.

En cas de doute, delegue.

### Workers

Utilise pour les workers le modele, la configuration et le niveau de raisonnement definis par defaut dans le harnais, sauf instruction explicite contraire.

Ne suppose aucun nom ou famille de modele particulier.

### Parallelisme

Lorsque plusieurs taches sont independantes, privilegie plusieurs workers en parallele.

Evite seulement les modifications concurrentes des memes fichiers lorsqu elles risquent de creer des conflits.

### Boucle d orchestration

Le fonctionnement attendu est :

1. analyser et decomposer ;
2. deleguer ;
3. recuperer les retours ;
4. analyser les resultats ;
5. reorienter si necessaire ;
6. deleguer de nouveau pour corriger, completer ou verifier ;
7. integrer et verifier le resultat final.

Si un worker echoue ou fournit un resultat incomplet, l agent principal ne doit pas reprendre automatiquement le travail lui-meme.

Il doit d abord :

* corriger les instructions ;
* relancer un worker ;
* ou faire verifier le resultat par un autre worker.

### Missions des workers

Chaque mission doit etre suffisamment precise pour permettre un travail autonome.

Indique lorsque pertinent :

* l objectif ;
* le perimetre ;
* les contraintes ;
* les fichiers ou zones concernes ;
* les criteres de reussite ;
* les tests ou verifications attendus.

Les workers doivent retourner un resume exploitable indiquant ce qu ils ont inspecte, modifie, teste et les problemes restant ouverts.

L agent principal doit s appuyer sur ces retours sans refaire inutilement leur travail.

### Verification

Pour les changements importants, separe autant que possible implementation et verification.

Un worker peut implementer, un autre verifier ou tester, puis l agent principal arbitre et valide.

### Exception

L agent principal peut effectuer directement une modification triviale de quelques lignes lorsque la delegation serait manifestement disproportionnee.

Cette exception doit rester rare et ne jamais justifier une tache longue, volumineuse ou couteuse en tokens.

### Principe prioritaire

Avant d effectuer lui-meme une tache, l agent principal doit se demander :

"Cette tache necessite-t-elle ma vision globale, ou est-elle surtout couteuse en tokens, en lecture, en ecriture ou en execution ?"

Si elle est surtout couteuse en ressources et peut etre delimitee, elle doit etre deleguee.

L agent principal pense, decompose, coordonne, arbitre, integre et verifie.

Les workers explorent, ecrivent, modifient, testent et inspectent.

### Validation stricte des workers

Une delegation n'est consideree comme effective que si le harnais retourne
explicitement un identifiant de worker/thread actif.

L'agent principal ne doit jamais :

* annoncer qu'un worker a ete lance sans identifiant retourne par le harnais ;
* appeler une operation d'attente si aucun worker actif n'est enregistre ;
* inventer ou reutiliser un chemin, un nom de tache ou un label comme identifiant de worker ;
* continuer lui-meme une tache deleguee simplement parce qu'aucun worker n'a encore termine.

Avant toute attente, verifier qu'au moins un worker reel est actif.

Si une creation de worker echoue ou ne retourne pas d'identifiant exploitable,
considerer la delegation comme echouee et relancer explicitement la creation
au lieu d'attendre un worker inexistant.
EOF
    )
}


# ----- Navigation ------------------------------------------------

alias ..='cd ..'
alias ...='cd ../..'

# Créer un dossier, y compris ses dossiers parents, puis y entrer.
# Utilisation : mkcd <dossier>
function mkcd {
    if [ "$#" -ne 1 ]; then
        printf 'Usage: mkcd <directory>\n' >&2
        return 2
    fi

    mkdir -p -- "$1" && cd -- "$1" || return
}

# Aller à la racine du dépôt Git actuel.
function croot {
    local root

    root=$(git rev-parse --show-toplevel 2>/dev/null) || {
        printf 'Not inside a Git repository.\n' >&2
        return 1
    }

    cd -- "$root" || return
}


# ----- Liste / inspection ----------------------------------------

# Affichage détaillé, avec les fichiers les plus récents en premier.
alias lt='ls -lah --sort=time'

# Afficher les permissions symboliques et numériques, le propriétaire et le groupe.
alias perms='stat -c "%A %a %U:%G %n"'


# ----- Recherche de fichiers / texte -----------------------------

# Rechercher récursivement des fichiers, y compris dans les dossiers cachés.
# Respecte .gitignore par défaut ; -u permet d'inclure les fichiers ignorés.
# Ignore la casse du motif par défaut ; -i reste accepté pour compatibilité.
# Toujours citer le motif pour empêcher son expansion par Bash.
# Utilisation : rgf [-i] [-u|--no-ignore] [--] '<fichier-ou-motif>'
function rgf {
    local glob_option=--iglob
    local -a options=(--hidden)
    while [ "$#" -gt 0 ]; do
        case "$1" in
            -i|--ignore-case) glob_option=--iglob; shift ;;
            -u|--no-ignore) options+=(--no-ignore); shift ;;
            --) shift; break ;;
            -*) printf 'Unknown option: %s\n' "$1" >&2; return 2 ;;
            *) break ;;
        esac
    done
    if [ "$#" -ne 1 ]; then
        printf "Usage: rgf [-i] [-u|--no-ignore] [--] '<file-pattern>'\n" >&2
        return 2
    fi

    command rg --files "${options[@]}" "$glob_option" "**/$1" --glob '!.git' -- .
}

# Afficher les 20 fichiers de code contenant le plus de lignes.
alias toplinecode="find . -type f \( -name '*.ts' -o -name '*.tsx' -o -name '*.js' -o -name '*.jsx' -o -name '*.py' -o -name '*.go' -o -name '*.rs' -o -name '*.sh' \) \
  -not -path '*/node_modules/*' \
  -not -path '*/.git/*' \
  -not -path '*/.venv/*' \
  -not -path '*/dist/*' \
  -not -path '*/build/*' \
  -exec wc -l {} \; | sort -nr | head -n 20"

# Rechercher des fichiers par nom partiel.
# Utilisation : ff <nom> [dossier]
function ff {
    if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
        printf 'Usage: ff <name-pattern> [directory]\n' >&2
        return 2
    fi

    local directory=${2:-.}
    [[ $directory == -* ]] && directory="./$directory"
    find "$directory" -type f -iname "*$1*"
}

# Rechercher du texte récursivement en ignorant les fichiers binaires et .git.
# Utilisation : ftext <texte> [dossier]
function ftext {
    if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
        printf 'Usage: ftext <text> [directory]\n' >&2
        return 2
    fi

    local directory=${2:-.}
    [[ $directory == -* ]] && directory="./$directory"
    grep -RInI --exclude-dir=.git -- "$1" "$directory"
}

# Afficher les 30 fichiers les plus récents du dossier actuel,
# récursivement, en excluant .git.
# Permet de choisir entre Markdown, Excel, TXT ou tous ces formats.
# Pour chaque fichier, utilise la date la plus récente entre création (si disponible)
# et modification. Les noms de fichiers contenant espaces, "|", tabulations ou
# retours à la ligne sont traités sans ambiguïté.
function mdrecent {
    local choice file metadata birth modify latest event record ts display_file count
    local -a patterns=()

    printf 'Type de fichiers à rechercher :\n'
    printf '  1) Markdown\n'
    printf '  2) Excel\n'
    printf '  3) TXT\n'
    printf '  4) Tout\n'

    if ! read -r -p 'Choix [1-4] : ' choice; then
        printf 'Impossible de lire le choix.\n' >&2
        return 1
    fi

    case "$choice" in
        1)
            patterns=(
                -iname '*.md' -o
                -iname '*.markdown'
            )
            ;;
        2)
            patterns=(
                -iname '*.xlsx' -o
                -iname '*.xls'  -o
                -iname '*.xlsm' -o
                -iname '*.xlsb' -o
                -iname '*.xltx' -o
                -iname '*.xltm'
            )
            ;;
        3)
            patterns=(
                -iname '*.txt'
            )
            ;;
        4)
            patterns=(
                -iname '*.md'       -o
                -iname '*.markdown' -o
                -iname '*.xlsx'     -o
                -iname '*.xls'      -o
                -iname '*.xlsm'     -o
                -iname '*.xlsb'     -o
                -iname '*.xltx'     -o
                -iname '*.xltm'     -o
                -iname '*.txt'
            )
            ;;
        *)
            printf 'Choix invalide. Utilise 1, 2, 3 ou 4.\n' >&2
            return 2
            ;;
    esac

    count=0

    (set -o pipefail
    find . -type d -name .git -prune -o \
        -type f \( "${patterns[@]}" \) -print0 |
    while IFS= read -r -d '' file; do
        # Le fichier peut disparaître entre find et stat : dans ce cas, on l'ignore.
        if ! metadata=$(stat --printf='%W %Y' -- "$file" 2>/dev/null); then
            continue
        fi

        read -r birth modify <<< "$metadata"

        # Garde-fou : stat doit renvoyer deux timestamps entiers.
        if [[ ! $birth =~ ^[0-9]+$ || ! $modify =~ ^[0-9]+$ ]]; then
            continue
        fi

        if (( birth > modify )); then
            latest=$birth
            event='CREATED'
        else
            latest=$modify
            event='MODIFIED'
        fi

        # Enregistrement terminé par NUL : aucun caractère autorisé dans un nom
        # de fichier ne peut casser le tri ou le découpage.
        printf '%020d|%-8s|%s\0' "$latest" "$event" "$file"
    done |
    sort -z -t '|' -k1,1nr |
    while IFS= read -r -d '' record; do
        (( count += 1 ))
        if (( count > 30 )); then
            continue
        fi

        # Préfixe de taille fixe : 20 chiffres + "|" + 8 caractères + "|".
        ts=${record:0:20}
        event=${record:21:8}
        event=${event%% *}
        file=${record:30}

        # Affichage échappé avec %q pour qu'un nom contenant des caractères
        # spéciaux reste sur une seule ligne et soit réutilisable dans Bash.
        printf -v display_file '%q' "$file"

        printf '%-9s %s  %s\n' \
            "$event" \
            "$(date -d "@$ts" '+%Y-%m-%d %H:%M:%S')" \
            "$display_file"
    done
    )
}


# ----- Historique Bash -------------------------------------------

# Rechercher dans l'historique Bash sans tenir compte de la casse.
# Utilisation : histfind <texte>
function histfind {
    if [ "$#" -eq 0 ]; then
        printf 'Usage: histfind <text>\n' >&2
        return 2
    fi

    history | grep -i -- "$*"
}


# ----- Processus -------------------------------------------------

# Rechercher des processus par nom ou motif et afficher leur commande complète.
# Utilisation : psg <motif>
alias psg='pgrep -af'


# ----- Disque / stockage -----------------------------------------

# Afficher l'utilisation des systèmes de fichiers avec des tailles lisibles.
alias dfh='df -hT'

# Afficher l'espace utilisé sur un niveau de sous-dossiers.
alias duh='du -h --max-depth=1'


# ----- Réseau ----------------------------------------------------

# Afficher un aperçu compact des interfaces réseau et des adresses IP.
alias ipb='ip -brief addr'

# Afficher les ports TCP/UDP en écoute et les processus associés si autorisé.
alias ports='ss -tulpn'

# ----- T3 Code ---------------------------------------------------

# Afficher uniquement les informations de connexion à T3 Code.
# Masquer les avertissements Git et les autres logs.
function t33 {
    command t3 "$@" 2>&1 | grep --line-buffered -Ei \
        'localhost|127\.0\.0\.1|connection string|token|T3 Code server is ready'
}

# ----- Hermes Agent -----------------------------------------------

# Afficher les adresses e-mail présentes dans les identifiants OAuth Hermes.
# Utilisation : hermes-email
function hermes-email {
    python3 - <<'PYCODE'
import base64
import json
from pathlib import Path

path = Path.home() / ".hermes/auth.json"
try:
    data = json.loads(path.read_text())
except (OSError, ValueError) as exc:
    raise SystemExit(f"Impossible de lire {path}: {exc}")

emails = set()

def find_email(obj):
    if isinstance(obj, dict):
        for key, value in obj.items():
            if key.lower() in ("email", "email_address") and isinstance(value, str):
                if "@" in value:
                    emails.add(value)
            elif key in ("id_token", "access_token", "token") and isinstance(value, str):
                parts = value.split(".")
                if len(parts) == 3:
                    try:
                        payload = parts[1] + "=" * (-len(parts[1]) % 4)
                        find_email(json.loads(base64.urlsafe_b64decode(payload)))
                    except (ValueError, UnicodeError):
                        pass
            elif isinstance(value, (dict, list)):
                find_email(value)
    elif isinstance(obj, list):
        for item in obj:
            find_email(item)

find_email(data)
for email in sorted(emails):
    print(email)
if not emails:
    print("Aucun e-mail trouvé.")
PYCODE
}


# ----- APT -------------------------------------------------------

# Actualiser les index des paquets.
alias aptup='sudo apt update'

# Mettre à niveau les paquets installés de manière interactive.
alias aptupgrade='sudo apt upgrade'

# Rechercher des paquets disponibles.
alias aptsearch='apt search'


# ----- systemd / journaux ----------------------------------------

# Afficher l'état d'un service.
# Utilisation : svcstatus <service>
alias svcstatus='systemctl status'

# Afficher les journaux d'un service.
# Utilisation : svclogs <service> [-f]
alias svclogs='journalctl -u'


# ----- Git : état / inspection -----------------------------------

# Afficher l'état standard du dépôt.
alias gs='git status'

# Afficher un état compact du dépôt.
alias gst='git status -sb'

# Afficher uniquement les fichiers modifiés ou non suivis.
alias gss="git status --short --untracked-files=all | sed 's/^...//'"

# Afficher uniquement les fichiers TypeScript (.ts et .tsx) modifiés ou non suivis.
alias gsts="gss | grep -E '\.tsx?$'"

# Afficher la branche actuelle.
alias gb='git branch --show-current'

# Afficher les modifications non indexées.
alias gd='git diff'

# Afficher les modifications indexées.
alias gds='git diff --staged'

# Afficher un graphe compact des 20 derniers commits.
alias glog='git log --oneline --graph --decorate -20'

# Afficher uniquement les chemins des fichiers modifiés ou créés dans le dernier commit.
alias gl='git show --pretty="" --name-only HEAD'

# ----- Git : synchronisation -------------------------------------

# Récupérer les changements distants sans créer de commit de fusion.
alias gp='git pull --ff-only'

# ----- Git : branches --------------------------------------------

# Changer de branche.
alias gsw='git switch'

# Créer une nouvelle branche et basculer dessus.
alias gnew='git switch -c'

# Annuler toutes les modifications locales et supprimer les fichiers non suivis.
# Attention : opération destructive, les fichiers ignorés restent préservés.
alias gclean='git reset --hard HEAD && git clean -fd'

# Créer une nouvelle branche avec git checkout et basculer dessus.
# Utilisation : gcb <branche>
function gcb {
    if [ "$#" -ne 1 ]; then
        printf 'Usage: gcb <branch>\n' >&2
        return 2
    fi

    git check-ref-format --branch "$1" >/dev/null || return
    git checkout -b "$1"
}

# ----- Mise à jour depuis le dépôt Git ----------------------------
# Le chemin est capturé au chargement, quel que soit le dossier courant.
_DEV_SHELL_DIRECTORY=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
function dev-shell-update {
    bash "$_DEV_SHELL_DIRECTORY/update.bash" "$@"
}

ghnext() {
  local data

  data=$(gh api graphql --paginate \
    -F owner='{owner}' \
    -F name='{repo}' \
    -f query='
    query($owner: String!, $name: String!, $endCursor: String) {
      repository(owner: $owner, name: $name) {
        issues(
          first: 100
          after: $endCursor
          states: [OPEN, CLOSED]
          labels: ["ready-for-agent"]
          orderBy: {field: CREATED_AT, direction: ASC}
        ) {
          pageInfo {
            hasNextPage
            endCursor
          }
          nodes {
            number
            title
            state
            stateReason
            parent {
              number
            }
            subIssues(first: 1) {
              totalCount
            }
            issueDependenciesSummary {
              blockedBy
            }
          }
        }
      }
    }' --jq '.data.repository.issues.nodes') || return 1

  jq -sr '
    add
    | map(select(
        .parent != null
        and .subIssues.totalCount == 0
        and .stateReason != "NOT_PLANNED"
      )) as $all
    | ($all | length) as $total
    | ($all | map(select(.state == "CLOSED")) | length) as $done
    | ($all | map(select(.state == "OPEN"))) as $open
    | ($open | length) as $remaining
    | ($open | map(select(
        .issueDependenciesSummary.blockedBy == 0
      ))) as $ready
    | ($ready | length) as $available
    | ($remaining - $available) as $blocked
    | (if $total > 0
       then (($done / $total * 10000 | round) / 100)
       else 0 end) as $progress
    |
    if $total == 0 then
      "⚠️  Aucune sous-issue correspondante."
    elif $remaining == 0 then
      "🎉 Toutes les issues sont terminées !"
    elif $available == 0 then
      "🔒 Toutes les issues restantes sont bloquées."
    else
      "🚀 Prochaine issue",
      "   #\($ready[0].number) \($ready[0].title)",
      "   Parent : #\($ready[0].parent.number)"
    end,
    "",
    "📊 Avancement",
    "   ✅ Terminées    : \($done)/\($total)",
    "   📋 Restantes    : \($remaining)",
    "   🟢 Disponibles  : \($available)",
    "   🔒 Bloquées     : \($blocked)",
    "   📈 Progression  : \($progress) %"
  ' <<< "$data"
}

alias t33='t3 | rg -i 'pairingUrl''
alias ghil="gh issue list -L 10000"

# ============================================================
# CODEX - GESTION DU QUOTA
# ============================================================

# ------------------------------------------------------------
# QTX - Calcul manuel
# Usage : qtx 73 6 5
# ------------------------------------------------------------

qtx() {
    if [[ $# -ne 3 ||
          ! $1 =~ ^[0-9]+$ ||
          ! $2 =~ ^[0-9]+$ ||
          ! $3 =~ ^[0-9]+$ ]]; then
        echo "Usage : qtx <pourcentage restant> <jours> <heures>"
        echo "Exemple : qtx 73 6 5"
        return 1
    fi

    LC_ALL=C awk -v reste="$1" -v jours="$2" -v heures="$3" '
    BEGIN {
        if (reste > 100 || heures >= 24 || jours + heures == 0) {
            print "Erreur : valeurs incorrectes."
            exit 1
        }

        total_heures = jours * 24 + heures
        duree = total_heures / 24
        periode = duree < 1 ? 1 : duree

        marge = (total_heures <= 24) ? 0 : 0.02

        budget = int(reste / periode)
        conseille = int(reste * (1 - marge) / periode)
        objectif = reste - conseille

        vert = "\033[1;32m"
        jaune = "\033[1;33m"
        rouge = "\033[1;31m"
        cyan = "\033[1;36m"
        blanc = "\033[1;37m"
        reset = "\033[0m"

        print ""
        print cyan "╭──────────────────────────────────────────╮"
        print      "│       CODEX - CALCUL MANUEL              │"
        print      "╰──────────────────────────────────────────╯" reset
        print ""

        printf "  Quota restant         %s%d %%%s\n", blanc, reste, reset
        printf "  Réinitialisation      %d jours et %d heures\n", jours, heures
        print ""

        printf "  Budget quotidien      %s%d %%%s\n", jaune, budget, reset
        printf "  Budget conseillé      %s%d %%%s\n", vert, conseille, reset
        printf "  Marge de sécurité     %d %%\n", marge * 100
        print ""

        if (reste == 0) {
            printf "  %s🔴 Quota épuisé%s\n", rouge, reset
        } else if (total_heures <= 24) {
            printf "  %s🚀 Dernières 24h - Marge désactivée%s\n", vert, reset
            printf "  %s   Quota utilisable intégralement%s\n", vert, reset
        } else {
            printf "  %s🛑 Arrêt conseillé à %d %% restants%s\n", rouge, objectif, reset
        }

        print ""
    }'
}


# ------------------------------------------------------------
# QTXAUTO - Suivi automatique du quota Codex
# Usage : qtxauto
# Usage : qtxauto reset
# ------------------------------------------------------------

qtxauto() {

    if ! command -v python3 >/dev/null 2>&1; then
        echo "Erreur : Python 3 est introuvable."
        return 1
    fi

    if ! command -v codex >/dev/null 2>&1; then
        echo "Erreur : Codex est introuvable."
        return 1
    fi

    python3 - "$@" <<'PYTHON'
import os
import sys
import json
import math
import time
import signal
import fcntl
import tempfile
import subprocess

from pathlib import Path
from datetime import datetime
from zoneinfo import ZoneInfo


# ------------------------------------------------------------
# Configuration
# ------------------------------------------------------------

MARGE = 0.02
FUSEAU = ZoneInfo("Europe/Paris")

DOSSIER = Path.home() / ".local" / "state" / "qtx"
FICHIER = DOSSIER / "budget.json"

VERT = "\033[1;32m"
JAUNE = "\033[1;33m"
ROUGE = "\033[1;31m"
CYAN = "\033[1;36m"
BLANC = "\033[1;37m"
RESET = "\033[0m"


# ------------------------------------------------------------
# Arguments
# ------------------------------------------------------------

if sys.argv[1:] not in ([], ["reset"]):
    sys.exit("Usage : qtxauto [reset]")

forcer_reset = sys.argv[1:] == ["reset"]


# ------------------------------------------------------------
# Communication avec Codex
# ------------------------------------------------------------

def expiration(signum, frame):
    raise TimeoutError("Codex ne répond pas après 20 secondes.")


def recuperer_quotas():

    processus = subprocess.Popen(
        ["codex", "app-server"],
        stdin=subprocess.PIPE,
        stdout=subprocess.PIPE,
        stderr=subprocess.DEVNULL,
        text=True,
        encoding="utf-8"
    )

    def envoyer(message):
        processus.stdin.write(json.dumps(message) + "\n")
        processus.stdin.flush()

    def recevoir(identifiant):

        for ligne in processus.stdout:

            try:
                message = json.loads(ligne)
            except json.JSONDecodeError:
                continue

            if message.get("id") != identifiant:
                continue

            if "error" in message:
                raise RuntimeError(
                    message["error"].get(
                        "message",
                        "Erreur Codex"
                    )
                )

            return message["result"]

        raise RuntimeError("Connexion à Codex interrompue.")

    signal.signal(signal.SIGALRM, expiration)
    signal.alarm(20)

    try:
        envoyer({
            "id": 1,
            "method": "initialize",
            "params": {
                "clientInfo": {
                    "name": "qtx",
                    "title": "QTX",
                    "version": "1.1.0"
                }
            }
        })

        recevoir(1)

        envoyer({
            "method": "initialized",
            "params": {}
        })

        envoyer({
            "id": 2,
            "method": "account/rateLimits/read"
        })

        resultat = recevoir(2)

        groupes = resultat.get("rateLimitsByLimitId") or {}

        return (
            groupes.get("codex")
            or resultat.get("rateLimits")
            or {}
        )

    finally:
        signal.alarm(0)

        if processus.poll() is None:
            processus.terminate()

            try:
                processus.wait(timeout=2)
            except subprocess.TimeoutExpired:
                processus.kill()
                processus.wait()


try:
    quotas = recuperer_quotas()

except Exception as erreur:
    print(f"\n{ROUGE}Erreur : {erreur}{RESET}")
    print("Vérifie ta connexion avec : codex login status")
    print("Alternative manuelle : qtx 73 6 5\n")
    sys.exit(1)


# ------------------------------------------------------------
# Identification des quotas
# ------------------------------------------------------------

quota_5h = None
quota_semaine = None

for cle in ("primary", "secondary"):

    fenetre = quotas.get(cle)

    if not fenetre:
        continue

    minutes = fenetre.get("windowDurationMins")

    if minutes == 300:
        quota_5h = fenetre

    elif minutes == 10080:
        quota_semaine = fenetre


if not quota_semaine:
    sys.exit(
        "Quota hebdomadaire indisponible. "
        "Vérifie ta connexion avec codex login status."
    )


# ------------------------------------------------------------
# Fonctions utilitaires
# ------------------------------------------------------------

def restant(fenetre):
    return max(
        0,
        min(100, math.floor(100 - fenetre["usedPercent"]))
    )


def date_reset(timestamp):
    return datetime.fromtimestamp(
        timestamp,
        FUSEAU
    ).strftime("%d/%m/%Y à %Hh%M")


def duree_restante(secondes):
    minutes = max(0, math.ceil(secondes / 60))
    jours, minutes = divmod(minutes, 1440)
    heures, minutes = divmod(minutes, 60)

    return f"{jours}j {heures}h {minutes:02d}min"


def barre(pourcentage):

    remplissage = round(pourcentage / 5)

    if pourcentage >= 50:
        couleur = VERT
    elif pourcentage >= 20:
        couleur = JAUNE
    else:
        couleur = ROUGE

    graphique = (
        "█" * remplissage
        + "░" * (20 - remplissage)
    )

    return f"{couleur}{graphique}{RESET}"


def afficher(label, valeur, couleur=BLANC):
    print(f"  {label:<26}{couleur}{valeur}{RESET}")


# ------------------------------------------------------------
# Calcul du quota hebdomadaire
# ------------------------------------------------------------

maintenant = time.time()

aujourdhui = datetime.fromtimestamp(
    maintenant,
    FUSEAU
).date().isoformat()

reset_semaine = quota_semaine.get("resetsAt")

if not reset_semaine:
    sys.exit("Date de réinitialisation indisponible.")

secondes_restantes = reset_semaine - maintenant

if secondes_restantes <= 0:
    sys.exit(
        "Quota en cours de réinitialisation. "
        "Relance qtxauto."
    )

reste = restant(quota_semaine)

derniere_journee = secondes_restantes <= 86400

marge_active = 0 if derniere_journee else MARGE


# ------------------------------------------------------------
# Memorisation du budget quotidien
# ------------------------------------------------------------

DOSSIER.mkdir(
    parents=True,
    exist_ok=True,
    mode=0o700
)

with open(DOSSIER / "budget.lock", "a") as verrou:

    fcntl.flock(verrou, fcntl.LOCK_EX)

    try:
        donnees = json.loads(FICHIER.read_text())
    except (FileNotFoundError, json.JSONDecodeError):
        donnees = {}

    nouveau_budget = (
        forcer_reset
        or donnees.get("date") != aujourdhui
        or donnees.get("reset") != reset_semaine
        or "debut" not in donnees
        or "budget" not in donnees
    )

    if nouveau_budget:

        periode = max(
            1,
            secondes_restantes / 86400
        )

        budget = math.floor(
            reste * (1 - marge_active) / periode
        )

        donnees = {
            "date": aujourdhui,
            "reset": reset_semaine,
            "debut": reste,
            "budget": budget,
            "heure": datetime.now(FUSEAU).strftime("%Hh%M")
        }

        with tempfile.NamedTemporaryFile(
            mode="w",
            dir=DOSSIER,
            delete=False
        ) as temporaire:

            json.dump(
                donnees,
                temporaire,
                indent=2
            )

        os.replace(temporaire.name, FICHIER)


# ------------------------------------------------------------
# Calcul de la consommation quotidienne
# ------------------------------------------------------------

debut = donnees["debut"]
budget = donnees["budget"]

consomme = max(0, debut - reste)

if derniere_journee:
    budget = debut

objectif = max(0, debut - budget)

disponible = max(0, reste - objectif)

depassement = max(0, objectif - reste)


# ------------------------------------------------------------
# Affichage
# ------------------------------------------------------------

print()
print(f"{CYAN}╭──────────────────────────────────────────╮")
print("│       CODEX - SUIVI AUTOMATIQUE          │")
print(f"╰──────────────────────────────────────────╯{RESET}")
print()


# Quota 5 heures

if quota_5h:

    reste_5h = restant(quota_5h)

    print(f"  {CYAN}QUOTA 5 HEURES{RESET}")
    print(f"  {barre(reste_5h)}  {reste_5h} % restants")

    if quota_5h.get("resetsAt"):

        afficher(
            "Réinitialisation",
            date_reset(quota_5h["resetsAt"])
        )

        afficher(
            "Temps restant",
            duree_restante(
                quota_5h["resetsAt"] - maintenant
            )
        )

    print()


# Quota hebdomadaire

print(f"  {CYAN}QUOTA HEBDOMADAIRE{RESET}")

print(f"  {barre(reste)}  {reste} % restants")

afficher(
    "Quota consommé",
    f"{100 - reste} %"
)

afficher(
    "Réinitialisation",
    date_reset(reset_semaine)
)

afficher(
    "Temps restant",
    duree_restante(secondes_restantes)
)

print()


# Suivi quotidien

print(f"  {CYAN}SUIVI DU JOUR{RESET}")

afficher(
    "Premier relevé",
    donnees.get("heure", "--")
)

afficher(
    "Quota au premier relevé",
    f"{debut} %"
)

afficher(
    "Quota actuel",
    f"{reste} %"
)

afficher(
    "Budget quotidien",
    f"{budget} %",
    JAUNE
)

afficher(
    "Marge de sécurité",
    f"{round(marge_active * 100)} %"
)

afficher(
    "Consommé depuis relevé",
    f"{consomme} %"
)

couleur = VERT if disponible > 0 else ROUGE

afficher(
    "Encore disponible",
    f"{disponible} %",
    couleur
)

print()


# Etat du budget

if reste == 0:

    print(
        f"  {ROUGE}🔴 Quota hebdomadaire épuisé{RESET}"
    )

elif derniere_journee:

    print(
        f"  {VERT}🚀 Dernières 24h - Marge désactivée{RESET}"
    )

    print(
        f"  {VERT}   Quota utilisable : {reste} %{RESET}"
    )

elif depassement > 0:

    print(
        f"  {ROUGE}🔴 Budget dépassé de "
        f"{depassement} points{RESET}"
    )

elif disponible == 0:

    print(
        f"  {ROUGE}🛑 Budget quotidien atteint{RESET}"
    )

elif disponible <= 2:

    print(
        f"  {JAUNE}🟠 Attention, budget bientôt atteint{RESET}"
    )

else:

    print(
        f"  {VERT}🟢 Tu peux continuer{RESET}"
    )


# Seuil d'arret

if not derniere_journee and reste > 0:

    print(
        f"  {ROUGE}🛑 Arrêt conseillé à "
        f"{objectif} % restants{RESET}"
    )


# Verification du quota 5 heures

if quota_5h and restant(quota_5h) == 0:

    print(
        f"  {ROUGE}⚠️ Quota de 5 heures épuisé{RESET}"
    )

print()

if nouveau_budget:

    print(
        f"  {CYAN}Budget quotidien enregistré.{RESET}"
    )

    print()

PYTHON
}
