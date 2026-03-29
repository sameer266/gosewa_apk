import 'package:flutter/cupertino.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const storage = FlutterSecureStorage();

Future<void> saveAccessToken(String accessToken) async {
  debugPrint('Saving access token: $accessToken');
  await storage.write(key: 'accessToken', value: accessToken);
  debugPrint('Access token saved successfully');
}

Future<void> saveRefreshToken(String refreshToken) async {
  debugPrint('Saving refresh token: $refreshToken');
  await storage.write(key: 'refreshToken', value: refreshToken);
  debugPrint('Refresh token saved successfully');
}

Future<void> saveUserRole(String userRole) async {
  debugPrint('User Role: $userRole');
  await storage.write(key: 'userRole', value: userRole);
  debugPrint('User Token saved successfully');
}

Future<String?> getUserRole() async {
  debugPrint('Fetching user role');
  String? userRole = await storage.read(key: 'userRole');
  debugPrint('User role retrieved: $userRole');
  return userRole;
}

Future<void> deleteUserRole() async {
  debugPrint('Deleting UserRole');
  await storage.delete(key: 'userRole');
  debugPrint('UserRole deleted successfully');
}


Future<String?> getAccessToken() async {
  debugPrint('Fetching access token');
  String? accessToken = await storage.read(key: 'accessToken');
  debugPrint('Access token retrieved: $accessToken');
  return accessToken;
}

Future<String?> getRefreshToken() async {
  debugPrint('Fetching refresh token');
  String? refreshToken = await storage.read(key: 'refreshToken');
  debugPrint('Refresh token retrieved: $refreshToken');
  return refreshToken;
}

Future<void> deleteRefreshToken() async {
  debugPrint('Deleting refresh token');
  await storage.delete(key: 'refreshToken');
  debugPrint('Refresh token deleted successfully');
}

Future<void> deleteAccessToken() async {
  debugPrint('Deleting access token');
  await storage.delete(key: 'accessToken');
  debugPrint('Access token deleted successfully');
}
