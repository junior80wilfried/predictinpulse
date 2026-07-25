import '../../core/database/local_database.dart';
import '../models/rendement_model.dart';
import '../models/culture_model.dart';

class RendementRepository {
  final LocalDatabase _localDb = LocalDatabase();

  Future<RendementPredictionModel> predire({
    required CultureModel culture,
    required double superficieHa,
    required String typeSol,
    required String saison,
    required String pluviometrie,
    required double rendementEstimeTHa,
  }) async {
    // Calculs basiques pour la démo (normalement fait par le modèle ML)
    final productionTotale = rendementEstimeTHa * superficieHa * 1000;
    final revenuEstime = productionTotale * 250; // Prix fictif au kg

    final predictionMap = {
      'culture_id': culture.id,
      'superficie_ha': superficieHa,
      'type_sol': typeSol,
      'saison': saison,
      'pluviometrie': pluviometrie,
      'rendement_estime_t_ha': rendementEstimeTHa,
      'production_totale_kg': productionTotale,
      'revenu_estime_fcfa': revenuEstime,
      'created_at': DateTime.now().toIso8601String(),
    };

    final id = await _localDb.insertRendement(predictionMap);

    return RendementPredictionModel(
      id: id,
      culture: culture,
      superficieHa: superficieHa,
      typeSol: typeSol,
      saison: saison,
      pluviometrie: pluviometrie,
      rendementEstimeKgHa: rendementEstimeTHa * 1000,
      rendementEstimeTHa: rendementEstimeTHa,
      productionTotaleKg: productionTotale,
      revenuEstimeFcfa: revenuEstime,
      createdAt: DateTime.now(),
    );
  }

  Future<List<RendementPredictionModel>> historique({int? cultureId}) async {
    final maps = await _localDb.getRendements();
    final cultures = await _localDb.getCultures();
    
    return maps.map((m) {
      final cultMap = cultures.firstWhere((c) => c['id'] == m['culture_id']);
      return RendementPredictionModel(
        id: m['id'] as int,
        culture: CultureModel.fromJson(cultMap),
        superficieHa: (m['superficie_ha'] as num).toDouble(),
        typeSol: m['type_sol'] as String,
        saison: m['saison'] as String,
        pluviometrie: m['pluviometrie'] as String,
        rendementEstimeKgHa: (m['rendement_estime_t_ha'] as num).toDouble() * 1000,
        rendementEstimeTHa: (m['rendement_estime_t_ha'] as num).toDouble(),
        productionTotaleKg: (m['production_totale_kg'] as num).toDouble(),
        revenuEstimeFcfa: (m['revenu_estime_fcfa'] as num).toDouble(),
        createdAt: DateTime.parse(m['created_at'] as String),
      );
    }).toList();
  }
}
