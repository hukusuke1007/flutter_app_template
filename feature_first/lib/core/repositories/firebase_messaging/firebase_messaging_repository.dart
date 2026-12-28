import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:rxdart/rxdart.dart';

import 'topics.dart';

part 'firebase_messaging_repository.g.dart';

@Riverpod(keepAlive: true)
FirebaseMessagingRepository firebaseMessagingRepository(Ref ref) {
  final repository = FirebaseMessagingRepository(FirebaseMessaging.instance);
  ref.onDispose(repository.dispose);
  return repository;
}

class FirebaseMessagingRepository {
  FirebaseMessagingRepository(this._firebaseMessaging);
  final FirebaseMessaging _firebaseMessaging;

  final _message = PublishSubject<RemoteMessage>();
  final _openedApp = PublishSubject<RemoteMessage>();
  final _token = PublishSubject<String>();
  final _subscriptions = <StreamSubscription<void>>[];
  var _isFetch = false;

  Stream<RemoteMessage> get message => _message;

  Stream<RemoteMessage> get openedApp => _openedApp;

  Stream<String> get fetchToken => _token;

  // 後継のregister()はトークンではなくFIDでの登録になり、ネイティブ側の設定とサーバー側の送信先の変更が必要。
  // 移行するまではトークンAPIを利用する
  // ignore: deprecated_member_use
  Future<String?> get token => _firebaseMessaging.getToken();

  void configureListener() {
    if (_isFetch) {
      return;
    }
    _isFetch = true;
    _subscriptions.addAll([
      FirebaseMessaging.onMessage.listen(_message.add),
      FirebaseMessaging.onMessageOpenedApp.listen(_openedApp.add),
      // ignore: deprecated_member_use
      _firebaseMessaging.onTokenRefresh.listen(_token.add),
    ]);
  }

  Future<void> requestPermission() async {
    // Android 13以降も通知の権限要求が必要
    await _firebaseMessaging.requestPermission();
  }

  Future<void> subscribeToTopic(Topics topic) =>
      _firebaseMessaging.subscribeToTopic(topic.value);

  Future<void> unsubscribeFromTopic(Topics topic) =>
      _firebaseMessaging.unsubscribeFromTopic(topic.value);

  // ignore: deprecated_member_use
  Future<void> deleteToken() => _firebaseMessaging.deleteToken();

  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await _message.close();
    await _openedApp.close();
    await _token.close();
  }
}
