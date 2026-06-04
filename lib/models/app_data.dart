import '../models/models.dart';

/// Données statiques de l'application
class AppData {
  static const cropCategories = [
    CropCategory(label: '🌾 Céréales / Cereals', crops: [
      Crop(id: 'wheat', fr: 'Blé tendre', en: 'Soft wheat', subFr: 'Blé d\'hiver — compatible agroforesterie', subEn: 'Winter wheat — agroforestry compatible'),
      Crop(id: 'barley', fr: 'Orge', en: 'Barley', subFr: 'Hiver ou printemps', subEn: 'Winter or spring'),
      Crop(id: 'maize', fr: 'Maïs', en: 'Maize', subFr: 'Grain ou ensilage — attention ombrage', subEn: 'Grain or silage — shade sensitive'),
      Crop(id: 'oats', fr: 'Avoine', en: 'Oats', subFr: 'Bonne tolérance ombrage', subEn: 'Good shade tolerance'),
      Crop(id: 'triticale', fr: 'Triticale', en: 'Triticale', subFr: 'Hybride blé-seigle — rustique', subEn: 'Wheat-rye hybrid — hardy'),
    ]),
    CropCategory(label: '🌻 Oléagineux & Protéagineux', crops: [
      Crop(id: 'rapeseed', fr: 'Colza', en: 'Rapeseed', subFr: 'Oléagineux — bon précédent', subEn: 'Oilseed — good rotation'),
      Crop(id: 'sunflower', fr: 'Tournesol', en: 'Sunflower', subFr: 'Héliophile — espacement requis', subEn: 'Sun-loving — spacing needed'),
      Crop(id: 'peas', fr: 'Pois protéagineux', en: 'Field peas', subFr: 'Fixateur N — synergie arbres', subEn: 'N fixer — tree synergy'),
      Crop(id: 'fababeans', fr: 'Féverole', en: 'Faba beans', subFr: 'Légumineuse — améliore le sol', subEn: 'Legume — improves soil'),
    ]),
    CropCategory(label: '🥬 Cultures spécialisées', crops: [
      Crop(id: 'sugarbeet', fr: 'Betterave sucrière', en: 'Sugar beet', subFr: 'Sol profond requis', subEn: 'Deep soil needed'),
      Crop(id: 'potatoes', fr: 'Pommes de terre', en: 'Potatoes', subFr: 'Rotation importante', subEn: 'Rotation important'),
    ]),
    CropCategory(label: '🌿 Prairies & Fourrages', crops: [
      Crop(id: 'alfalfa', fr: 'Luzerne', en: 'Alfalfa', subFr: 'Pérenne — excellent fixateur N', subEn: 'Perennial — excellent N fixer'),
      Crop(id: 'grass', fr: 'Prairie permanente', en: 'Permanent grassland', subFr: 'Pâturage ou fauche', subEn: 'Grazing or hay'),
      Crop(id: 'sainfoin', fr: 'Sainfoin', en: 'Sainfoin', subFr: 'Fourrage mellifère', subEn: 'Bee-friendly fodder'),
    ]),
  ];

  static const objectives = [
    Objective(id: 'timber', icon: '🪵', fr: 'Production de bois d\'œuvre', en: 'Quality timber production'),
    Objective(id: 'food', icon: '🥜', fr: 'Production alimentaire (fruits, noix)', en: 'Food production (fruits, nuts)'),
    Objective(id: 'carbon', icon: '🌍', fr: 'Séquestration carbone', en: 'Carbon sequestration'),
    Objective(id: 'biodiv', icon: '🦋', fr: 'Biodiversité & corridors écologiques', en: 'Biodiversity & ecological corridors'),
    Objective(id: 'shade', icon: '🐄', fr: 'Ombrage pour le bétail', en: 'Livestock shade & welfare'),
    Objective(id: 'soil', icon: '🌱', fr: 'Santé et fertilité des sols', en: 'Soil health & fertility'),
    Objective(id: 'income', icon: '💰', fr: 'Diversification des revenus', en: 'Income diversification'),
    Objective(id: 'water', icon: '💧', fr: 'Gestion de l\'eau', en: 'Water management'),
    Objective(id: 'wind', icon: '🌬️', fr: 'Protection brise-vent', en: 'Windbreak protection'),
  ];

  static const constraints = [
    Constraint(id: 'machinery', fr: 'Passage d\'engins agricoles', en: 'Agricultural machinery access'),
    Constraint(id: 'budget', fr: 'Budget initial limité', en: 'Limited initial budget'),
    Constraint(id: 'labor', fr: 'Faible main-d\'œuvre', en: 'Low labor availability'),
    Constraint(id: 'irrigation', fr: 'Pas d\'irrigation', en: 'No irrigation'),
    Constraint(id: 'slope', fr: 'Terrain en pente (> 5%)', en: 'Sloping terrain (> 5%)'),
    Constraint(id: 'deer', fr: 'Pression cervidés', en: 'Deer / wildlife pressure'),
  ];

