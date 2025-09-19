# Blueprint - inCar

## Vue d'ensemble

Ce document décrit les étapes de configuration et de développement de l'application inCar, un service de VTC.

## Style, Design et Fonctionnalités

### Version Initiale

*   **Objectif :** Mettre en place la structure de base du projet Flutter et configurer l'environnement de développement Android pour l'intégration de Firebase et Google Maps.
*   **Actions réalisées :**
    *   Création des dossiers de projet `incar_passenger` et `incar_driver`.
    *   Modification du fichier `build.gradle.kts` de l'application passager pour :
        *   Changer le `namespace` et `applicationId` pour `com.company.incarfast`.
        *   Définir `minSdk` à `21`.
        *   Activer `multiDexEnabled`.
    *   Modification du fichier `AndroidManifest.xml` de l'application passager pour :
        *   Ajouter la clé d'API Google Maps.
        *   Mettre à jour le nom de l'application pour `inCar Passenger`.
        *   Ajouter les permissions `INTERNET`, `ACCESS_FINE_LOCATION`, et `ACCESS_COARSE_LOCATION`.
    *   Ajout du classpath du plugin Google Services dans le fichier `build.gradle.kts` au niveau du projet.
    *   Application du plugin Google Services et ajout de la dépendance `firebase-bom` dans le fichier `build.gradle.kts` au niveau de l'application.

## Plan Actuel

*   **Objectif :** Finaliser la configuration de Firebase en ajoutant le fichier `google-services.json`.
*   **Étape en cours :** Attente du contenu du fichier `google-services.json` de la part de l'utilisateur.
