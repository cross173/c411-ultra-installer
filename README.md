# Installer C411 sur Ultra

Installeur communautaire de **c411-seedbox sur Ultra.cc**, sans root
ni Docker, avec un service utilisateur. La dernière version officielle
(`latest`) est installée par défaut ; `--version X.Y.Z` permet de choisir une
version précise encore disponible.

**Projet expérimental, indépendant de C411 et d’Ultra. Aucune version stable publiée.**

## Choisir son parcours

| Votre situation | Guide à suivre |
| --- | --- |
| C411 n’est pas installé sur ce compte Ultra | [Installation pas à pas pour débutants](docs/TUTORIEL-ULTRA.md) |
| C411 fonctionne déjà et vous voulez tester sans le remplacer | [Essai séparé sur le même compte](docs/ESSAI-MEME-COMPTE.md) |
| Vous voulez comprendre les ports et le correctif | [Explication et résultats des essais](docs/CORRECTIF-PORTS.md) |

Le guide de test sur le même compte peut aussi être suivi avec l’application
C411 bêta, qui donne accès aux nouvelles versions trois jours avant leur
sortie officielle.

Le tutoriel contient les étapes Mac/Windows, des captures de connexion SSH,
des exemples illustrés du terminal, les commandes, les résultats attendus
et une aide en cas d’erreur. Il télécharge une copie précise du script.

Une [édition HTML autonome](docs/index.html) peut être téléchargée puis
ouverte dans un navigateur pour les boutons de copie et « Imprimer / PDF ».
Les images sont intégrées au fichier.

## Ce qui a été vérifié

Le parcours complet avec `--essai-isole` a été exécuté sur Ultra : installation,
téléchargement, ports stricts conformes après redémarrage, accès après fermeture
SSH et nettoyage. Le relevé de l’installation habituelle est resté inchangé.

Le premier test ordinaire avait nécessité une finalisation manuelle sur une
révision précédente. Le déploiement ordinaire chez un nouvel utilisateur
reste à confirmer sur la révision corrigée. Un reboot complet du slot et un
plantage forcé n’ont pas été testés.

L’installation ordinaire refuse de remplacer une installation existante.
Le script n’effectue pas de migration qBittorrent, de configuration Plex
ou d’installation de VPN.

## Retours et informations privées

Utiliser la fiche en fin de guide pour décrire le résultat. Ne pas publier de
jeton, mot de passe, code `c411://`, QR code ou journal contenant des secrets.
