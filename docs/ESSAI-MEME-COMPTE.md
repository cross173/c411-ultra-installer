# Tester l’installeur sur son compte Ultra actuel

Ce parcours permet de tester une nouvelle installation **avec le même compte
Ultra**, tout en gardant la seedbox habituelle. Il utilise le même installeur,
les mêmes contrôles de démarrage, l’activation du service et l’appairage.
Seuls les chemins et le nom du service sont différents.

Ce mode reste expérimental. Son parcours réel a été confirmé sur Ultra :
installation complète, téléchargement, rapport live en ports stricts après
redémarrage, accès après fermeture SSH et nettoyage final. Le relevé de
l’installation habituelle avant/après l’installation n’a pas changé.

## Utiliser l’application C411 bêta

Ce tutoriel peut également être suivi avec la **version bêta de l’application
C411**. Cette version donne accès aux nouvelles versions **trois jours avant
leur sortie dans l’application officielle**.

Installez l’application bêta sur votre ordinateur depuis le canal officiel
C411, puis suivez les étapes ci-dessous pour ajouter la seedbox de test.
Le parcours isolé permet de faire ces essais sur votre compte Ultra actuel,
en conservant votre seedbox habituelle.

L’application sur votre ordinateur et le serveur installé sur Ultra sont
deux composants distincts : le script de ce guide cible actuellement
**c411-seedbox 0.21.1**. Il installe le serveur de test sur Ultra ; le choix
de l’application bêta se fait sur votre ordinateur.

## Ce qui est créé

| Installation habituelle | Installation de test |
| --- | --- |
| Service `c411-seedbox.service` | Service `c411-seedbox-ultra-essai.service` |
| Dossiers habituels | Tout dans `~/.local/share/c411-ultra-essai` |
| Identité et appareils habituels | Nouvelle identité, à ajouter dans C411 |
| Ports déjà utilisés | Deux autres numéros attribués et libres |

Le script compare l’état/PID du service habituel, son activation et les
empreintes des fichiers standard (binaire, configuration, unité) avant/après.
Il refuse de remplacer un essai déjà présent. L’installeur officiel ne reprend
aucun état ni torrent de la seedbox habituelle.

## 1. Dans SSH sur votre compte Ultra : télécharger le script actualisé

```sh
curl --fail --show-error --location --proto '=https' --proto-redir '=https' 'https://raw.githubusercontent.com/cross173/c411-ultra-installer/71ba18340efcd5670767b2ef8b2b1b4a1c0b6527/installer-c411-ultra.sh' -o ~/installer-c411-ultra.sh
```

Cette commande remplace seulement le fichier de l’installeur. Elle ne modifie
pas le service habituel. Si le téléchargement échoue, ne pas passer à la suite.

## 2. Lancer le parcours séparé

```sh
bash ~/installer-c411-ultra.sh --essai-isole
```

Vérifier les ports proposés puis confirmer avec `o`. Le premier numéro doit
être attribué en TCP et UDP. Laisser le script terminer jusqu’au nouveau code
d’appairage. Ne partager ni ce code, ni le QR code.

Dans C411, ajouter une **nouvelle** seedbox avec ce code, sans retirer
l’habituelle. Repérer celle qui vient d’être ajoutée avant le test.

Aucun jeton n’est à préparer pour la version 0.21.1 ciblée : le téléchargement
commence sans authentification. Si une demande « Personal access token »
apparaît, interrompre avec Ctrl + C et faire vérifier le message et la version.
Aucun emplacement actuel de récupération d’un tel jeton n’a été confirmé.
Ne pas saisir le mot de passe Ultra ou le code d’appairage dans cette demande.

Le succès attendu est :

```text
Essai C411 installé ; service de test actif et activé.
```

La sortie doit aussi confirmer que l’état/PID et les fichiers contrôlés de
l’installation habituelle n’ont pas changé. Un message de changement reste
à examiner avant de poursuivre.

## 3. Vérifier la connexion et le redémarrage

Vérifier la connexion sans VPN dans C411 et, si souhaité, un petit téléchargement
autorisé. **Tout fichier placé dans ce dossier de test sera supprimé lors
du nettoyage.** Ne pas y déposer de fichier à conserver.

Redémarrer uniquement le service de test :

```sh
systemctl --user restart c411-seedbox-ultra-essai.service
```

Vérifier dans C411 la reconnexion sans nouvel appairage.

Pour vérifier ses ports après redémarrage :

```sh
~/.local/share/c411-ultra-essai/bin/c411-seedbox --state-dir ~/.local/share/c411-ultra-essai/state ports --check
```

Si le rapport est momentanément indisponible au démarrage, attendre quelques
secondes puis réessayer. Le contrôle doit réussir avant de conclure l’essai.

On peut aussi fermer SSH avec `exit` et vérifier que la seedbox de test reste
accessible. Le service de test est activé et reste installé jusqu’au nettoyage.
Il faudra se reconnecter en SSH pour l’étape suivante. Ceci ne valide pas un
redémarrage complet de la machine Ultra.

## 4. Nettoyer après le test

Dans SSH :

```sh
bash ~/.local/share/c411-ultra-essai/nettoyer.sh
```

Le nettoyage demande confirmation avant de supprimer le service de test, son
identité et **tous ses téléchargements**. Répondre `o` pour confirmer.

Il vérifie le marqueur du dossier de test, ses chemins et la correspondance
de son unité, puis arrête/désactive cette unité avant de supprimer ses fichiers.
En cas de chemin inattendu ou d’arrêt impossible, il refuse de poursuivre.

Retirer ensuite la **seedbox de test** de l’application C411. Garder la seedbox
habituelle.

En cas d’échec d’installation, les fichiers de test et les diagnostics sont
conservés ; le service de test créé est arrêté/désactivé. Ne pas relancer une
installation par-dessus. Transmettre le message sans code privé pour décider
s’il faut diagnostiquer ou utiliser le nettoyage.

## Retour attendu

```text
Arrivée au code d’appairage sans intervention manuelle : oui / non
Installation habituelle inchangée selon le script : oui / non
Connexion à la nouvelle seedbox sans VPN : oui / non
Petit téléchargement terminé : oui / non / non testé
Reconnexion après restart sans réappairage : oui / non
Contrôle des ports après restart : réussi / échoué
Accès après fermeture de SSH : oui / non / non testé
Nettoyage et retrait de la seedbox de test : oui / non
Message en cas d’échec, sans secret :
```
