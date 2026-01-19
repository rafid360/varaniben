import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class SavedAdsService {
  static const String _key = 'saved_ads';

  static Future<List<String>> getSavedAdIds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? [];
  }

  static Future<bool> isAdSaved(String adId) async {
    final savedIds = await getSavedAdIds();
    return savedIds.contains(adId);
  }

  static Future<void> saveAd(String adId) async {
    final prefs = await SharedPreferences.getInstance();
    final savedIds = prefs.getStringList(_key) ?? [];
    if (!savedIds.contains(adId)) {
      savedIds.add(adId);
      await prefs.setStringList(_key, savedIds);
    }
  }

  static Future<void> unsaveAd(String adId) async {
    final prefs = await SharedPreferences.getInstance();
    final savedIds = prefs.getStringList(_key) ?? [];
    savedIds.remove(adId);
    await prefs.setStringList(_key, savedIds);
  }

  static Future<void> toggleSaveAd(String adId) async {
    if (await isAdSaved(adId)) {
      await unsaveAd(adId);
    } else {
      await saveAd(adId);
    }
  }
}
