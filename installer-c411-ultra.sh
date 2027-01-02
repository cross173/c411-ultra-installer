#!/usr/bin/env bash
# Fresh rootless C411 installation only. No torrent migration or media setup.
set -euo pipefail
umask 077

die() { printf 'Arrêt : %s\n' "$*" >&2; exit 1; }
usage() {
  cat <<'EOF'
Usage : bash installer-c411-ultra.sh [--port-app N --port-pairs N]
                                   [--version X.Y.Z] [--diagnostic] [--essai-isole]

À lancer en SSH sur Ultra.cc avec ton compte habituel, sans sudo.
Sans ports indiqués, deux ports libres seront proposés par app-ports free.
Le script demande confirmation avant de télécharger ou d'installer.
--essai-isole teste le même parcours dans un dossier et un service distincts.
--diagnostic examine aussi une installation existante, sans rien modifier.
Une installation existante est laissée intacte : pas de mise à jour/migration.
Le serveur utilise systemctl --user, sans tmux ni service système.
Version par défaut : dernière version officielle (latest).
Le port application doit être attribué en TCP/UDP.
Le serveur n'est démarré que si le binaire propose --strict-ports.
EOF
}

PORT_APP= PORT_PAIRS= VERSION= DIAGNOSTIC=0 ISOLATED=0
while [ $# -gt 0 ]; do
  case "$1" in
    --help|--aide|-h) usage; exit 0 ;;
    --diagnostic) DIAGNOSTIC=1; shift ;;
    --essai-isole) ISOLATED=1; shift ;;
    --port-app|--port-pairs|--version)
      [ $# -ge 2 ] || die "Valeur manquante pour $1."
      case "$1" in
        --port-app) PORT_APP=$2 ;;
        --port-pairs) PORT_PAIRS=$2 ;;
        --version) VERSION=$2 ;;
      esac
      shift 2 ;;
    *) die "Option inconnue : $1" ;;
  esac
done

[ "$(uname -s)" = Linux ] || die "Ce script se lance sur le slot Ultra en SSH, pas sur ton Mac."
[ "$(id -u)" -ne 0 ] || die "Utilise ton compte normal, sans root ni sudo."
for command_name in curl python3 systemctl journalctl app-ports ss; do
  command -v "$command_name" >/dev/null 2>&1 || die "Outil manquant : $command_name."
done
[ -d "${HOME:-}" ] || die "Dossier personnel introuvable."
if [ -z "${XDG_RUNTIME_DIR:-}" ] && [ -d "/run/user/$(id -u)" ]; then
  export XDG_RUNTIME_DIR="/run/user/$(id -u)"
fi
systemctl --user show-environment >/dev/null 2>&1 ||
  die "Le gestionnaire systemd utilisateur ne répond pas. Rien n'est installé ; vérifier la session SSH avec Ultra."
LINGER=inconnu
if command -v loginctl >/dev/null 2>&1; then
  LINGER=$(loginctl show-user "$(id -u)" -p Linger --value 2>/dev/null) || LINGER=inconnu
fi
case "$LINGER" in
  yes) printf 'Persistance utilisateur : Linger=yes. Le démarrage sans session SSH devra être testé.\n' ;;
  no) printf 'Persistance utilisateur : Linger=no. Maintien hors connexion et démarrage sans SSH à confirmer avec Ultra.\n' ;;
  *) printf 'Persistance utilisateur : indéterminée. Maintien hors connexion et démarrage sans SSH à vérifier sur le slot.\n' ;;
