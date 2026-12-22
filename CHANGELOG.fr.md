# InputMonitor – Notes de version

## [1.5.0] - 2026-12-22

### Added

- Ouvrez /inputmonitor stats et cliquez sur Démarrer. Consultez le nombre d’actions, la moyenne par minute, la durée moyenne des appuis et le temps de mesure pour chaque périphérique.
- Activez la carte thermique du clavier pour repérer les touches les plus utilisées. La fenêtre des statistiques affiche aussi vos trois combinaisons les plus fréquentes.
- Enregistrez jusqu’à 20 résumés en local et comparez deux sessions côte à côte. Vous pouvez supprimer un résumé ou effacer toutes les statistiques.
- Utilisez /inputmonitor train pour pratiquer des raccourcis prédéfinis ou personnalisés. Le mode entraînement signale les touches manquantes, incorrectes ou relâchées trop tôt.

### Important

- Les statistiques sont désactivées par défaut. La mesure continue après la fermeture de la fenêtre et s’interrompt pendant la saisie de texte. Tapez /inputmonitor stats stop pour la suspendre même en combat.
- Seuls les résumés que vous enregistrez sont conservés. Les fréquences des touches et les noms des raccourcis restent en mémoire pendant la session en cours.
- Vos raccourcis en jeu restent actifs pendant l’entraînement. La fenêtre d’entraînement se ferme au début du combat.

## [1.4.0] - 2026-12-18

### Added

- Utilisez /inputmonitor profiles pour créer ou copier des profils et les attribuer à vos personnages et spécialisations. Vos réglages actuels sont repris dans le profil Default.
- Choisissez un modèle pour le streaming, le jeu, le débogage, le JcJ ou les raids. Les changements automatiques de profil attendent la fin du combat.
- Utilisez /inputmonitor visibility pour afficher les appareils actifs, le dernier appareil utilisé ou une manette connectée. La première action après une pause réactive l’affichage.
- Définissez des règles de visibilité pour les combats, les instances, les champs de bataille, la saisie de texte, les absences et l’inactivité.
- Ouvrez /inputmonitor debug pour consulter les 10 dernières secondes de saisie. Figez la chronologie pour examiner la durée des appuis, les actions simultanées, les motifs de filtrage et les axes de la manette.
- Vous pouvez vérifier la manette à chaque image pour détecter les appuis brefs. Au-delà de 40 images par seconde, cette option sollicite davantage le processeur.

### Important

- Le diagnostic fonctionne uniquement quand sa fenêtre est ouverte. Activer un champ de texte efface la chronologie et suspend la capture. Fermer la fenêtre efface les données. La chronologie n’est jamais sauvegardée.

## [1.3.0] - 2026-12-16

### Added

- Filtrez le texte défilant et l’historique par appareil. Vous pouvez limiter l’affichage des déplacements, des clics de caméra et des directions des sticks au schéma de l’appareil.
- Affichez toutes les entrées, les combinaisons seules ou les modificateurs maintenus avec la touche actuelle. Vos réglages restent actifs par défaut.
- Nommez vos touches et combinaisons. Affichez la touche, son nom ou les deux. Les répétitions de deux entrées portant le même nom sont comptées séparément.
- Testez un raccourci en courant, Maj avec le bouton 4 de la souris ou Q puis E dans l’aperçu. Ces exemples restent hors de votre historique.

### Changed

- L’option « Afficher les combinaisons » se trouve désormais dans « Filtres de saisie ». Ouvrez cette page avec /inputmonitor filters.

## [1.2.1] - 2026-12-15

### Added

- Choisissez 3, 5, 8, 12 ou 17 boutons et masquez les rangées sous la souris. L’aperçu suit votre choix. Les boutons masqués restent visibles dans le texte et l’historique.
- InputMonitor dispose désormais d’une icône de WoW dans la liste des extensions.

### Changed

- L’infobulle de la souris explique quand InputMonitor détecte la molette grâce au zoom de la caméra.

## [1.2.0] - 2026-12-14

### Added

- Utilisez /inputmonitor preview pour essayer les dispositions, les effets et le texte défilant. Les exemples restent en dehors de votre historique.
- Choisissez un clavier à 75 %, 65 %, 60 % ou limité à WASD. Sélectionnez vos propres touches avec /inputmonitor keys W A S D SPACE.
- Réglez la taille de chaque appareil de 50 à 200 % et sa couleur de surbrillance. Personnalisez les légendes, les bordures et les coins arrondis des touches.
- Groupez les affichages, alignez-les sur une grille ou saisissez des coordonnées précises. Dissocier les affichages rétablit leurs positions individuelles.
- Affichez les mouvements des sticks et la pression sur les gâchettes si le jeu fournit les valeurs des axes.
- Passez à un historique temporaire de 16 lignes maximum avec horodatage facultatif. Regroupez les répétitions en une seule entrée comme W × 4.

### Changed

- Réglez la police, le contour, la vitesse, les couleurs des appareils et le nombre de couloirs du texte défilant. Les mouvements de molette détectés via le zoom incluent les modificateurs maintenus.

### Fixed

- Ouvrir la discussion annule les combinaisons de touches en attente. Débrancher la manette ne répète plus les entrées et ne déclenche plus de combinaison.
- Changer de disposition actualise les légendes des touches maintenues. Le combat interrompt le placement et la réinitialisation réaffiche l’addon.

## [1.1.5] - 2026-12-12

### Added

- Sur WoW Forever, consultez les mises à jour avec /gazette. Sélectionnez l’étoile à côté d’InputMonitor pour vous abonner aux Daily News.
- Filtrez les changements par type dans Gazette 1.0.0. Le passage entre le français, l’anglais, l’allemand et l’espagnol conserve votre statut de lecture.

## [1.1.4] - 2026-12-12

### Changed

- Cinq couloirs séparent les saisies rapides et les longues combinaisons dans les quatre sens de défilement.

### Fixed

- Les affichages placés au même coin du curseur sont regroupés. La réinitialisation rétablit les positions par défaut.
- Passer d’un bouton à un autre ne crée plus de fausse combinaison. Les boutons Xbox et PlayStation ne se chevauchent plus.

### Changed

- La détection des saisies est suspendue lorsque les appareils et le texte défilant sont masqués.

## [1.1.3] - 2026-12-11

### Fixed

- Les options restent fermées en combat. Le texte défilant reste derrière les menus Options et Échap.
- Correction des claviers ABNT2 brésilien, grec et hindi InScript. Les indications de la molette sont de retour.

### Changed

- Les appareils désactivés ne captent plus de saisies. Les données de manette incomplètes sont prises en charge.

## [1.1.2] - 2026-12-09

### Changed

- L’archive ZIP contient le dossier InputMonitor à extraire directement dans Interface/AddOns.

## [1.1.1] - 2026-12-09

### Added

- InputMonitor prend désormais en charge Mists of Pandaria Classic 5.5.4.

### Fixed

- Les petits mouvements du stick près de la zone morte ne répètent plus le texte.

### Changed

- Les affichages visibles partagent la position du curseur. Les affichages masqués ignorent les mises à jour de position.
