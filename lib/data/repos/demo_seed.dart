import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Writes a repository's demo data to Firestore the first time the app
/// runs against a fresh database, so the charts aren't empty.
///
/// Each part (meals, activities, ...) is recorded in the document
/// meta/demoSeed, so deleting every entry later doesn't bring the demo
/// data back. To start over, delete the collections and meta/demoSeed in
/// the Firebase console.
Future<void> seedOnce(
  String part,
  void Function(WriteBatch batch) writeDemoData,
) async {
  final db = FirebaseFirestore.instance;
  final marker = db.collection('meta').doc('demoSeed');
  try {
    final snap = await marker.get();
    if (snap.data()?[part] == true) return;

    final batch = db.batch();
    writeDemoData(batch);
    batch.set(marker, {part: true}, SetOptions(merge: true));
    await batch.commit();
  } catch (e) {
    debugPrint('Demo data for $part not written: $e');
  }
}
