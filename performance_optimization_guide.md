# Guide d'Optimisation RestoReserve (Web)

Si vous trouvez l'application "lourde" à charger, c'est tout à fait normal en phase de développement. Voici comment la rendre ultra-fluide pour le déploiement réel.

## 1. Utiliser le Mode Release (CRITIQUE)
Lorsque vous lancez l'app avec `flutter run`, elle est en mode **Debug**. Le code n'est pas optimisé et pèse 10x plus lourd. Pour le net, vous devez compiler la version finale.

**Commande à exécuter :**
```bash
flutter build web --release
```
Cela va créer un dossier `build/web/` avec des fichiers minifiés et optimisés.

## 2. Choisir le bon moteur de rendu
Flutter Web propose deux moteurs. Pour une application de ce type (portail de restaurants), le moteur **HTML** est souvent plus léger et rapide à charger que **CanvasKit**.

**Commande recommandée pour la légèreté :**
```bash
flutter build web --release --web-renderer html
```

## 3. Optimisation effectuée dans le code :
J'ai déjà procédé aux optimisations suivantes pour vous :
- **Suppression du Flou (BackdropFilter)** : Le flou sur le bandeau de confidentialité a été retiré, car il demande beaucoup de puissance de calcul au navigateur.
- **Nettoyage des Imports** : Suppression du code inutile qui alourdit inutilement le binaire.
- **Réduction des polices** : Utilisation plus cohérente des polices Google Fonts.

## 4. Astuce pour les images
Si vous ajoutez de nouveaux restaurants, essayez de ne pas dépasser **150-200 Ko** par image. Vous pouvez utiliser des outils comme [Tinypng](https://tinypng.com) pour compresser vos photos avant de les mettre sur le serveur.
