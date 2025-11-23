class AuthMemory {
  static int? _userId;
  static String? email;
  static String? password;

  static int? get userId => _userId;

  static set userId(int? id) {
    _userId = id;
  }

  static void saveUser(int id, String e, String p) {
    _userId = id;
    email = e;
    password = p;
  }

  static void clear() {
    _userId = null;
    email = null;
    password = null;
  }
}