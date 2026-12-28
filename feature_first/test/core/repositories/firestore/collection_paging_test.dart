import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_app_template/core/repositories/firestore/collection_paging_listener_repository.dart';
import 'package:flutter_app_template/core/repositories/firestore/collection_paging_repository.dart';
import 'package:flutter_app_template/core/repositories/firestore/document.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'collection_paging_test.mocks.dart';

@GenerateNiceMocks([
  MockSpec<Query<SnapType>>(as: #MockQuery),
  MockSpec<QuerySnapshot<SnapType>>(as: #MockQuerySnapshot),
  MockSpec<DocumentChange<SnapType>>(as: #MockDocumentChange),
  MockSpec<DocumentSnapshot<SnapType>>(as: #MockDocumentSnapshot),
  MockSpec<DocumentReference<SnapType>>(as: #MockDocumentReference),
])
void main() {
  test('キャッシュの取得でも、件数を制限すること', () async {
    final query = MockQuery();
    final snapshot = MockQuerySnapshot();
    when(query.limit(any)).thenReturn(query);
    when(query.get(any)).thenAnswer((_) async => snapshot);
    when(snapshot.docs).thenReturn([]);

    await CollectionPagingRepository<SnapType>(
      query: query,
      initialLimit: 20,
      decode: (data) => data,
    ).fetch(fromCache: (_) {});

    /// キャッシュとサーバーの2回分
    verify(query.limit(20)).called(2);
  });

  test('リスナーで変更を受け取っても、通知済みのリストを変更しないこと', () async {
    QuerySnapshot<SnapType> addedAt(int index) {
      final doc = MockDocumentSnapshot();
      when(doc.reference).thenReturn(MockDocumentReference());
      when(doc.exists).thenReturn(true);
      when(doc.data()).thenReturn({'index': index});
      final change = MockDocumentChange();
      when(change.type).thenReturn(DocumentChangeType.added);
      when(change.newIndex).thenReturn(index);
      when(change.doc).thenReturn(doc);
      final snapshot = MockQuerySnapshot();
      when(snapshot.docChanges).thenReturn([change]);
      return snapshot;
    }

    final query = MockQuery();
    final snapshots = StreamController<QuerySnapshot<SnapType>>();
    when(query.limit(any)).thenReturn(query);
    when(query.snapshots()).thenAnswer((_) => snapshots.stream);
    final repository = CollectionPagingListenerRepository<SnapType>(
      query: query,
      initialLimit: 20,
      decode: (data) => data,
    )..fetch();
    await pumpEventQueue();

    snapshots.add(addedAt(0));
    await pumpEventQueue();
    final first = repository.data.value;
    expect(first, hasLength(1));

    snapshots.add(addedAt(1));
    await pumpEventQueue();
    expect(first, hasLength(1));
    expect(repository.data.value, hasLength(2));

    await repository.dispose();
    await snapshots.close();
  });
}
