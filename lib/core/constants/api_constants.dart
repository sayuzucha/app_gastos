class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'http://192.168.3.19:8000/api';

  static const String login    = '$baseUrl/auth/login';
  static const String register = '$baseUrl/auth/register';
  static const String expenses = '$baseUrl/expenses';
  static const String profile  = '$baseUrl/profile';

  static String expenseById(int id) => '$baseUrl/expenses/$id';
}