esac
for variable_name in XDG_CONFIG_HOME XDG_DATA_HOME XDG_STATE_HOME; do
  variable_value=${!variable_name:-}
  case "$variable_value" in ''|"$HOME"/*) ;; *) die "$variable_name pointe hors du home." ;; esac
done
for variable_name in C411_INSTALL_ENV_FILE C411_INSTALL_MANIFEST_SHA256 INSTALL_SH_ROOT; do
  [ -z "${!variable_name:-}" ] || die "Ouvre une session SSH sans la variable héritée $variable_name."
done
[ -z "$VERSION" ] || [[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "Version attendue : X.Y.Z."

BIN="$HOME/.local/bin/c411-seedbox"
STATE="$HOME/.local/share/c411-seedbox"
CONF="$HOME/.config/c411-seedbox-ultra"
DOWNLOADS="$HOME/downloads/c411"
UNIT_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user"
SERVICE=c411-seedbox.service
TESTROOT="$HOME/.local/share/c411-ultra-essai"
if [ "$ISOLATED" -eq 1 ]; then
  BIN="$TESTROOT/bin/c411-seedbox"
  STATE="$TESTROOT/state"
  CONF="$TESTROOT/config"
  DOWNLOADS="$TESTROOT/downloads"
  SERVICE=c411-seedbox-ultra-essai.service
  [ ! -e "$TESTROOT" ] && [ ! -L "$TESTROOT" ] || die "Un essai existe déjà : $TESTROOT. Aucun remplacement."
  printf 'Essai séparé : %s ; service %s.\n' "$TESTROOT" "$SERVICE"
fi
UNIT="$UNIT_DIR/$SERVICE"
WORK= STARTED=0 OWN_STATE=0 COMMITTED=0
EXISTING_INSTALL=0
existing_install() {
  if [ "$DIAGNOSTIC" -eq 0 ]; then die "$1 Aucun remplacement automatique."; fi
  EXISTING_INSTALL=1
}

# The official installer can migrate an old c411d identity. This wrapper
# deliberately refuses that situation before invoking it.
targets=("$BIN" "$STATE" "$CONF" "$UNIT" "$UNIT.d")
if [ "$ISOLATED" -eq 0 ]; then
  targets+=("${XDG_DATA_HOME:-$HOME/.local/share}/c411-seedbox" "${XDG_CONFIG_HOME:-$HOME/.config}/c411-seedbox")
fi
for existing in "${targets[@]}" "$HOME/.local/bin/c411d" \
  "$HOME/.local/share/c411d" "${XDG_DATA_HOME:-$HOME/.local/share}/c411d"; do
  [ ! -e "$existing" ] && [ ! -L "$existing" ] || existing_install "Installation existante : $existing."
done
if systemctl --user cat "$SERVICE" >/dev/null 2>&1; then
  existing_install "Un service utilisateur $SERVICE existe déjà."
fi
if [ "$ISOLATED" -eq 0 ] && command -v tmux >/dev/null 2>&1 && tmux has-session -t '=c411-seedbox' 2>/dev/null; then
  existing_install "Une ancienne session tmux c411-seedbox existe déjà."
fi
if [ "$DIAGNOSTIC" -eq 1 ] && [ "$EXISTING_INSTALL" -eq 1 ]; then
  printf '\nInstallation existante détectée : diagnostic uniquement, aucune migration.\n'
  if [ -x "$BIN" ]; then "$BIN" --version; fi
  systemctl --user show "$SERVICE" -p LoadState -p ActiveState -p SubState -p Restart -p RestartUSec
  printf 'Activation du service : '
  systemctl --user is-enabled "$SERVICE" || true
  diagnostic_pid=$(systemctl --user show "$SERVICE" -p MainPID --value)
  if [[ "$diagnostic_pid" =~ ^[0-9]+$ ]] && [ "$diagnostic_pid" -gt 0 ]; then
    printf 'Sockets actuels du processus (protocole, adresse locale) :\n'
    listeners=$(ss -Htulnp) || die "Impossible de lire les sockets du processus."
    current_sockets=$(printf '%s\n' "$listeners" |
      awk -v pid="$diagnostic_pid" 'index($0,"pid=" pid ","){print $1, $5}' | sort -u)
    if [ -n "$current_sockets" ]; then printf '%s\n' "$current_sockets"
    else printf 'Aucun socket visible pour ce PID ; le diagnostic réseau reste incomplet.\n'; fi
  fi
  printf '\nLes ports proposés ci-dessous concernent une nouvelle installation ; ils ne remplacent aucun réglage existant.\n'
fi

# Resolve symlinks before permitting writes; a displayed /home path may itself
# be a legitimate symlink on Ultra, so compare both paths after resolution.
python3 -I - "$HOME" "$HOME/.cache" "$BIN" "$STATE" "$CONF" "$DOWNLOADS" "$UNIT_DIR" <<'PY'
import os, sys
root = os.path.realpath(sys.argv[1])
for path in sys.argv[2:]:
    real = os.path.realpath(path)
    if os.path.commonpath([root, real]) != root or real == root:
        sys.exit('Chemin effectif hors du home : ' + path)
PY

FREE=$(app-ports free) || die "app-ports free a échoué."
PORTS=$(printf '%s\n' "$FREE" | awk '$1 ~ /^[0-9]+$/ && $1 >= 1024 && $1 <= 65535 { print $1 }' | sort -nu)
[ -n "$PORTS" ] || die "Aucun port libre reconnu dans la sortie app-ports free."
occupied() {
  local listeners
  listeners=$(ss -Htuln) || die "Impossible de lire les ports avec ss."
  printf '%s\n' "$listeners" | awk -v p="$1" '{n=split($5,a,":"); if(a[n]==p) found=1} END{exit !found}'
}
available() {
  [[ "$1" =~ ^[0-9]+$ ]] && [ "$1" -ge 1024 ] && [ "$1" -le 65535 ] &&
    printf '%s\n' "$PORTS" | grep -qx "$1" && ! occupied "$1"
}
if [ -z "$PORT_APP" ]; then
  for candidate in $PORTS; do
    if [ "$candidate" != "$PORT_PAIRS" ] && available "$candidate"; then PORT_APP=$candidate; break; fi
  done
fi
if [ -z "$PORT_PAIRS" ]; then
  for candidate in $PORTS; do
    if [ "$candidate" != "$PORT_APP" ] && available "$candidate"; then PORT_PAIRS=$candidate; break; fi
  done
fi
available "$PORT_APP" || die "Port de l'application absent des ports libres Ultra ou déjà occupé."
available "$PORT_PAIRS" || die "Port des pairs absent des ports libres Ultra ou déjà occupé."
[ "$PORT_APP" != "$PORT_PAIRS" ] || die "Deux ports différents sont nécessaires."
printf 'Application : %s/TCP\nTransport peer : %s/UDP\nPairs BitTorrent : %s/TCP\nTéléchargements : %s\n' "$PORT_APP" "$PORT_APP" "$PORT_PAIRS" "$DOWNLOADS"
if [ "$DIAGNOSTIC" -eq 1 ]; then
  printf 'Diagnostic terminé. Aucun téléchargement ni changement effectué.\n'; exit 0
fi
[[ -t 0 ]] || die "Lance le fichier depuis un terminal SSH interactif pour répondre aux questions."
printf 'Le port de l’application doit aussi être attribué en UDP par Ultra.\n'
if [ "$ISOLATED" -eq 1 ]; then
  printf 'L’essai crée une identité indépendante ; ses fichiers pourront être supprimés après le test.\n'
fi
read -r -p 'Confirmer ces ports TCP/UDP et installer C411 pour ce compte ? [o/N] ' answer
case "$answer" in o|O|oui|Oui) ;; *) printf 'Installation annulée.\n'; exit 0 ;; esac

PRODUCTION_BEFORE=
production_snapshot() {
  systemctl --user show c411-seedbox.service -p MainPID -p ActiveState -p SubState || return 1
  systemctl --user is-enabled c411-seedbox.service || true
  python3 -I - "$HOME/.local/bin/c411-seedbox" "$HOME/.local/share/c411-seedbox/config.toml" "${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user/c411-seedbox.service" <<'PYPROD'
import hashlib, os, sys
for path in sys.argv[1:]:
    if os.path.isfile(path):
        with open(path, 'rb') as stream:
            print(hashlib.sha256(stream.read()).hexdigest())
    else:
        print('absent')
PYPROD
}
if [ "$ISOLATED" -eq 1 ]; then
  PRODUCTION_BEFORE=$(production_snapshot) || die 'État de la production impossible à relever.'
fi
cleanup() {
  local result=$?
  trap - EXIT
  if [ "$COMMITTED" -eq 0 ]; then
    if [ "$STARTED" -eq 1 ]; then
      systemctl --user show "$SERVICE" -p MainPID -p ActiveState -p SubState -p Result -p ExecMainCode -p ExecMainStatus >"$CONF/service-failure.log" 2>/dev/null || true
      if systemctl --user disable --now "$SERVICE" >/dev/null 2>&1; then
        printf 'Service créé arrêté et désactivé après échec du contrôle.\n'
      else
        printf "Impossible de confirmer l’arrêt du service créé. Vérifier systemctl --user status $SERVICE.\n" >&2
        result=1
      fi
    fi
    # Keep state/configuration if init has run: they may contain an identity.
    if [ "$OWN_STATE" -eq 1 ]; then
      printf 'Installation incomplète. Identité et configuration conservées : %s\n' "$STATE" >&2
    fi
  fi
  if [ "$ISOLATED" -eq 1 ]; then
    if production_after=$(production_snapshot) && [ "$production_after" = "$PRODUCTION_BEFORE" ]; then
      printf 'Installation habituelle : même état/PID, binaire, configuration et unité inchangés.\n'
    else
      printf 'Un changement de l’installation habituelle a été détecté pendant l’essai. Examiner avant de poursuivre.\n' >&2
      result=1
    fi
  fi
  [ -z "$WORK" ] || rm -rf -- "$WORK"
  exit "$result"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
mkdir -p "$HOME/.cache"
WORK=$(mktemp -d "$HOME/.cache/c411-ultra.XXXXXXXX")
mkdir "$WORK/tmp"

# This is the documented official manual installer. It verifies the signed
# release manifest and the binary. Do not replace it with the community script.
channel=${VERSION:-latest}
curl --fail --silent --show-error --location --proto '=https' --proto-redir '=https' \
  --connect-timeout 15 --max-time 120 \
  "https://app.c411.org/seedbox/$channel/install.sh" -o "$WORK/install.sh"
bash -n "$WORK/install.sh"
printf 'Préparation du binaire officiel ; aucun démarrage manuel ne sera nécessaire.\n'
installer_args=(--prefix "$WORK/bin" --state-dir "$WORK/stage-state" --no-init)
[ -z "$VERSION" ] || installer_args+=(--version "$VERSION")
(
  for name in ${!C411_SEEDBOX_@}; do
    [ "$name" = C411_SEEDBOX_TOKEN ] || unset "$name"
  done
  unset C411D_SITE C411D_TOKEN
  TMPDIR="$WORK/tmp" bash "$WORK/install.sh" "${installer_args[@]}"
) | sed '/^Start it, then pair a device:$/,$d'
# Preserve the official installer's failure through pipefail, and leave its
# stderr/token prompt attached to the terminal. Only its generic next steps
# are hidden: this wrapper owns initialization, startup and pairing.
STAGED="$WORK/bin/c411-seedbox"
[ -x "$STAGED" ] || die "Le binaire officiel n'a pas été installé dans le dossier temporaire."
RUN_HELP=$("$STAGED" run --help)
INIT_HELP=$("$STAGED" init --help)
if ! printf '%s\n' "$RUN_HELP" | grep -q -- '--strict-ports' ||
   ! printf '%s\n' "$INIT_HELP" | grep -q -- '--strict-ports'; then
  die "Cette version ne propose pas les ports stricts du PR 601. Aucun serveur démarré ; installation temporaire supprimée. Attendre une version officielle compatible."
fi

# Only explicit C411 configuration reaches init/run, never the install token
# or unrelated inherited C411_SEEDBOX_* variables.
if [ "$ISOLATED" -eq 1 ]; then
  mkdir -p "$(dirname "$TESTROOT")"
  mkdir "$TESTROOT" || die 'Le dossier d’essai vient d’apparaître. Aucun remplacement.'
  printf '%s\n' 'c411-ultra-essai-v1' >"$TESTROOT/.essai-c411"
fi
mkdir -p "$(dirname "$CONF")" "$(dirname "$STATE")" "$(dirname "$BIN")" "$DOWNLOADS"
mkdir "$CONF" || die "Le dossier de configuration vient d'être créé par une autre installation."
mkdir "$STATE" || die "Un état C411 vient d'apparaître. Il est laissé intact."
OWN_STATE=1
cat >"$CONF/server.env" <<EOF
C411_SEEDBOX_LISTEN__ADDR=0.0.0.0
C411_SEEDBOX_LISTEN__PORT=$PORT_APP
C411_SEEDBOX_LISTEN__STRICT_PORTS=true
C411_SEEDBOX_ENGINE__LISTEN_PORT=$PORT_PAIRS
C411_SEEDBOX_ENGINE__UPNP=false
C411_SEEDBOX_PEER__ENABLED=true
C411_SEEDBOX_PEER__PORT=$PORT_APP
C411_SEEDBOX_PEER__PORTMAP=false
C411_SEEDBOX_PEER__MDNS=false
C411_SEEDBOX_PEER__PUNCH=false
C411_SEEDBOX_RENDEZVOUS__ENABLED=false
C411_SEEDBOX_WEB__ENABLED=false
EOF
{
  printf '#!/usr/bin/env bash\nset -euo pipefail\n'
  printf 'C411_BIN=%q\nC411_STATE=%q\nC411_ENV=%q\n' "$BIN" "$STATE" "$CONF/server.env"
  cat <<'EOF'
for name in ${!C411_SEEDBOX_@}; do unset "$name"; done
unset C411D_TOKEN C411D_SITE
set -a
. "$C411_ENV"
set +a
exec "$C411_BIN" --state-dir "$C411_STATE" run --strict-ports --allow-public
EOF
} >"$CONF/run.sh"
if [ "$ISOLATED" -eq 1 ]; then
  {
    printf '#!/usr/bin/env bash\nset -euo pipefail\numask 077\n'
    printf 'ACCOUNT_ROOT=%q\nTESTROOT=%q\nUNIT=%q\nSERVICE=%q\n' "$HOME" "$TESTROOT" "$UNIT" "$SERVICE"
    cat <<'CLEAN'
fail() { printf 'Nettoyage refusé : %s\n' "$*" >&2; exit 1; }
[[ -t 0 ]] || fail 'Lancer depuis une session SSH interactive.'
[ "$SERVICE" = c411-seedbox-ultra-essai.service ] || fail 'Nom de service inattendu.'
[ ! -L "$TESTROOT" ] && [ ! -L "$UNIT" ] || fail 'Chemin symbolique inattendu.'
[ -f "$TESTROOT/.essai-c411" ] && [ "$(cat "$TESTROOT/.essai-c411")" = c411-ultra-essai-v1 ] || fail 'Marqueur de l’essai absent.'
python3 -I - "$ACCOUNT_ROOT" "$TESTROOT" "$UNIT" <<'PYCLEAN'
import os, sys
root, test, unit = map(os.path.realpath, sys.argv[1:])
if test != os.path.join(root, '.local/share/c411-ultra-essai'):
    sys.exit('Dossier d’essai inattendu ; aucun nettoyage.')
if os.path.commonpath([root, unit]) != root or unit == root:
    sys.exit('Unité hors du compte ; aucun nettoyage.')
PYCLEAN
if [ -e "$UNIT" ]; then
  grep -Fq 'c411-ultra-essai/config/run.sh' "$UNIT" || fail 'Le fichier unité ne correspond pas à cet essai.'
elif systemctl --user cat "$SERVICE" >/dev/null 2>&1; then
  fail 'Une unité est chargée sans son fichier attendu. Examiner avant nettoyage.'
fi
printf 'Ce nettoyage supprime uniquement le service de test et TOUT son dossier : %s\n' "$TESTROOT"
read -r -p 'Supprimer définitivement cet essai et ses téléchargements ? [o/N] ' answer
case "$answer" in o|O|oui|Oui) ;; *) printf 'Nettoyage annulé.\n'; exit 0 ;; esac
if [ -e "$UNIT" ]; then
  systemctl --user disable --now "$SERVICE" || fail 'Arrêt/désactivation impossible ; fichiers conservés.'
  rm -- "$UNIT"
  systemctl --user daemon-reload
fi
rm -rf -- "$TESTROOT"
printf 'Essai supprimé. Installation habituelle conservée.\n'
CLEAN
  } >"$TESTROOT/nettoyer.sh"
  chmod 700 "$TESTROOT/nettoyer.sh"
fi
chmod 600 "$CONF/server.env"
chmod 700 "$CONF/run.sh"
install -m 755 "$STAGED" "$BIN"
with_server_environment() (
  for name in ${!C411_SEEDBOX_@}; do unset "$name"; done
  unset C411D_TOKEN C411D_SITE
  set -a; . "$CONF/server.env"; set +a
  "$BIN" --state-dir "$STATE" "$@"
)
with_server_environment init --strict-ports --downloads "$DOWNLOADS" >"$CONF/init.log" 2>&1 ||
  die "Initialisation en échec. Voir $CONF/init.log ; ne supprimer aucun fichier."
with_server_environment ports --offline --check >"$CONF/preflight.log" 2>&1 ||
  die "Précontrôle natif des ports en échec. Aucun serveur démarré. Voir $CONF/preflight.log"
# A gated download token, if retained by the official installer, stays private.
# Do not print it or copy unknown temporary state into the installed identity.

available "$PORT_APP" && available "$PORT_PAIRS" || die "Un port est devenu occupé pendant l'installation. Aucun démarrage."
mkdir -p "$UNIT_DIR"
# noclobber prevents replacing a unit created by another concurrent installer.
(
  set -o noclobber
  cat >"$UNIT" <<EOF
[Unit]
Description=C411 seedbox — Ultra, compte utilisateur
StartLimitIntervalSec=60
StartLimitBurst=3

[Service]
Type=simple
ExecStart=/bin/bash "%h/${CONF#"$HOME"/}/run.sh"
Restart=on-failure
RestartSec=5
TimeoutStopSec=30
UMask=0077
Nice=10
StandardOutput=journal
StandardError=journal
SyslogIdentifier=c411-seedbox

[Install]
WantedBy=default.target
EOF
) || die "Impossible de créer le service utilisateur sans remplacer un fichier existant."
systemctl --user daemon-reload
STARTED=1
systemctl --user start "$SERVICE" ||
  die "Le service n'a pas démarré. Diagnostic : journalctl --user -u $SERVICE -n 50 --no-pager"
# MainPID alone can describe a process that is still starting. Wait for a
# healthy local API and readable /proc belonging to the SAME active PID.
# Startup transitions are tolerated within this bounded window. Once ready,
# the PID is pinned for all native and independent socket checks.
PID=0
READY=0
printf 'Attente du démarrage du service et de son API…\n'
for attempt in {1..60}; do
  if systemctl --user is-failed --quiet "$SERVICE"; then
    die "Le service est en échec. Lire : journalctl --user -u $SERVICE -n 50 --no-pager"
  fi
  if systemctl --user is-active --quiet "$SERVICE"; then
    candidate_pid=$(systemctl --user show "$SERVICE" -p MainPID --value)
    if [[ "$candidate_pid" =~ ^[0-9]+$ ]] && [ "$candidate_pid" -gt 0 ] &&
       with_server_environment status --quiet >/dev/null 2>&1; then
      if python3 -I - "$candidate_pid" >/dev/null 2>&1 <<'PYREADY'
import os, sys
def process_visible():
    directory = '/proc/%d' % int(sys.argv[1])
    try:
        os.listdir(directory + '/fd')
        for table in ('tcp', 'tcp6', 'udp', 'udp6'):
            with open(directory + '/net/' + table):
                pass
    except OSError:
        return False
    return True
sys.exit(0 if process_visible() else 1)
PYREADY
      then
        current_pid=$(systemctl --user show "$SERVICE" -p MainPID --value)
        if [ "$candidate_pid" = "$current_pid" ] &&
           systemctl --user is-active --quiet "$SERVICE"; then
          PID=$current_pid
          READY=1
          break
        fi
      fi
    fi
  fi
  sleep 0.5
done
[ "$READY" -eq 1 ] || die "Service non prêt après 60 tentatives : API indisponible ou processus /proc inaccessible. Lire : journalctl --user -u $SERVICE -n 50 --no-pager"
check_live_ports() {
  local log=$1 attempt
  for attempt in {1..60}; do
    systemctl --user is-active --quiet "$SERVICE" || die 'Le service s’est arrêté pendant le contrôle des ports.'
    [ "$(systemctl --user show "$SERVICE" -p MainPID --value)" = "$PID" ] || die 'Le PID du service a changé pendant le contrôle des ports.'
    if with_server_environment ports --check --json >"$log" 2>&1; then
      python3 -I - "$log" <<'PYLIVE'
import json, sys
with open(sys.argv[1]) as stream:
    result = json.load(stream)
report = result.get('report', {})
if result.get('ok') is not True or report.get('mode') != 'live' or report.get('strict_ports') is not True:
    sys.exit('Le diagnostic doit confirmer un rapport live en ports stricts ; refus du résultat hors ligne.')
PYLIVE
      return
    fi
    # Only the published startup/unsupported-route response is retried.
    # Bind failures, invalid configuration and other errors stop immediately.
    if ! grep -Fq 'the running daemon does not expose /admin/ports' "$log"; then
      die "Contrôle natif des ports en échec : $log"
    fi
    [ "$attempt" -ne 1 ] || printf 'Rapport des ports indisponible ; attente du diagnostic live…\n'
    sleep 0.5
  done
  die "Diagnostic live des ports toujours indisponible après 60 tentatives : $log"
}
check_live_ports "$CONF/ports.log"
# Audit actual owned listening/unconnected sockets. The new strict-port
# preflight acts before startup; this independent check verifies the result.
if python3 -I - "$PID" "$PORT_APP" "$PORT_PAIRS" <<'PY'
import os, sys, time
pid, app, bt = map(int, sys.argv[1:])
def sockets():
    owned = set()
    for f in os.listdir('/proc/%d/fd' % pid):
        try: link = os.readlink('/proc/%d/fd/%s' % (pid, f))
        except FileNotFoundError: continue
        if link.startswith('socket:['): owned.add(link[8:-1])
    result = []
    for table in ('tcp', 'tcp6', 'udp', 'udp6'):
        with open('/proc/%d/net/%s' % (pid, table)) as f:
            for line in list(f)[1:]:
                fields = line.split()
                if fields[9] in owned and fields[3] == ('0A' if table.startswith('tcp') else '07'):
                    result.append((table, int(fields[1].rsplit(':', 1)[1], 16)))
    return result
for _ in range(60):
    try:
        current = sockets()
    except FileNotFoundError:
        sys.exit('Le PID du service n’est pas visible dans /proc : processus terminé, redémarré ou visibilité /proc limitée.')
    except PermissionError:
        sys.exit('Accès aux sockets du processus refusé ; contrôle des ports impossible.')
    bad = [(kind, port) for kind, port in current if (port not in (app, bt) if kind.startswith('tcp') else port != app)]
    if bad: sys.exit('Ports inattendus : %s. Arrêt du serveur.' % bad)
    tcp = {port for kind, port in current if kind.startswith('tcp')}
    udp = {port for kind, port in current if kind.startswith('udp')}
    if {app, bt} <= tcp and app in udp: break
    time.sleep(0.5)
else: sys.exit('Les ports TCP/UDP attendus ne sont pas prêts. Arrêt du serveur.')
print('Ports du processus vérifiés :', current)
PY
then
  :
else
  die "Contrôle des ports impossible. Lire : journalctl --user -u $SERVICE -n 50 --no-pager. Ne pas lancer run ou pair manuellement."
fi
systemctl --user is-active --quiet "$SERVICE" || die "Le service s'est arrêté pendant sa vérification."
[ "$(systemctl --user show "$SERVICE" -p MainPID --value)" = "$PID" ] ||
  die "Le service a redémarré pendant le contrôle des ports. Consulter le journal avant de poursuivre."
systemctl --user enable "$SERVICE"
COMMITTED=1
if [ "$ISOLATED" -eq 1 ]; then
  printf '\nEssai C411 installé ; service de test actif et activé.\n'
  printf 'Ajoute cette identité comme une NOUVELLE seedbox, sans retirer l’habituelle.\n'
  printf 'Après les tests, nettoyage : bash %q\n' "$TESTROOT/nettoyer.sh"
else
  printf '\nC411 installé ; service utilisateur actif et activé.\n'
fi
printf 'État : systemctl --user status %s --no-pager\n' "$SERVICE"
printf 'Journaux : journalctl --user -u %s -n 50 --no-pager\n' "$SERVICE"
printf 'Arrêter : systemctl --user stop %s\n' "$SERVICE"
printf 'Relancer : systemctl --user restart %s\n' "$SERVICE"
if [ "$LINGER" != yes ]; then
  printf 'Le démarrage sans connexion SSH reste à valider avec Ultra (Linger=%s).\n' "$LINGER"
fi
printf '\nAppairage : copie la ligne c411:// dans ton application, sans la partager.\n'
if ! with_server_environment pair --new; then
  printf "C411 est installé et actif, mais l'appairage a échoué. Pour réessayer :\n" >&2
  printf '  %q --state-dir %q pair --new\n' "$BIN" "$STATE" >&2
fi
