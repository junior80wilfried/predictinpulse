import '../../core/database/local_database.dart';
import '../models/culture_model.dart';
import '../models/recommandation_model.dart';

class CulturesRepository {
  final LocalDatabase _localDb = LocalDatabase();

  Future<List<CultureModel>> lister() async {
    try {
      // Dans un vrai cas Firebase, vous utiliseriez Firestore ici.
      // Pour la démo offline-first, on vérifie SQLite.
      final localCultures = await _localDb.getCultures();
      
      if (localCultures.isEmpty) {
        // Simulation de données initiales si la DB est vide
        final initialCultures = [
          {'id': 1, 'nom': 'Maïs', 'couleur': '#FFC107'},
          {'id': 2, 'nom': 'Manioc', 'couleur': '#4CAF50'},
          {'id': 3, 'nom': 'Tomate', 'couleur': '#F44336'},
        ];
        await _localDb.saveCultures(initialCultures);
        return initialCultures.map((e) => CultureModel.fromJson(e)).toList();
      }
      
      return localCultures.map((e) => CultureModel.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<RecommandationModel>> recommandations({
    required String typeSol,
    required String saison,
  }) async {
    // Version simplifiée pour le mode offline
    return [];
  }
}
