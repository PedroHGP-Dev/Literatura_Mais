import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreCatalogoService {
  const FirestoreCatalogoService(this._firestore);

  final FirebaseFirestore _firestore;

  Future<List<Map<String, dynamic>>> listarObras() async {
    final resultado = await _firestore
        .collection('obras')
        .get(const GetOptions(source: Source.server))
        .timeout(const Duration(seconds: 5));

    return resultado.docs
        .map((documento) => {...documento.data(), 'id': documento.id})
        .toList();
  }
}
