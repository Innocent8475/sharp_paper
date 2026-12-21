import 'package:flutter_test/flutter_test.dart';
import 'package:sharp_paper/state/app_state.dart';

import 'support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MemoryStore store;
  late AppState app;

  setUp(() async {
    store = MemoryStore();
    app = AppState(store);
    await app.load();
  });

  tearDown(() async {
    await app.flush();
    app.dispose();
  });

  test('first launch seeds the guide document', () {
    expect(app.docs, isNotEmpty);
    expect(app.docs.first.title, 'Getting Started');
  });

  test('createDoc derives the title from content', () {
    final d = app.createDoc(content: '# My Plan\n\nbody');
    expect(d.title, 'My Plan');
    app.updateContent(d.id, '# Renamed\n');
    expect(app.byId(d.id)!.title, 'Renamed');
  });

  test('rename stops the automatic title', () {
    final d = app.createDoc(content: '# A');
    app.rename(d.id, 'Custom');
    app.updateContent(d.id, '# B');
    expect(app.byId(d.id)!.title, 'Custom');
  });

  test('toggleTask flips the n-th checkbox only', () {
    final d = app.createDoc(content: '- [ ] a\n- [x] b\n- [ ] c');
    app.toggleTask(d.id, 0);
    app.toggleTask(d.id, 1);
    expect(app.byId(d.id)!.content, '- [x] a\n- [ ] b\n- [ ] c');
  });

  test('pinned documents sort first', () {
    final a = app.createDoc(content: '# A');
    app.createDoc(content: '# B');
    app.togglePin(a.id);
    expect(app.recents.first.id, a.id);
  });

  test('empty new documents are discarded', () {
    final d = app.createDoc();
    app.discardIfEmpty(d.id);
    expect(app.byId(d.id), isNull);
  });

  test('duplicate and remove', () {
    final d = app.createDoc(content: '# Orig');
    final copy = app.duplicate(d.id)!;
    expect(copy.content, '# Orig');
    app.remove(copy.id);
    expect(app.byId(copy.id), isNull);
  });
}
