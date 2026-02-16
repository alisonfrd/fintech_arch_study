// import 'package:fintech55_study/core/error/failure.dart';
// import 'package:fintech55_study/data/services/firebase_auth_service.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// import '../../core/result.dart';

// enum SessionStatus { checking, unauthenticated, authenticated }

// class SessionState {
//   final SessionStatus status;
//   final User? user;
//   const SessionState._(this.status, this.user);

//   const SessionState.checking() : this._(SessionStatus.checking, null);
//   const SessionState.unauthenticated()
//     : this._(SessionStatus.unauthenticated, null);
//   const SessionState.authenticated(User user)
//     : this._(SessionStatus.authenticated, user);
// }

// class SessionRepository {
//   final FirebaseAuthService _authService;
//   SessionRepository(this._authService);

//   Stream<SessionState> watchSession() {
//     return _authService.authStateChanges().map((user) {
//       if (user == null) return const SessionState.unauthenticated();
//       return SessionState.authenticated(user);
//     });
//   }

//   Future<Result<void>> signIn(String email, String password) async {
//     try {
//       await _authService.signInEmailPassword(email, password);
//       return const Ok(null);
//     } on FirebaseAuthException catch (e) {
//       return Err(AuthError(e.message ?? 'Falha de autenticação'));
//     } catch (e) {
//       return Err(UnknownError('Erro inesperado'));
//     }
//   }

//   Future<Result<void>> signOut() async {
//     try {
//       await _authService.signOut();
//       return const Ok(null);
//     } catch (_) {
//       return Err(UnknownError('Erro ao sair'));
//     }
//   }
// }
