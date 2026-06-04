# TerraSync v3 — Guide Complet de Déploiement
## De zéro à une app en production

---

## Table des matières

1. Prérequis et installation de Flutter
2. Créer le projet et copier les fichiers
3. Configurer les APIs
4. Configurer Supabase (base de données)
5. Tester en local
6. Déployer sur mobile (Android / iOS)
7. Déployer sur le web
8. Améliorations suggérées
9. Résolution de problèmes

---

## 1. PRÉREQUIS ET INSTALLATION DE FLUTTER

### macOS

```bash
# 1. Installer Homebrew (si pas déjà fait)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# 2. Installer Flutter
brew install --cask flutter

# 3. Accepter les licences
flutter doctor --android-licenses

# 4. Installer Xcode (pour iOS) depuis l'App Store
# Puis :
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
sudo xcodebuild -license accept

# 5. Installer CocoaPods (pour iOS)
sudo gem install cocoapods

# 6. Vérifier l'installation
flutter doctor
```

### Windows

```bash
# 1. Télécharger Flutter SDK depuis https://docs.flutter.dev/get-started/install/windows
# 2. Extraire dans C:\flutter
# 3. Ajouter C:\flutter\bin au PATH système
# 4. Installer Android Studio depuis https://developer.android.com/studio
# 5. Dans Android Studio : SDK Manager → installer Android SDK 34
# 6. Vérifier
flutter doctor
```

### Linux

```bash
# 1. Installer les dépendances
sudo apt update && sudo apt install -y curl git unzip xz-utils zip libglu1-mesa clang cmake ninja-build pkg-config libgtk-3-dev

# 2. Installer Flutter via snap
sudo snap install flutter --classic

# 3. Vérifier
flutter doctor
```

### Résoudre les problèmes courants de flutter doctor

```bash
# Si Android toolchain manquant :
flutter doctor --android-licenses

# Si Chrome manquant (pour le web) :
# Installer Google Chrome

# Si VS Code manquant :
# Installer VS Code + extension Flutter
```

---

## 2. CRÉER LE PROJET ET COPIER LES FICHIERS

```bash
# 1. Créer le projet Flutter
flutter create terrasync
cd terrasync

# 2. Supprimer les fichiers par défaut
rm lib/main.dart
rm test/widget_test.dart

# 3. Créer la structure de dossiers
mkdir -p lib/config lib/i18n lib/models lib/services lib/providers lib/widgets
mkdir -p assets

# 4. Copier les fichiers TerraSync
# Copier chaque fichier fourni dans le bon emplacement :
#
# pubspec.yaml               → racine du projet (REMPLACER l'existant)
# lib/config/app_config.dart  → lib/config/
# lib/config/theme.dart       → lib/config/
# lib/i18n/translations.dart  → lib/i18n/
# lib/models/models.dart      → lib/models/
# lib/models/app_data.dart    → lib/models/
# lib/services/api_services.dart    → lib/services/
# lib/services/supabase_service.dart → lib/services/
# lib/services/pdf_service.dart     → lib/services/
# lib/providers/project_provider.dart → lib/providers/
# lib/widgets/widgets.dart    → lib/widgets/
# lib/main.dart               → lib/

# 5. Installer les dépendances
flutter pub get
```

### Structure finale du projet

```
terrasync/
├── pubspec.yaml                    ← Dépendances Flutter
├── supabase_schema.sql             ← Schéma base de données
├── lib/
│   ├── main.dart                   ← Point d'entrée + tous les écrans
│   ├── config/
│   │   ├── app_config.dart         ← Clés API et URLs
│   │   └── theme.dart              ← Couleurs et styles
│   ├── i18n/
│   │   └── translations.dart       ← Traductions FR/EN
│   ├── models/
│   │   ├── models.dart             ← Classes de données
│   │   └── app_data.dart           ← Données statiques (cultures, scénarios)
│   ├── services/
│   │   ├── api_services.dart       ← 4 APIs (Nominatim, OpenWeather, SoilGrids, IGN)
│   │   ├── supabase_service.dart   ← Auth + base de données
│   │   └── pdf_service.dart        ← Export PDF
│   ├── providers/
│   │   └── project_provider.dart   ← Gestion d'état (Provider)
│   └── widgets/
│       └── widgets.dart            ← Composants réutilisables
├── android/                        ← Config Android (auto-générée)
├── ios/                            ← Config iOS (auto-générée)
└── web/                            ← Config Web (auto-générée)
```

---

## 3. CONFIGURER LES APIs

### 3.1 OpenWeather (météo temps réel)

1. Aller sur https://openweathermap.org/appid
2. Créer un compte gratuit
3. Copier votre API key depuis le dashboard
4. Deux options pour la configurer :

**Option A — Variable d'environnement (recommandé) :**
```bash
flutter run --dart-define=OPENWEATHER_KEY=votre_clé_ici
```

