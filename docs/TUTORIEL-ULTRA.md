# Installer C411 sur Ultra — le guide pour débuter

**Votre objectif :** installer C411 sur votre serveur Ultra, le retrouver dans
l’application sur votre ordinateur et le laisser fonctionner quand vous fermez
le terminal.

Vous n’avez pas besoin de connaître Linux. Suivez les étapes dans l’ordre,
copiez une commande à la fois, puis appuyez sur **Entrée**.

> [!IMPORTANT]
> Ce guide concerne une **nouvelle installation**. Si C411 est déjà installé
> sur votre compte Ultra, arrêtez-vous au diagnostic de l’étape 4.
> L’installeur est encore en phase de test. Il ne migre pas un serveur existant.
> Pour un test séparé sur votre compte actuel, suivre plutôt le
> [guide du même compte Ultra](https://github.com/cross173/c411-ultra-installer/blob/main/docs/ESSAI-MEME-COMPTE.md).

### Le parcours

[1. Préparer ses accès](#1-préparer-ses-accès) →
[2. Ouvrir le terminal](#2-ouvrir-le-terminal-sur-son-ordinateur) →
[3. Se connecter à Ultra](#3-se-connecter-à-ultra) →
[4. Télécharger et vérifier](#4-télécharger-le-script-et-vérifier-le-compte) →
[5. Installer](#5-installer-c411-sur-ultra) →
[6. Relier C411](#6-relier-lapplication-c411-au-serveur) →
[7. Tester — facultatif](#7-faire-un-premier-test-facultatif) →
[8. Fermer le terminal — facultatif](#8-fermer-le-terminal-facultatif) →
[9. Envoyer son retour](#9-envoyer-son-retour)

**À propos des images :** les deux captures de connexion SSH proviennent de
la documentation officielle Ultra. Les panneaux « Exemple illustré » sont
des schémas avec des valeurs fictives, pas des captures de votre compte.

---

## 1. Préparer ses accès

Ouvrez le [panneau de contrôle Ultra](https://cp.ultra.cc) dans votre navigateur.
Sélectionnez votre service puis l’onglet **Connect**.

Relevez les informations de connexion SSH :

| Information | Ce qu’il faut utiliser |
| --- | --- |
| Utilisateur / Username | Le nom du compte de votre service Ultra |
| Serveur / Hostname | L’adresse SSH indiquée pour votre service |
| Mot de passe SSH/FTP | Le mot de passe du service, distinct de celui du panneau web |

Source : [retrouver ses accès SSH chez Ultra](https://docs.ultra.cc/connection-details/ssh/connect-to-your-ultra-slot-via-ssh).

Gardez aussi l’application C411 ouverte sur votre ordinateur, avec votre compte
connecté. Ne publiez jamais vos mots de passe ni vos jetons dans un message.

**Vous pouvez continuer lorsque :** vous avez votre utilisateur, votre adresse
SSH et votre mot de passe SSH/FTP.

## 2. Ouvrir le terminal sur son ordinateur

Le terminal est une fenêtre dans laquelle vous allez coller les commandes.
Choisissez les instructions correspondant à votre ordinateur.

### Sur Mac

1. Appuyez sur **⌘ Commande + Espace** pour ouvrir Spotlight.
2. Tapez **Terminal**.
3. Appuyez sur **Entrée**.

### Sur Windows

1. Ouvrez le menu **Démarrer**.
2. Tapez **PowerShell**.
3. Ouvrez **Windows PowerShell**. Le mode administrateur n’est pas nécessaire.

### Pour copier les commandes

Sur cette page GitHub, survolez un bloc de commande et utilisez son bouton de
copie, ou sélectionnez la commande entière.

- **Mac :** collez dans Terminal avec **⌘ + V**.
- **Windows :** collez dans PowerShell avec **Ctrl + V** ; selon votre version,
  un clic droit permet aussi de coller.
- Appuyez ensuite sur **Entrée** pour exécuter la commande.

Copiez seulement le contenu du bloc : ne tapez pas les caractères ``` ni le
mot `sh`. Ne recopiez pas le nom qui apparaît au début de la ligne du terminal.

## 3. Se connecter à Ultra

**À faire dans le terminal de votre ordinateur.**

Copiez cette commande et remplacez les deux valeurs en majuscules :

```sh
ssh VOTRE_UTILISATEUR@VOTRE_SERVEUR
```

Conservez le caractère `@` entre les deux. Ne mettez pas d’espace autour.
Utilisez l’adresse fournie par Ultra ; ne devinez pas le nom de domaine.

### À quoi cela ressemble

![Capture officielle Ultra : une commande SSH saisie dans une fenêtre Windows](images/ultra-connexion-ssh.png)

*Capture de la [documentation Ultra sur SSH](https://docs.ultra.cc/connection-details/ssh/connect-to-your-ultra-slot-via-ssh).
Le compte montré est celui de leur exemple : utilisez vos propres identifiants.*

### À la première connexion

Une question peut afficher `Are you sure you want to continue connecting` :

![Capture officielle Ultra : demande de confirmation lors de la première connexion SSH](images/ultra-premiere-connexion.png)

*Capture de la [documentation Ultra sur SSH](https://docs.ultra.cc/connection-details/ssh/connect-to-your-ultra-slot-via-ssh).
L’apparence varie entre Mac et Windows.*

Vérifiez l’adresse du serveur et son empreinte avec les informations Ultra.
Si elles correspondent au serveur attendu, tapez `yes` puis Entrée.
Si SSH annonce qu’une clé **déjà enregistrée a changé**, arrêtez-vous et
contactez Ultra avant de continuer.

Saisissez ensuite le mot de passe SSH/FTP et appuyez sur Entrée.
**Rien ne s’affiche pendant la saisie, pas même des étoiles : c’est normal.**

### Comment savoir que vous êtes connecté ?

Le début de ligne change et indique votre utilisateur et votre serveur Ultra :

![Schéma : différence entre le terminal local et la session SSH Ultra](images/01-reperer-la-session.png)

**À partir de maintenant, toutes les commandes vont dans cette session SSH.**
N’ajoutez pas `sudo`. Vous utilisez votre compte habituel.

## 4. Télécharger le script et vérifier le compte

### A. Télécharger

Copiez la commande entière ci-dessous dans SSH. Elle peut occuper plusieurs
lignes à l’écran, mais il s’agit d’une seule commande :

```sh
curl --fail --show-error --location --proto '=https' --proto-redir '=https' 'https://raw.githubusercontent.com/cross173/c411-ultra-installer/1d00cadb39ccc105fe641a7992f1db0240c2da46/installer-c411-ultra.sh' -o ~/installer-c411-ultra.sh
```

Cette commande enregistre le script dans votre dossier personnel sur Ultra.
Elle ne l’exécute pas encore. En cas d’erreur de téléchargement, arrêtez-vous
et transmettez le message avant de passer à la suite.

### B. Faire le diagnostic

```sh
bash ~/installer-c411-ultra.sh --diagnostic
```

Le diagnostic contrôle le compte et propose les ports de la nouvelle
installation. Il ne modifie rien et ne redémarre aucun service.

![Exemple illustré d’un diagnostic terminé avec deux numéros de ports](images/02-diagnostic.png)

Les numéros affichés chez vous peuvent être différents. **Ne recopiez pas
ceux de l’image.** La dernière ligne doit être :

```text
Diagnostic terminé. Aucun téléchargement ni changement effectué.
```

> [!WARNING]
> Si la sortie indique **« Installation existante détectée »**, ne lancez pas
> l’installation. Envoyez ce constat au responsable du test. Ne supprimez pas
> l’ancienne installation pour poursuivre ce guide.

### C. Comprendre les ports proposés

Un port est un numéro par lequel on contacte un programme sur le serveur.
Ici, le script utilise **deux numéros différents** :

| Ligne affichée | À quoi elle sert |
| --- | --- |
| Application : premier numéro/TCP | Connexion à l’API du serveur |
| Transport peer : même numéro/UDP | Connexion directe entre C411 et le serveur |
| Pairs BitTorrent : second numéro/TCP | Échanges des torrents |

Ces numéros doivent être attribués à votre compte Ultra, et le premier doit
être disponible **en TCP et UDP**. Le script examine `app-ports free` et les
ports occupés. En cas de doute sur l’attribution TCP/UDP, vérifiez auprès
d’Ultra avant de confirmer.

Référence : [commande des ports attribués chez Ultra](https://docs.ultra.cc/unofficial-ssh-utilities/assigned-ports-command).

**Vous pouvez continuer lorsque :** le diagnostic est terminé, aucune
installation existante n’est signalée et les ports sont bien attribués.

## 5. Installer C411 sur Ultra

Toujours dans SSH :

```sh
bash ~/installer-c411-ultra.sh
```

1. Relisez les ports et le dossier proposés.
2. À la question de confirmation, tapez **`o`** puis Entrée pour accepter.
3. Attendez la fin. Le script attend une API prête et un processus accessible
   avant de valider les ports. N’exécutez pas d’autres commandes pendant
   l’installation.

Le dossier prévu pour les téléchargements est `~/downloads/c411`.
Le caractère `~` représente votre dossier personnel sur Ultra.

### Aucun jeton à préparer

Le script télécharge par défaut la **dernière version officielle disponible**
(`latest`). Aucun jeton n’est à préparer à l’avance : suivez les instructions
de l’installeur officiel.

L’installeur officiel conserve un mécanisme de jeton pour les téléchargements
protégés. Si une demande **« Personal access token »** apparaît malgré tout,
interrompez l’installation avec **Ctrl + C** et faites vérifier le message
et la version utilisée. Aucun emplacement actuel de récupération d’un tel
jeton n’a été confirmé. Ne saisissez pas votre mot de passe Ultra ou votre
code d’appairage dans cette demande, et ne partagez aucun secret.

### Le résultat attendu

![Exemple illustré : installation terminée et emplacement du code d’appairage](images/03-installation.png)

La phrase de réussite est :

```text
C411 installé ; service utilisateur actif et activé.
```

Un lien commençant par `c411://` et éventuellement un QR code sont ensuite
affichés. Gardez la fenêtre ouverte pour l’étape suivante.

> [!CAUTION]
> Le code `c411://` permet d’associer un appareil à votre serveur.
> Ne l’envoyez à personne. Le QR code contient lui aussi les informations
> d’appairage : ne le partagez pas dans une capture d’écran.

Si un message commence par **« Arrêt »** ou si l’installation échoue,
ne supprimez aucun dossier et n’essayez pas des commandes trouvées au hasard.
Consultez l’aide en bas de cette page ou transmettez le message exact, sans secret.
Ne recopiez pas les phrases « Start it… » ou « Next: start the daemon… »
affichées par un outil intermédiaire : ne lancez ni `run` ni `pair` pour
contourner un échec de l’installation.

## 6. Relier l’application C411 au serveur

**Cette étape se passe dans l’application C411 sur votre ordinateur.**

1. Retournez dans C411.
2. Ouvrez **Réglages** — ou **Paramètres**, selon la version.
3. Ouvrez la section **Seedbox** et choisissez l’ajout d’une seedbox.
4. Dans le terminal SSH, sélectionnez la ligne complète commençant par `c411://`
   et copiez-la, sans le texte qui l’entoure.
5. Collez cette ligne dans l’ajout de seedbox de C411 et terminez l’association.
6. Vérifiez que la nouvelle seedbox apparaît et devient accessible.

Le code est temporaire et utilisable une seule fois. Si l’application indique
qu’il a expiré, revenez dans SSH et générez-en un nouveau :

```sh
~/.local/bin/c411-seedbox pair --new
```

Copiez uniquement le nouveau code dans C411. Cette commande ne réinstalle pas
le serveur.

L’installation est terminée dès que votre seedbox est accessible dans C411.
**Les étapes 7 et 8 sont facultatives** : elles proposent des vérifications
supplémentaires. Vous pouvez passer directement au retour de l’étape 9 et
indiquer « non testé » pour les contrôles que vous n’avez pas effectués.

## 7. Faire un premier test (facultatif)

Cette étape est optionnelle. Elle permet de vérifier le téléchargement,
le service et la reconnexion après redémarrage.

### A. Vérifier le bon serveur

Dans C411, choisissez votre nouvelle seedbox comme serveur de téléchargement.
Sur la version Mac utilisée pendant nos essais, ce choix apparaît dans le
menu **Seedbox** en bas de la fenêtre. Vérifiez que vous ne lancez pas le
transfert avec le moteur local de votre ordinateur.

Lancez un petit téléchargement que vous êtes autorisé à récupérer, attendez
sa fin et vérifiez qu’il apparaît sur la nouvelle seedbox.

### B. Vérifier le service dans SSH

```sh
systemctl --user status c411-seedbox --no-pager
```

Cherchez la ligne **`active (running)`** : le serveur fonctionne.

Puis lancez :

```sh
systemctl --user is-enabled c411-seedbox
```

Le résultat attendu est **`enabled`** : le service est activé pour les
prochains démarrages de votre gestionnaire utilisateur.

![Exemple illustré : service actif et activation enabled](images/04-service.png)

### C. Vérifier la reconnexion après redémarrage

Cette commande interrompt brièvement **le nouveau serveur installé** :

```sh
systemctl --user restart c411-seedbox
```

Le terminal peut revenir à la ligne sans message : c’est normal si la
commande réussit. Dans C411, attendez le retour de la seedbox.
**Elle doit redevenir accessible sans demander un nouvel appairage.**

Contrôlez ensuite ses ports dans SSH :

```sh
~/.local/bin/c411-seedbox ports --check
```

Si le rapport est momentanément indisponible au démarrage, attendez quelques
secondes et relancez cette dernière commande. Si l’erreur persiste, transmettez-la.

Pour ce test utilisateur, confirmez aussi que la connexion fonctionne sans
VPN sur votre ordinateur, si cela correspond à votre configuration habituelle.

## 8. Fermer le terminal (facultatif)

Cette étape est optionnelle. Elle permet de vérifier que la seedbox reste
accessible après la fermeture de la session SSH.

Dans SSH, tapez :

```sh
exit
```

La session Ultra se ferme. Votre terminal revient sur votre ordinateur.
Retournez dans C411 : la seedbox doit rester accessible.

**Vous pouvez fermer la fenêtre du terminal.** Ce guide installe un service
permanent : fermer SSH ne supprime pas vos téléchargements.

L’essai après fermeture de SSH ne remplace pas un test de redémarrage complet
de la machine Ultra. Le démarrage sans connexion dépend aussi de l’hébergeur,
notamment du réglage `Linger` indiqué par le diagnostic.

## 9. Envoyer son retour

Copiez ce formulaire dans votre réponse au responsable du test :

```text
Mon ordinateur : Windows / Mac / autre
Version de l’application C411 :
Diagnostic terminé : oui / non
Installation terminée : oui / non
Connexion sans VPN : oui / non / non testée
Téléchargement terminé sur la seedbox : oui / non / non testé
Service active (running) et enabled : oui / non / non testé
Reconnexion après restart, sans réappairage : oui / non / non testé
Contrôle ports --check après restart : réussi / échoué / non testé
Accès après fermeture de SSH : oui / non / non testé
Étape bloquante et message exact, s’il y en a un :
```

Ne joignez pas de code `c411://`, de QR code, de jeton ou de mot de passe.
Une capture destinée à être publiée ne doit pas non plus montrer vos autres
serveurs, messages privés ou informations de compte.

---

## Un problème ?

| Ce que vous voyez | Ce qu’il faut faire |
| --- | --- |
| `ssh` n’est pas reconnu sur Windows | Vérifiez l’installation du client OpenSSH dans les fonctionnalités facultatives Windows. [Guide officiel Ultra](https://docs.ultra.cc/connection-details/ssh/connect-to-your-ultra-slot-via-ssh). |
| `Could not resolve hostname` | Vérifiez l’adresse du serveur, sans espace ni faute. |
| `Permission denied` à la connexion SSH | Vérifiez le nom du service et son mot de passe SSH/FTP. Ce n’est pas le mot de passe du panneau web. Évitez les essais répétés ; contactez Ultra si vous êtes bloqué. |
| Rien ne s’affiche quand vous tapez le mot de passe | C’est normal. Saisissez-le puis appuyez sur Entrée. |
| Une clé SSH enregistrée a changé | Ne contournez pas l’avertissement. Faites confirmer la nouvelle empreinte par Ultra. |
| `No such file or directory` pour le script | Vérifiez que le téléchargement de l’étape 4 a réussi et que vous êtes dans SSH sur Ultra. |
| Une erreur mentionne `/proc/…/fd` ou un processus disparu | Le processus attendu a disparu. Ne réinstallez pas et ne supprimez pas son identité. Transmettez l’état du service et son journal après vérification des informations privées. |
| `Installation existante` | Le guide ne migre pas un serveur existant. Pour effacer une ancienne tentative sans rien conserver, voir [Repartir de zéro](#repartir-de-zéro). |
| Un port est occupé ou aucun port n’est proposé | Transmettez le diagnostic. Ne choisissez pas un numéro au hasard. |
| Code d’appairage expiré | Générez un nouveau code avec la commande de l’étape 6. |
| C411 ne se connecte pas | Vérifiez le serveur sélectionné et l’état du service. Transmettez le message, sans code d’appairage. |
| `systemd: command not found` | La commande de contrôle est `systemctl --user status c411-seedbox --no-pager`, pas `systemd --user`. |
| Le rapport des ports reste indisponible | Transmettez l’erreur. Ne remplacez pas le contrôle live par `--offline` pour déclarer le test réussi. |

## Repartir de zéro

Si une ancienne tentative empêche l’installation et que vous ne souhaitez
**rien conserver de C411**, vous pouvez remettre l’installation standard
à zéro. Cette procédure correspond aux dossiers par défaut de ce guide.

**Suppression définitive, sans sauvegarde :** binaire, identité, configuration,
unité du service et tous les fichiers dans `~/downloads/c411`.
Un nouvel appairage sera nécessaire. Pour l’essai isolé, utilisez plutôt son
[nettoyage dédié](ESSAI-MEME-COMPTE.md#4-nettoyer-après-le-test).

### A. Nettoyer l’ancienne tentative

Dans la session **SSH du compte Ultra concerné, sans sudo**, copier le bloc
entier, parenthèses comprises :

```sh
(
set -e
systemctl --user show-environment >/dev/null
command -v pgrep >/dev/null
systemctl --user disable --now c411-seedbox.service 2>/dev/null || true
if pgrep -u "$(id -u)" -x c411-seedbox >/dev/null; then
  echo "C411 tourne encore : nettoyage annulé, fichiers conservés."
  exit 1
fi
rm -rf -- ~/.local/bin/c411-seedbox ~/.local/share/c411-seedbox \
  ~/.config/c411-seedbox-ultra \
  ~/.config/systemd/user/c411-seedbox.service{,.d} \
  ~/.config/systemd/user/default.target.wants/c411-seedbox.service \
  ~/downloads/c411
systemctl --user daemon-reload
echo "Nettoyage terminé. Vous pouvez reprendre à l’étape 4."
)
```

Le bloc refuse de supprimer les fichiers si un processus `c411-seedbox`
tourne encore. Continuer uniquement lorsque **« Nettoyage terminé »** apparaît.

### B. Reprendre le tutoriel

Reprendre à l’**étape 4** : télécharger la copie actualisée, faire le diagnostic,
puis suivre l’**étape 5** pour installer et l’**étape 6** pour associer C411.
Les étapes 7 et 8 restent facultatives. Aucun rapport n’est nécessaire pour
suivre ce parcours de remise à zéro.

### Les mots utiles, simplement

- **SSH :** votre connexion au terminal du serveur Ultra.
- **Seedbox :** le serveur qui exécute vos transferts.
- **Service :** ce qui permet au programme de tourner sans terminal ouvert.
- **Appairage :** l’association entre votre application et votre serveur.
- **Jeton :** un secret d’accès personnel, à garder privé. Aucun jeton de
  téléchargement n’est à préparer à l’avance.

### État du projet

Le script installe la **dernière version officielle disponible** de c411-seedbox.
Les essais décrits ci-dessous ont été effectués avec **0.21.1** ; ils ne
constituent pas une validation de chaque nouvelle version. Un serveur et un
service temporaires ont déjà été testés sur Ultra : connexion sans VPN, téléchargement,
ports conformes et reconnexion après redémarrage sans réappairage.
Le premier test utilisateur a fonctionné après une finalisation manuelle du
démarrage. La révision proposée ici attend désormais la santé de l’API et
un processus accessible avant de vérifier les ports. Le **parcours complet
a ensuite été validé en mode `--essai-isole`**, avec une identité neuve,
un téléchargement, le redémarrage, l’accès après fermeture SSH et le nettoyage.
Le déploiement ordinaire chez un nouvel utilisateur reste à confirmer.
Aucune version stable de l’installeur n’est encore annoncée.
