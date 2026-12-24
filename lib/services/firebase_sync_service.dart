import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/short_link.dart';

/// Live Cloud Firestore sync service storing:
/// - `links/{id}`: both `originalUrl` (full link) and `shortUrl` (shortened link)
/// - `click_events/{eventId}`: real timestamped click events powering the activity graph
/// - `settings/app_preferences`: theme, language, and toggle preferences
class FirebaseSyncService {
  FirebaseSyncService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _linksCol =>
      _db.collection('links');

  CollectionReference<Map<String, dynamic>> get _eventsCol =>
      _db.collection('click_events');

  DocumentReference<Map<String, dynamic>> get _settingsDoc =>
      _db.collection('settings').doc('app_preferences');

  Stream<List<ShortLink>> watchLinks() {
    return _linksCol
        .orderBy('createdAtMs', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => ShortLink.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Stream<List<ClickEvent>> watchClickEvents({int limit = 500}) {
    return _eventsCol
        .orderBy('timestampMs', descending: true)
        .limit(limit)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => ClickEvent.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Future<void> saveLink(ShortLink link) async {
    await _linksCol.doc(link.id).set(
          link.toMap(),
          SetOptions(merge: true),
        );
  }

  Future<void> recordClick(ShortLink link, ClickEvent event) async {
    final batch = _db.batch();
    batch.update(_linksCol.doc(link.id), {
      'clicks': FieldValue.increment(1),
    });
    batch.set(_eventsCol.doc(event.id), event.toMap());
    await batch.commit();
  }

  Future<void> deleteLink(String id) async {
    final batch = _db.batch();
    batch.delete(_linksCol.doc(id));
    final relatedEvents =
        await _eventsCol.where('linkId', isEqualTo: id).get();
    for (final doc in relatedEvents.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  Stream<Map<String, dynamic>?> watchSettings() {
    return _settingsDoc.snapshots().map((doc) => doc.data());
  }

  Future<void> saveSettings(Map<String, dynamic> data) async {
    await _settingsDoc.set(data, SetOptions(merge: true));
  }
}
