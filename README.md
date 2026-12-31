# Installer C411 sur Ultra

Installeur communautaire de **c411-seedbox 0.21.1 sur Ultra.cc**, sans root
ni Docker, avec un service utilisateur.

**Projet expérimental, indépendant de C411 et d’Ultra. Aucune version stable publiée.**

## Choisir son parcours

| Votre situation | Guide à suivre |
| --- | --- |
| C411 n’est pas installé sur ce compte Ultra | [Installation pas à pas pour débutants](docs/TUTORIEL-ULTRA.md) |
| C411 fonctionne déjà et vous voulez tester sans le remplacer | [Essai séparé sur le même compte](docs/ESSAI-MEME-COMPTE.md) |
| Vous voulez comprendre les ports et le correctif | [Explication et résultats des essais](docs/CORRECTIF-PORTS.md) |

Le tutoriel contient les étapes Mac/Windows, des captures de connexion SSH,
des exemples illustrés du terminal, les commandes, les résultats attendus
et une aide en cas d’erreur. Il télécharge une copie précise du script.

Une [édition HTML autonome](docs/index.html) peut être téléchargée puis
ouverte dans un navigateur pour les boutons de copie et « Imprimer / PDF ».
Les images sont intégrées au fichier.

## Pour le forum

- [Tutoriel Markdown prêt à copier](forum/01-tutoriel-ultra.md)
- [Message expliquant le correctif des ports](forum/02-correctif-ports.md)
- [Comment copier les textes et conserver les images](forum/README.md)
- [Télécharger le kit complet avec les images](https://raw.githubusercontent.com/cross173/c411-ultra-installer/main/forum/kit-forum.zip)

Les images des exports sont des PNG accessibles sans connexion. Les panneaux
pédagogiques sont identifiés comme exemples ; les captures officielles Ultra
sont attribuées. Les textes ne sont pas envoyés automatiquement sur le forum.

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
