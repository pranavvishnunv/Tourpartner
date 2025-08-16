import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/district.dart';
import '../models/place.dart';
import '../models/stop.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // DISTRICTS
  Stream<List<District>> streamDistricts() {
    return _db.collection('districts').orderBy('name').snapshots().map(
          (s) => s.docs.map((d) => District.fromMap(d.id, d.data())).toList(),
        );
  }

  // STOPS (official plan)
  Future<List<Stop>> getStopsForDistrict(String districtId) async {
    final snapshot = await _db
        .collection('districts')
        .doc(districtId)
        .collection('stops')
        .orderBy('timeOrder', descending: false)
        .get();
    return snapshot.docs.map((d) => Stop.fromMap(d.data())).toList();
  }

  // APPROVED PLACES to show on district page (optional list)
  Stream<List<Place>> streamApprovedPlaces(String districtId) {
    return _db
        .collection('districts')
        .doc(districtId)
        .collection('places_approved')
        .orderBy('name')
        .snapshots()
        .map((s) => s.docs.map((d) => Place.fromMap(d.id, d.data())).toList());
  }

  // SUBMIT place as pending
  Future<void> submitPlace(String districtId, Place place) async {
    await _db
        .collection('districts')
        .doc(districtId)
        .collection('places_pending')
        .add(place.toMap());
  }

  // ADMIN: approve (move pending -> approved)
  Future<void> approvePlace(String districtId, String pendingId) async {
    final refPending = _db
        .collection('districts')
        .doc(districtId)
        .collection('places_pending')
        .doc(pendingId);
    final snap = await refPending.get();
    if (!snap.exists) return;
    final data = snap.data()!;
    await _db
        .collection('districts')
        .doc(districtId)
        .collection('places_approved')
        .add({...data, 'status': 'approved'});
    await refPending.delete();
  }

  // ADMIN: reject (delete from pending or move to rejected)
  Future<void> rejectPlace(String districtId, String pendingId, {String? reason}) async {
    final refPending = _db
        .collection('districts')
        .doc(districtId)
        .collection('places_pending')
        .doc(pendingId);
    final snap = await refPending.get();
    if (!snap.exists) return;
    final data = snap.data()!;
    await _db
        .collection('districts')
        .doc(districtId)
        .collection('places_rejected')
        .doc(pendingId)
        .set({...data, 'status': 'rejected', 'reason': reason});
    await refPending.delete();
  }

  // ADMIN: stream pending
  Stream<QuerySnapshot<Map<String, dynamic>>> streamPending(String districtId) {
    return _db
        .collection('districts')
        .doc(districtId)
        .collection('places_pending')
        .orderBy('createdAt')
        .snapshots();
  }
}