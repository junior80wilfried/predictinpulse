import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';

class AuthRepository {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  Future<UserModel> inscription({
    required String nom,
    required String email,
    required String motDePasse,
    String? telephone,
  }) async {
    try {
      UserCredential credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: motDePasse,
      );
      
      // Mise à jour du profil avec le nom
      await credential.user?.updateDisplayName(nom);
      
      return UserModel(
        id: credential.user!.uid,
        nom: nom,
        email: email,
        telephone: telephone ?? '',
      );
    } on FirebaseAuthException catch (e) {
      throw Exception(_handleAuthError(e.code));
    }
  }

  Future<UserModel> connexion({required String email, required String motDePasse}) async {
    try {
      UserCredential credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: motDePasse,
      );
      
      return UserModel(
        id: credential.user!.uid,
        nom: credential.user?.displayName ?? '',
        email: credential.user?.email ?? '',
        telephone: '',
      );
    } on FirebaseAuthException catch (e) {
      throw Exception(_handleAuthError(e.code));
    }
  }

  Future<UserModel?> utilisateurConnecte() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) return null;
    return UserModel(
      id: user.uid,
      nom: user.displayName ?? '',
      email: user.email ?? '',
      telephone: '',
    );
  }

  Future<void> deconnexion() => _firebaseAuth.signOut();

  String _handleAuthError(String code) {
    switch (code) {
      case 'user-not-found': return 'Aucun utilisateur trouvé pour cet email.';
      case 'wrong-password': return 'Mot de passe incorrect.';
      case 'email-already-in-use': return 'Cet email est déjà utilisé.';
      case 'weak-password': return 'Le mot de passe est trop faible.';
      case 'invalid-email': return 'L\'adresse email n\'est pas valide.';
      default: return 'Une erreur d\'authentification est survenue.';
    }
  }
}
