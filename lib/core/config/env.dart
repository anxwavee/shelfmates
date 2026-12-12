class Env {
  const Env._();

  static const bool useFakes = bool.fromEnvironment('USE_FAKES');

  static const String name = String.fromEnvironment('ENV', defaultValue: 'dev');

  static const String booksBaseUrl = String.fromEnvironment(
    'BOOKS_BASE_URL',
    defaultValue: 'https://gutendex.com',
  );

  static const String meetingsBaseUrl = String.fromEnvironment(
    'MEETINGS_BASE_URL',
    defaultValue: 'https://6b1da89c7933f61bef1bb8ed.mockapi.io/api/v1',
  );

  static String get mode => useFakes ? 'fakes' : 'real API';
}