  static const scenarios = [
    Scenario(
      id: 'alley',
      fr: 'Système en allées optimisé carbone',
      en: 'Carbon-Optimized Alley Cropping',
      descFr: 'Rangées d\'arbres espacées de 24–28m pour le passage des machines et la capture carbone. Combinaison d\'essences à croissance rapide et feuillus nobles.',
      descEn: 'Tree rows spaced 24–28m for machinery access and carbon capture. Combines fast-growing species with noble hardwoods.',
      typeFr: 'Agroforesterie intraparcellaire', typeEn: 'Intraparcellary agroforestry',
      speciesFr: 'Robinier, Saule blanc, Merisier', speciesEn: 'Black locust, White willow, Wild cherry',
      densityFr: '50 arbres/ha (moyen)', densityEn: '50 trees/ha (medium)',
      spacing: '24m × 5m',
      cropsFr: 'Blé, Orge, Colza, Pois', cropsEn: 'Wheat, Barley, Rapeseed, Peas',
      benefitsFr: ['Séquestration 0.5–1.5 tCO₂/ha/an', 'Structure du sol améliorée', 'Bois d\'œuvre à 25–40 ans', 'Compatible PAC'],
      benefitsEn: ['Sequestration 0.5–1.5 tCO₂/ha/yr', 'Improved soil structure', 'Timber at 25–40 years', 'CAP compatible'],
      score: 92,
    ),
    Scenario(
      id: 'silvo',
      fr: 'Système silvopastoral diversifié',
      en: 'Diversified Silvopastoral System',
      descFr: 'Pâturage + arbres pour ombre, fourrage et bois. Réduit le stress thermique du bétail et génère des revenus complémentaires.',
      descEn: 'Grazing + trees for shade, fodder and timber. Reduces livestock heat stress and generates supplementary income.',
      typeFr: 'Silvopastoralisme', typeEn: 'Silvopasture',
      speciesFr: 'Noyer hybride, Merisier, Aulne', speciesEn: 'Hybrid walnut, Wild cherry, Black alder',
      densityFr: '30–40 arbres/ha', densityEn: '30–40 trees/ha',
      spacing: 'Irrégulier, 8–15m',
      cropsFr: 'Prairie permanente, Luzerne', cropsEn: 'Permanent grassland, Alfalfa',
      benefitsFr: ['Bien-être animal (+15% pâturage)', 'Biodiversité sol et aérienne', 'Noix dès 8 ans', 'Bois noble 30+ ans'],
      benefitsEn: ['Animal welfare (+15% grazing)', 'Soil and aerial biodiversity', 'Nuts from year 8', 'Noble timber 30+ years'],
      score: 85,
    ),
    Scenario(
      id: 'hedge',
      fr: 'Réseau de haies multifonctionnelles',
      en: 'Multifunctional Hedgerow Network',
      descFr: 'Haies mixtes multi-strates et arbres isolés créant des corridors écologiques. Intervention minimale après implantation.',
      descEn: 'Multi-layered mixed hedgerows and scattered trees creating ecological corridors. Minimal intervention after establishment.',
      typeFr: 'Haies + arbres champêtres', typeEn: 'Hedgerows + scattered trees',
      speciesFr: 'Érable, Charme, Aubépine, Noisetier, Sureau', speciesEn: 'Field maple, Hornbeam, Hawthorn, Hazel, Elder',
      densityFr: 'Variable (bordures)', densityEn: 'Variable (boundaries)',
      spacing: 'Linéaire + isolés',
      cropsFr: 'Toutes grandes cultures', cropsEn: 'All arable crops',
      benefitsFr: ['Biodiversité +30–50%', 'Auxiliaires de cultures', 'Brise-vent 10–15× hauteur', 'Plan Relance Haies éligible'],
      benefitsEn: ['Biodiversity +30–50%', 'Crop auxiliaries', 'Windbreak 10–15× height', 'Plan Relance Haies eligible'],
      score: 78,
    ),
  ];

  static const fundingPrograms = [
    FundingProgram(name: 'Plan de Relance Haies', fr: 'Subvention jusqu\'à 80% des coûts d\'implantation incluant plants, protections et main-d\'œuvre.', en: 'Grant up to 80% of establishment costs including plants, protections and labor.', eligible: 5, total: 7, maxFund: '80%', type: 'Subvention'),
    FundingProgram(name: 'Éco-régimes PAC', fr: 'Paiements annuels de 7€ à 110€/ha selon le niveau d\'engagement.', en: 'Annual payments of €7 to €110/ha depending on commitment level.', eligible: 4, total: 7, maxFund: '110€/ha/an', type: 'Paiement annuel'),
    FundingProgram(name: 'Label Bas-Carbone', fr: 'Revenus estimés 30–50€/tCO₂ séquestrée. Audit initial requis.', en: 'Estimated revenue €30–50/tCO₂ sequestered. Initial audit required.', eligible: 3, total: 6, maxFund: '30–50€/tCO₂', type: 'Revenus carbone'),
    FundingProgram(name: 'PCAE Régional', fr: 'Cofinancement régional pour investissements structurants agroforestiers.', en: 'Regional co-financing for structural agroforestry investments.', eligible: 3, total: 8, maxFund: '40%', type: 'Subvention'),
  ];

  static Scenario getScenario(String? id) =>
      scenarios.firstWhere((s) => s.id == id, orElse: () => scenarios.first);
}
