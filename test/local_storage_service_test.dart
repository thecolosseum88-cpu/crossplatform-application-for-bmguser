import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bmg_mobile_user_app/core/local_storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  group('LocalStorageService Test', () {
    late LocalStorageService storageService;

    setUp(() async {
      storageService = LocalStorageService();
      await storageService.init();
    });

    test('setString and getString', () async {
      await storageService.setString('testKey', 'testValue');
      expect(storageService.getString('testKey'), 'testValue');
    });

    test('setBool and getBool', () async {
      await storageService.setBool('testBool', true);
      expect(storageService.getBool('testBool'), true);
    });

    test('setJson and getJson', () async {
      final testMap = {'name': 'John', 'age': 30};
      await storageService.setJson('user_profile', testMap);
      expect(storageService.getJson('user_profile'), testMap);
    });

    test('remove key', () async {
      await storageService.setString('removeKey', 'toRemove');
      await storageService.remove('removeKey');
      expect(storageService.getString('removeKey'), null);
    });

    test('clear all', () async {
      await storageService.setString('key1', 'val1');
      await storageService.setString('key2', 'val2');
      await storageService.clear();
      expect(storageService.getString('key1'), null);
      expect(storageService.getString('key2'), null);
    });
  });
}
