# C411 sur Ultra : ce que corrige le mode « ports stricts »

Sur une seedbox mutualisée Ultra, chaque compte dispose de numéros de ports
attribués. Pour utiliser C411 correctement dans cet environnement, il faut
choisir ces ports, vérifier leur disponibilité et contrôler ce que le serveur
ouvre réellement.

La version **c411-seedbox 0.21.1** apporte le mode **ports stricts**, issu du
[PR C411 nº 601](https://git.c411.org/c411/c411-app/pulls/601).
J’ai préparé un installeur communautaire pour appliquer cette configuration
sur Ultra, sans root ni Docker, puis la vérifier au démarrage.

## Pourquoi le choix des ports mérite un contrôle

Lors de nos premiers relevés sur une installation existante, plusieurs ports
UDP supplémentaires étaient visibles en plus des ports configurés.
L’application pouvait se connecter : ce succès ne suffisait donc pas à
établir que toutes les écoutes respectaient la plage attribuée.

Il faut aussi distinguer deux vérifications :

- **Attribution :** `app-ports free` indique les ports non affectés à une
  application gérée par Ultra, utilisables pour une application personnalisée.
- **Disponibilité réelle :** un programme installé manuellement peut déjà
  utiliser l’un de ces numéros. L’installeur complète donc cette liste par
  une vérification des sockets avec `ss`.

Les ports restent attribués par Ultra. Le script ne modifie pas leur
attribution et n’ouvre pas le pare-feu de l’hébergeur.

## Ce qu’apporte C411 0.21.1

Dans la configuration utilisée par notre installeur, le mode strict empêche
un repli silencieux vers un port aléatoire lorsqu’un port demandé est occupé.
Il supprime les sockets UDP implicites concernées et permet de diagnostiquer
les écoutes avec `c411-seedbox ports`.

L’installeur fournit des ports explicites et désactive le mappage automatique,
mDNS et le perçage NAT. Il conserve le transport direct C411 sur un port UDP
attribué. La configuration testée utilise deux numéros :

| Usage | Protocole | Numéro |
| --- | --- | --- |
| API de C411 | TCP | Premier numéro attribué et libre |
| Transport direct entre appareils C411 (« peer ») | UDP | Même premier numéro |
| Échanges avec les pairs BitTorrent | TCP | Second numéro attribué et libre |

Les contrôles portent sur les **ports d’écoute** du serveur. Les connexions
sortantes peuvent utiliser leurs ports source temporaires habituels.

Le premier numéro doit donc être utilisable **en TCP et en UDP**.
La façade qBittorrent et l’interface web restent désactivées dans ce parcours.
Le canal d’administration local utilise une socket Unix sous le dossier
d’identité ; ce n’est pas une écoute TCP supplémentaire.

![Schéma du contrôle des ports dans l’installeur](https://raw.githubusercontent.com/cross173/c411-ultra-installer/d2a5fc9049ceaed85f20a9f61ff9211697090792/docs/images/05-ports-stricts.png)

*Schéma explicatif, pas une capture d’une installation réelle.*

## Ce que vérifie notre installeur

Le correctif de fonctionnement des ports appartient à C411. Notre script
organise l’installation et ajoute ses vérifications :

1. Choisir deux numéros dans la liste Ultra et écarter ceux déjà occupés.
2. Initialiser une configuration explicite en ports stricts.
3. Attendre une API saine et un processus accessible, avec un PID cohérent.
4. Exiger un rapport natif **`live`**, avec `strict_ports=true` et `ok=true`.
5. Auditer indépendamment les sockets du processus avant d’activer le service
   et de proposer l’appairage.

Un résultat hors ligne ne valide pas le serveur démarré. Un port inattendu,
un rapport invalide ou un changement de PID pendant la validation bloque
l’installation et déclenche l’arrêt/désactivation du service créé, en
conservant l’identité pour le diagnostic.

L’attente du démarrage a aussi été renforcée après un premier retour testeur.
La cause exacte du premier PID inaccessible n’a pas été établie. Le parcours
corrigé a ensuite réussi de bout en bout en mode isolé, qui partage le même
pipeline d’installation avec des chemins et une unité distincts.

## Pourquoi les résultats sont encourageants

Nos essais sur Ultra ont confirmé :

- une installation complète en mode isolé avec une identité neuve ;
- un téléchargement réussi et une connexion depuis C411 sans VPN sur le poste ;
- un rapport natif `live` en ports stricts et des sockets correspondant aux
  seuls numéros attendus, contrôlés au démarrage et après redémarrage ;
- la reconnexion après redémarrage du service et l’accès après fermeture SSH ;
- le nettoyage du test et un relevé inchangé des fichiers standard et de
  l’état/PID du service habituel avant/après son installation.

C’est une vérification du comportement observé, au-delà d’un simple message
« le serveur a démarré ». Le transport peer était activé ; nous n’avons pas
instrumenté le client pour établir le chemin exact de chaque connexion.

## Portée et suite des tests

Le projet reste expérimental. Les essais concernent cette configuration
0.21.1 sur Ultra. Un redémarrage complet de la machine et un plantage forcé
n’ont pas été testés. Le script ne met pas en place de filtre réseau au niveau
du noyau et ses contrôles ne couvrent pas des modifications manuelles ultérieures.
Les configurations avec interface réseau imposée ou proxy nécessitent leur
propre validation ; le moteur peut alors utiliser certains relais locaux.

Le parcours ordinaire chez un nouvel utilisateur reste à confirmer sur la
révision corrigée. Une installation existante n’est pas migrée automatiquement.
Pour essayer sans remplacer sa seedbox, le mode séparé est documenté.

- [Tutoriel d’installation pour débutants](https://github.com/cross173/c411-ultra-installer/blob/main/docs/TUTORIEL-ULTRA.md)
- [Essai sur le même compte, à côté de la seedbox habituelle](https://github.com/cross173/c411-ultra-installer/blob/main/docs/ESSAI-MEME-COMPTE.md)
- [Dépôt public et script](https://github.com/cross173/c411-ultra-installer)
- [Notes officielles C411 0.21.1](https://git.c411.org/c411/c411-app/releases/tag/seedbox-v0.21.1)
- [Correctif C411 — PR nº 601](https://git.c411.org/c411/c411-app/pulls/601)
- [Documentation Ultra sur les ports attribués](https://docs.ultra.cc/unofficial-ssh-utilities/assigned-ports-command)

Projet communautaire indépendant de C411 et d’Ultra. Les codes d’appairage,
QR codes, jetons et mots de passe restent privés, y compris dans les retours
de test publiés sur le forum.
