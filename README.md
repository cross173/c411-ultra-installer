# C411 Ultra Installer

Installation communautaire de c411-seedbox sur Ultra.cc, sans root ni Docker,
avec un service utilisateur.

**Version expérimentale pour testeurs. Aucune version stable publiée.**
Ce projet est indépendant de C411 et du support Ultra.cc.

## Commencer

C411 est déjà installé sur votre compte ? Suivre le
[guide de test sur le même compte Ultra](docs/ESSAI-MEME-COMPTE.md).
Le mode `--essai-isole` du même installeur utilise un dossier et un service
distincts, avec un nettoyage confirmé après le test. Ce mode a été validé
sur Ultra jusqu’au nettoyage.

Suivre le [tutoriel illustré pour débutants](docs/TUTORIEL-ULTRA.md) :
Mac et Windows, captures de connexion SSH, exemples du terminal, aide en
cas d’erreur et fiche de retour.

Une [version HTML autonome](docs/index.html) est aussi fournie. Télécharger
ce fichier et l’ouvrir dans un navigateur pour les boutons de copie et
« Imprimer / PDF ». Toutes les images sont intégrées au fichier.

- Pour une installation neuve uniquement : aucune mise à jour ou migration
  d’une installation existante.
- Serveur ciblé : c411-seedbox **0.21.1**.
- Deux numéros attribués par Ultra : le premier en TCP et UDP, le second en TCP.
- Diagnostic en lecture seule avant installation.
- Ports stricts, contrôle des sockets et rapport natif live avant activation.

Le serveur et un service temporaire ont été testés sur Ultra : connexion
sans VPN, téléchargement et reconnexion après redémarrage sans réappairage.
Le premier test utilisateur a fonctionné après finalisation manuelle du
démarrage. La nouvelle révision attend une API saine et un processus
accessible avant les contrôles de ports. Son parcours complet a ensuite été
validé avec `--essai-isole` : téléchargement, redémarrage, accès après fermeture
SSH et nettoyage. Le déploiement ordinaire chez un nouvel utilisateur reste
à confirmer ; aucune version stable n’est annoncée.

Ne jamais publier de jeton personnel, code d’appairage `c411://`, QR code
ou journal contenant ces informations.

Le tutoriel télécharge une copie précise du script pour reproduire le test.
