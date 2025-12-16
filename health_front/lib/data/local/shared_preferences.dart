import 'package:flutter/cupertino.dart';
import 'package:shared_preferences/shared_preferences.dart';


const String prefSelectedLanguageCode = "language";
const String _keyUserId = "USER_ID";
const String _keyToken = "USER_TOKEN";
const String _keyRefreshToken = "REFRESH_TOKEN";
const String _keyIdToken = "ID_TOKEN";
const String _keyLat = "USER_LAT";
const String _keyLng = "USER_LNG";
const String _keyEmail = "user_email";
 const String _keyFullName = "full_name";
 const String _keyProfilePicture = "profile_picture";
 const String _nameKey = "name_key";
 const String _isQrScannedKey = "is_qr_scanned";
const String _isProfileCompletedKey = "IS_PROFILE_COMPLETED";





class GlobalPreferences {
  static final GlobalPreferences _instance = GlobalPreferences._internal();
  SharedPreferences? _prefs;

  factory GlobalPreferences() {
    return _instance;
  }

  GlobalPreferences._internal();

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  SharedPreferences? get prefs => _prefs;
  /// stores the user id
  Future<void> saveUserId(String userId) async {
    SharedPreferences? prefs = GlobalPreferences().prefs;
    await prefs?.setString(_keyUserId, userId);
  }
  Future<void> saveLat(double lat) async {
    SharedPreferences? prefs = GlobalPreferences().prefs;
    await prefs?.setDouble(_keyLat, lat);
  }

  Future<void> saveIsQrScanned(bool isQrScanned) async {
    await _prefs?.setBool(_isQrScannedKey, isQrScanned);
  }
  bool? getIsQrScanned()  {
    SharedPreferences? prefs = GlobalPreferences().prefs;
    return prefs?.getBool(_isQrScannedKey);
  }
  Future<void> saveLng(double lng) async {
    await _prefs?.setDouble(_keyLng, lng);
  }


  Future<void> saveIsProfileCompleted(bool isCompleted) async {
    await _prefs?.setBool(_isProfileCompletedKey, isCompleted);
  }

  // Retrieve profile completion flag
  bool? getIsProfileCompleted() {
    return _prefs?.getBool(_isProfileCompletedKey);
  }

  double? getLat()  {
    SharedPreferences? prefs = GlobalPreferences().prefs;
    return prefs?.getDouble(_keyLat);
  }
  /// Retrieves the stored longitude
  double? getLng()  {
    SharedPreferences? prefs = GlobalPreferences().prefs;
    return prefs?.getDouble(_keyLng);
  }
  String? getFullName() {
    SharedPreferences? prefs = GlobalPreferences().prefs;
    return prefs?.getString(_keyFullName);
  }

  /// retrieves the stored user id
  /// String? userId = await GlobalPreferences().getUserId();

  String? getUserId()  {
    return _prefs?.getString(_keyUserId);
  }

  /// clears the stored user id logout
  Future<void> clearUserId() async {
    await _prefs?.remove(_keyUserId);
  }

  /// stores the user token
  Future<void> saveToken(String token) async {
    await _prefs?.setString(_keyToken, token);
  }
  Future<void> saveIdToken(String Idtoken) async {
    await _prefs?.setString(_keyIdToken, Idtoken);
  }
  /// stores the refresh token
  Future<void> saveRefreshToken(String refreshToken) async {
    await _prefs?.setString(_keyRefreshToken, refreshToken);
  }
  String? getRefreshToken()  {
    SharedPreferences? prefs = GlobalPreferences().prefs;
    return prefs?.getString(_keyRefreshToken);
  }

  /// retrieves the stored token
 String? getToken()  {
   SharedPreferences? prefs = GlobalPreferences().prefs;
   return prefs?.getString(_keyToken);
  }

  String? getIdToken()  {
    SharedPreferences? prefs = GlobalPreferences().prefs;
    return prefs?.getString(_keyIdToken);
  }

  /// clears the stored token
  Future<void> clearToken() async {
    await _prefs?.remove(_keyToken);
  }

  Future<Locale> setLocale(String languageCode) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    debugPrint("language code $languageCode");
    debugPrint("prefs selected language code $prefSelectedLanguageCode");
    await prefs.setString(prefSelectedLanguageCode, languageCode);
    return _locale(languageCode);
  }

  Future<Locale> getLocale() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String languageCode = prefs.getString(prefSelectedLanguageCode) ?? "en";
    return _locale(languageCode);
  }

  Locale _locale(String languageCode) {
    return languageCode.isNotEmpty
        ? Locale(languageCode, '')
        : const Locale('en', '');
  }

  void changeLanguage(BuildContext context, String selectedLanguageCode) async {
    var locale = await setLocale(selectedLanguageCode);
    debugPrint("locale ? $locale");
    //MyApp.setLocale(context, locale);
  }

  // Save user email
  Future<void> saveUserEmail(String email) async {
    await _prefs?.setString(_keyEmail, email);
  }

  // Retrieve user email
  String? getUserEmail() {
    return _prefs?.getString(_keyEmail);
  }
// Save full name
  Future<void> saveFullName(String fullName) async {
    await _prefs?.setString(_keyFullName, fullName);
  }
// Save profile picture URL
  Future<void> saveProfilePicture(String profileUrl) async {
    await _prefs?.setString(_keyProfilePicture, profileUrl);
  }

  Future<void> saveName(String name) async {
    await _prefs?.setString(_nameKey, name);
  }
  String? getName() {
    return _prefs?.getString(_nameKey);
  }
  // Retrieve profile picture URL
  String? getProfilePicture() {
    return _prefs?.getString(_keyProfilePicture);
  }

  Future<void> clearPrefs() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUserId);
    await prefs.remove(_keyToken);
    await prefs.remove(_keyLat);
    await prefs.remove(_keyLng);
    await prefs.remove(_keyEmail);
    await prefs.remove(_keyFullName);
    await prefs.remove(_keyProfilePicture);
    await prefs.remove(_nameKey);
  }

}