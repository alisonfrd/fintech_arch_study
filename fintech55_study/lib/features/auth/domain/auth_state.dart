class AuthState {
  const AuthState({required this.initialized, required this.uid});

  final bool initialized;
  final String? uid;

  bool get isAuthenticated => uid != null;

  static const uninitialized = AuthState(initialized: false, uid: null);
  static const signedOut = AuthState(initialized: true, uid: null);

  static AuthState signedIn(String uid) =>
      AuthState(initialized: true, uid: uid);
}