**Option B — En dur (développement uniquement) :**
Modifier `lib/config/app_config.dart` :
```dart
static const String openWeatherKey = 'votre_clé_ici';
```

### 3.2 Nominatim (géocodage) — Aucune configuration

Fonctionne immédiatement. Limite : 1 requête/seconde (debounce intégré).

### 3.3 SoilGrids (données sol) — Aucune configuration

Fonctionne immédiatement. API REST ouverte, pas de clé.

### 3.4 IGN Géoportail (altitude) — Aucune configuration

Fonctionne immédiatement via la nouvelle API Geoplateforme.

### Test rapide des APIs

```bash
# Tester SoilGrids
curl "https://rest.isric.org/soilgrids/v2.0/properties/query?lon=2.3&lat=46.8&property=clay&depth=0-30cm&value=mean"

# Tester IGN
curl "https://data.geopf.fr/altimetrie/1.0/calcul/alti/rest/elevation.json?lon=2.3&lat=46.8&zonly=true"

# Tester OpenWeather (remplacer YOUR_KEY)
curl "https://api.openweathermap.org/data/2.5/weather?lat=46.8&lon=2.3&appid=YOUR_KEY&units=metric"
```

---

## 4. CONFIGURER SUPABASE (base de données)

### 4.1 Créer le projet

1. Aller sur https://supabase.com → Sign up (gratuit)
2. Cliquer "New project"
3. Nom : `terrasync` — Mot de passe DB : (noter quelque part)
4. Région : West EU (London) pour la latence France
5. Attendre ~2 minutes que le projet se crée

### 4.2 Créer les tables

1. Dans le dashboard Supabase, aller dans "SQL Editor"
2. Cliquer "New query"
3. Copier-coller le contenu du fichier `supabase_schema.sql`
4. Cliquer "Run"
5. Vérifier dans "Table Editor" que les tables `projects` et `documents` apparaissent

### 4.3 Configurer l'authentification

1. Aller dans Authentication → Providers
2. Vérifier que "Email" est activé
3. Optionnel : activer Google, Apple

### 4.4 Créer le bucket Storage

1. Aller dans Storage → New bucket
2. Nom : `documents`
3. Public : Non
4. Allowed MIME types : `application/pdf, image/jpeg, image/png`
5. File size limit : 10 MB

### 4.5 Récupérer les clés

1. Aller dans Settings → API
2. Copier "Project URL" et "anon/public key"
3. Les configurer :

```bash
flutter run \
  --dart-define=OPENWEATHER_KEY=votre_clé \
  --dart-define=SUPABASE_URL=https://xxxxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=eyJhbGciOiJ...
```

---

## 5. TESTER EN LOCAL

### Sur le web (le plus rapide)

```bash
flutter run -d chrome \
  --dart-define=OPENWEATHER_KEY=votre_clé
```

### Sur Android (émulateur)

```bash
# 1. Ouvrir Android Studio → Device Manager → Create device
# 2. Choisir Pixel 7 → API 34 → Télécharger l'image
# 3. Lancer l'émulateur
# 4. Dans le terminal :
flutter run \
  --dart-define=OPENWEATHER_KEY=votre_clé
```

### Sur Android (téléphone physique)

```bash
# 1. Sur le téléphone : Paramètres → À propos → Taper 7× sur "Numéro de build"
# 2. Activer "Débogage USB" dans Options développeur
# 3. Brancher en USB
# 4. Accepter la connexion sur le téléphone
flutter run \
  --dart-define=OPENWEATHER_KEY=votre_clé
```

### Sur iOS (simulateur)

```bash
# macOS uniquement
open -a Simulator
flutter run \
  --dart-define=OPENWEATHER_KEY=votre_clé
```

### Sur iOS (iPhone physique)

```bash
# 1. Brancher l'iPhone en USB
# 2. Ouvrir ios/Runner.xcworkspace dans Xcode
# 3. Signing & Capabilities → sélectionner votre équipe
# 4. Dans le terminal :
flutter run \
  --dart-define=OPENWEATHER_KEY=votre_clé
```

---

## 6. DÉPLOYER SUR MOBILE

### Android — Générer l'APK

```bash
# APK de debug (pour tester)
flutter build apk --debug \
  --dart-define=OPENWEATHER_KEY=votre_clé \
  --dart-define=SUPABASE_URL=https://xxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=eyJ...

# APK de production (pour distribuer)
flutter build apk --release \
  --dart-define=OPENWEATHER_KEY=votre_clé \
  --dart-define=SUPABASE_URL=https://xxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=eyJ...

# L'APK se trouve dans build/app/outputs/flutter-apk/app-release.apk
# → Envoyer par email/Drive/USB pour installer
```

### Android — Publier sur Google Play

