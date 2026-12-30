# Installer C411 sur Ultra : guide du premier test utilisateur

Ce guide accompagne un **test d’installation neuve**. Le projet est encore
expérimental : aucune version stable de l’installeur n’est publiée.
Le serveur C411 0.21.1 a déjà été essayé sur Ultra : connexion sans VPN,
téléchargement, redémarrage du service et reconnexion sans nouvel appairage.
Ce premier test utilisateur doit maintenant vérifier l’installeur complet.

## 1. Préparer ses accès

Il faut un compte Ultra avec accès SSH, ses ports attribués, et l’application
C411 sur son ordinateur, avec son compte connecté.

Retrouver dans les informations Ultra :

- le nom d’utilisateur SSH ;
- l’adresse du serveur SSH ;
- le mot de passe SSH.

Il faut deux numéros de ports libres : le premier disponible en **TCP et UDP**,
le second en **TCP**. Le script les propose ; confirmer leur attribution dans
les informations de son compte Ultra avant d’accepter l’installation.

Si C411 est déjà installé sur ce compte Ultra, **ne pas le supprimer** pour
suivre ce guide. Le diagnostic pourra être transmis au responsable du test,
mais l’installation s’arrêtera : la migration n’est pas prise en charge.

## 2. Se connecter à Ultra

Ouvrir Terminal sur Mac, ou PowerShell sur Windows. Remplacer `UTILISATEUR`
et `SERVEUR` par les valeurs de son compte, puis lancer :

```sh
ssh UTILISATEUR@SERVEUR
```

Si une empreinte du serveur est présentée à la première connexion, la vérifier
avec les informations Ultra avant de l’accepter. Entrer le mot de passe quand
il est demandé : aucun caractère ne s’affiche pendant la saisie, c’est normal.

Les commandes suivantes sont à lancer **dans cette session SSH sur Ultra**.
Ne pas ajouter `sudo`.

## 3. Télécharger la copie prévue pour ce test

Cette adresse désigne une révision précise de l’installeur, pour que tous
les testeurs utilisent la même copie :

```sh
curl --fail --show-error --location --proto '=https' --proto-redir '=https' 'https://raw.githubusercontent.com/cross173/c411-ultra-installer/d366e10ff309b89a0b009b7e3eb4f9b8db9908c2/installer-c411-ultra.sh' -o ~/installer-c411-ultra.sh
```

Si cette commande affiche une erreur, arrêter ici et transmettre le message.
Sinon, lancer d’abord le diagnostic :

```sh
bash ~/installer-c411-ultra.sh --diagnostic
```

Le diagnostic n’installe rien et ne redémarre aucun service. Il doit finir
par « Diagnostic terminé. Aucun téléchargement ni changement effectué. ».

S’il annonce une installation existante, s’arrêter ici et prévenir le
responsable du test. Pour une installation neuve, continuer ci-dessous.

## 4. Installer C411

```sh
bash ~/installer-c411-ultra.sh
```

Le script présente les ports et le dossier des téléchargements :
`~/downloads/c411`. Vérifier que les ports sont bien attribués à son compte,
y compris le premier en UDP. Répondre `o` puis Entrée pour accepter.

Si l’installeur officiel demande un jeton personnel C411, le saisir uniquement
dans le terminal. Ne pas envoyer ce jeton au responsable du test.

Laisser la commande se terminer. Le script vérifie le serveur et ses ports
avant d’activer le service. En cas d’erreur, ne pas tenter de corriger en
supprimant des dossiers : conserver le message et demander de l’aide.

En cas de réussite, la sortie annonce :

> C411 installé ; service utilisateur actif et activé.

Le script affiche ensuite un code commençant par `c411://` et éventuellement
un QR code. Ce code permet d’associer l’application au serveur : **le garder
privé**, ainsi que le QR code. Ne pas les inclure dans une capture partagée.

## 5. Ajouter la seedbox dans l’application

Dans les paramètres de C411, ouvrir la section Seedbox puis l’ajout d’un
serveur. Coller le code `c411://` affiché dans SSH et terminer l’ajout.

Vérifier que la nouvelle seedbox est accessible sans VPN sur l’ordinateur.
Choisir un petit téléchargement autorisé, attendre qu’il soit terminé, puis
vérifier qu’il apparaît dans l’application sur cette seedbox.

Cette fois, il s’agit d’une installation permanente : les téléchargements
ne sont pas effacés quand la session SSH se ferme.

## 6. Vérifier le service et sa reconnexion

Dans SSH, lancer :

```sh
systemctl --user status c411-seedbox --no-pager
```

Le service doit indiquer `active (running)`. Vérifier aussi son activation :

```sh
systemctl --user is-enabled c411-seedbox
```

Le résultat attendu est `enabled`.

Redémarrer ensuite le service de cette nouvelle installation :

```sh
systemctl --user restart c411-seedbox
```

Dans C411, attendre le retour de la seedbox et vérifier que la connexion
reprend **sans nouvel appairage**. Les ports doivent aussi rester conformes :

```sh
~/.local/bin/c411-seedbox ports --check
```

Si le rapport est momentanément indisponible juste après le redémarrage,
attendre quelques secondes puis réessayer. Si l’erreur persiste, la transmettre.

## 7. Fermer SSH et vérifier depuis C411

Fermer proprement la session :

```sh
exit
```

Vérifier que la seedbox reste accessible dans C411. Il n’est pas nécessaire
de laisser un terminal ouvert pour utiliser le service.

Ce test ne vérifie pas un redémarrage complet du serveur Ultra. La remise
en route sans connexion SSH dépend notamment de la configuration de l’hébergeur
et de `Linger`, dont le diagnostic affiche l’état.

## 8. Retour à transmettre

Envoyer ce petit compte rendu, sans jeton, code d’appairage ou QR code :

```text
Version de l’application C411 :
Diagnostic terminé : oui / non
Installation terminée : oui / non
Connexion sans VPN : oui / non
Téléchargement terminé : oui / non
Service active (running) et enabled : oui / non
Reconnexion après restart, sans réappairage : oui / non
Contrôle ports --check après restart : réussi / échoué
Accès après fermeture de SSH : oui / non
Étape et message en cas d’échec :
```

Ne pas envoyer de journal complet ni le contenu des fichiers de configuration
sans avoir vérifié qu’ils ne contiennent aucune information privée.
