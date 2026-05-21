import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/address.dart';

class AddressRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<Address>> getUserAddresses(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('addresses')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Address.fromFirestore(doc.data(), doc.id)).toList();
    });
  }

  Future<void> addAddress(String userId, Address address) async {
    final batch = _firestore.batch();
    final addressRef = _firestore.collection('users').doc(userId).collection('addresses').doc();
    
    if (address.isDefault) {
      // Unset other defaults
      final snapshot = await _firestore.collection('users').doc(userId).collection('addresses').where('isDefault', isEqualTo: true).get();
      for (var doc in snapshot.docs) {
        batch.update(doc.reference, {'isDefault': false});
      }
    }
    
    batch.set(addressRef, address.toFirestore());
    await batch.commit();
  }

  Future<void> setDefaultAddress(String userId, String addressId) async {
    final batch = _firestore.batch();
    
    final snapshot = await _firestore.collection('users').doc(userId).collection('addresses').get();
    for (var doc in snapshot.docs) {
      batch.update(doc.reference, {'isDefault': doc.id == addressId});
    }
    
    await batch.commit();
  }
}
