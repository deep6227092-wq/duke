import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = FutureProvider<SharedPreferences>((ref) async {
  return await SharedPreferences.getInstance();
});

class BusinessSettingsNotifier extends StateNotifier<AsyncValue<String>> {
  final Future<SharedPreferences> _prefsFuture;

  BusinessSettingsNotifier(this._prefsFuture) : super(const AsyncValue.loading()) {
    _loadBusinessName();
  }

  Future<void> _loadBusinessName() async {
    try {
      final prefs = await _prefsFuture;
      final name = prefs.getString('business_name') ?? 'My Business';
      state = AsyncValue.data(name);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateBusinessName(String newName) async {
    try {
      final prefs = await _prefsFuture;
      await prefs.setString('business_name', newName);
      state = AsyncValue.data(newName);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final businessSettingsProvider = StateNotifierProvider<BusinessSettingsNotifier, AsyncValue<String>>((ref) {
  final prefsFuture = ref.watch(sharedPreferencesProvider.future);
  return BusinessSettingsNotifier(prefsFuture);
});