```bash
# 1. Créer un compte Google Play Console (25€ unique)
# 2. Générer un App Bundle :
flutter build appbundle --release \
  --dart-define=OPENWEATHER_KEY=votre_clé \
  --dart-define=SUPABASE_URL=https://xxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=eyJ...

# 3. Uploader build/app/outputs/bundle/release/app-release.aab
#    sur Google Play Console
```

### iOS — Publier sur l'App Store

```bash
# 1. Compte Apple Developer requis (99€/an)
# 2. Configurer les identifiants dans Xcode
# 3. Build :
flutter build ios --release \
  --dart-define=OPENWEATHER_KEY=votre_clé \
  --dart-define=SUPABASE_URL=https://xxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=eyJ...

# 4. Ouvrir Xcode → Product → Archive → Distribute to App Store
```

---

## 7. DÉPLOYER SUR LE WEB

### Build

```bash
flutter build web --release \
  --dart-define=OPENWEATHER_KEY=votre_clé \
  --dart-define=SUPABASE_URL=https://xxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=eyJ...

# Le site se trouve dans build/web/
```

### Netlify (le plus simple)

```bash
# Option 1 : Drag & drop
# Aller sur https://app.netlify.com/drop
# Glisser le dossier build/web/

# Option 2 : CLI
npm install -g netlify-cli
cd build/web
netlify deploy --prod
```

### Vercel

```bash
npm install -g vercel
cd build/web
vercel --prod
```

### Firebase Hosting

```bash
npm install -g firebase-tools
firebase login
firebase init hosting  # Choisir build/web comme dossier public
firebase deploy
```

---

## 8. AMÉLIORATIONS SUGGÉRÉES

### Priorité 1 — Rapides à implémenter

- [ ] GPS natif : ajouter un bouton "Ma position" sur la carte (package geolocator déjà inclus)
- [ ] Sauvegarde locale automatique du projet en cours (SharedPreferences)
- [ ] Animations Lottie sur la landing et les transitions
- [ ] Mode sombre automatique

### Priorité 2 — Fonctionnalités clés

- [ ] Dessin de parcelle sur la carte (polygone)
- [ ] Calcul automatique de surface depuis le polygone
- [ ] Upload de documents photo/PDF pour les dossiers de financement
- [ ] Historique des projets sauvegardés (liste)
- [ ] Partage du design par lien ou QR code

### Priorité 3 — Intelligence

- [ ] Intégrer Claude API pour des recommandations personnalisées en langage naturel
- [ ] Projections climatiques DRIAS (horizons 2050/2080)
- [ ] Connexion AgroforesTreeAdvice (DIGITAF) pour recommandation d'espèces
- [ ] Calcul carbone avec OpenFarmCarbonTracker
- [ ] Comparaison côte-à-côte de 2 scénarios
- [ ] Timeline de plantation et entretien sur 20 ans

### Priorité 4 — Scale

- [ ] Notifications push (rappels financement)
- [ ] Communauté : carte des projets agroforestiers
- [ ] API publique TerraSync pour partenaires
- [ ] Multi-langue (ES, DE, IT, PT)
- [ ] Mode offline complet avec sync

---

## 9. RÉSOLUTION DE PROBLÈMES

### "flutter pub get" échoue

```bash
flutter clean
flutter pub cache repair
flutter pub get
```

### Erreur de version Dart/Flutter

```bash
flutter upgrade
flutter pub get
```

### SoilGrids renvoie des erreurs

L'API SoilGrids peut être lente ou indisponible temporairement. Le fallback automatique prend le relais. Vérifier : https://rest.isric.org/soilgrids/v2.0/docs

### IGN Géoportail ne répond pas

L'ancienne URL `wxs.ign.fr` est dépréciée. Le code utilise la nouvelle URL `data.geopf.fr`. Si l'API est indisponible, le fallback s'active.

### La carte ne s'affiche pas sur le web

Vérifier la connectivité réseau. Les tuiles OpenStreetMap nécessitent une connexion internet.

### L'app crash au démarrage

```bash
flutter run --verbose  # Pour voir les logs détaillés
```

### Permissions Android

Ajouter dans `android/app/src/main/AndroidManifest.xml` :
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
```

### Permissions iOS

Ajouter dans `ios/Runner/Info.plist` :
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>TerraSync needs your location to find your parcel.</string>
```

---

## Coûts récapitulatifs

| Poste | Coût |
|-------|------|
| Flutter SDK | Gratuit |
| APIs (OpenWeather free tier) | 0€ |
| SoilGrids, IGN, Nominatim | 0€ |
| Supabase (free tier : 500MB, 50K users) | 0€ |
| Netlify/Vercel hosting | 0€ |
| Domaine terrasync.eu | ~12€/an |
| Google Play Console (une fois) | 25€ |
| Apple Developer (par an, si iOS) | 99€/an |
| **Total prototype/MVP** | **0€** |
| **Total avec stores** | **~25–136€** |
