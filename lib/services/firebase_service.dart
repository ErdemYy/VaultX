class FirebaseService {
  const FirebaseService._();

  static Future<void> initialize() async {
    await Future<void>.delayed(const Duration(milliseconds: 850));
  }
}
