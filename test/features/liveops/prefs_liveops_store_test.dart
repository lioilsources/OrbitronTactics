import 'package:flutter_test/flutter_test.dart';
import 'package:orbitron_tactics/features/liveops/data/prefs_liveops_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('reads back what it wrote and forgets removed keys', () async {
    SharedPreferences.setMockInitialValues({});
    final store = PrefsLiveOpsStore(await SharedPreferences.getInstance());

    expect(await store.read('liveops_review_count'), isNull);
    await store.write('liveops_review_count', '2');
    expect(await store.read('liveops_review_count'), '2');
    await store.remove('liveops_review_count');
    expect(await store.read('liveops_review_count'), isNull);
  });
}
