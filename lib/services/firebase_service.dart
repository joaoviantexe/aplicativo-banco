import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/transaction_model.dart';

class FirebaseService {
  static final FirebaseService instance = FirebaseService._init();
  FirebaseService._init();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Map<String, String?> _photoCache = {};

  Future<User?> registerUser(String name, String email, String password) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = userCredential.user;
      if (user != null) {
        await _firestore.collection('users').doc(user.uid).set({
          'name': name,
          'email': email,
          'balance': 2750.0,
          'photoUrl': null,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      return user;
    } catch (e) {
      throw Exception('Falha ao registrar: ${e.toString()}');
    }
  }

  Future<User?> loginUser(String email, String password) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential.user;
    } catch (e) {
      throw Exception('Email ou senha inválidos.');
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  User? get currentUser => _auth.currentUser;

  Future<Map<String, dynamic>> getUserData() async {
    if (currentUser == null) throw Exception('Usuário não autenticado');
    DocumentSnapshot doc = await _firestore.collection('users').doc(currentUser!.uid).get();
    if (doc.exists) return doc.data() as Map<String, dynamic>;
    return {'name': 'Usuário', 'balance': 0.0};
  }

  Future<void> updatePhotoUrl(String url) async {
    if (currentUser == null) throw Exception('Usuário não autenticado');
    await _firestore.collection('users').doc(currentUser!.uid).update({'photoUrl': url});
    // Atualiza o cache do próprio usuário também (opcional)
    _photoCache[currentUser!.email ?? ''] = url;
  }

  Future<Map<String, dynamic>?> checkIfEmailExists(String email) async {
    final query = await _firestore.collection('users').where('email', isEqualTo: email).limit(1).get();
    if (query.docs.isNotEmpty) return query.docs.first.data();
    return null;
  }

  Future<String?> getContactPhoto(String email) async {
    if (_photoCache.containsKey(email)) return _photoCache[email];
    final data = await checkIfEmailExists(email);
    final url = data?['photoUrl'] as String?;
    _photoCache[email] = url;
    return url;
  }

  Future<void> processTransfer(String recipientEmail, double amount, String message, String formattedDate) async {
    if (currentUser == null) throw Exception('Usuário não autenticado');
    
    final senderUid = currentUser!.uid;
    final senderRef = _firestore.collection('users').doc(senderUid);
    
    // Obter UID do destinatário ANTES de iniciar a transação (restrição do Firestore)
    final recipientQuery = await _firestore.collection('users').where('email', isEqualTo: recipientEmail).limit(1).get();
    
    await _firestore.runTransaction((tx) async {
      // Lê dados do remetente
      DocumentSnapshot senderDoc = await tx.get(senderRef);
      if (!senderDoc.exists) throw Exception('Remetente não encontrado!');
      
      final senderData = senderDoc.data() as Map<String, dynamic>;
      double senderBalance = senderData['balance'] ?? 0.0;
      final senderName = senderData['name'] ?? 'Usuário';
      final senderEmail = senderData['email'] ?? '';
      
      if (senderBalance < amount) throw Exception('Saldo insuficiente.');
      
      // Atualiza saldo do remetente e registra transação de saída
      tx.update(senderRef, {'balance': senderBalance - amount});
      
      final senderTxRef = senderRef.collection('transactions').doc();
      String recipientName = recipientEmail;
      
      // Se destinatário existe, processa a entrada nele
      if (recipientQuery.docs.isNotEmpty) {
        final recipientDocSnap = recipientQuery.docs.first;
        final recipientRef = recipientDocSnap.reference;
        final recipientData = recipientDocSnap.data();
        
        recipientName = recipientData['name'] ?? recipientEmail;
        double recipientBalance = (recipientData['balance'] as num?)?.toDouble() ?? 0.0;
        
        tx.update(recipientRef, {'balance': recipientBalance + amount});
        
        final recipientTxRef = recipientRef.collection('transactions').doc();
        tx.set(recipientTxRef, {
          'title': 'De: $senderName',
          'amount': amount,
          'date': formattedDate,
          'message': message,
          'contactEmail': senderEmail,
          'timestamp': FieldValue.serverTimestamp(),
        });
      }
      
      // Salva transação de saída para o remetente
      tx.set(senderTxRef, {
        'title': 'Para: $recipientName',
        'amount': -amount,
        'date': formattedDate,
        'message': message,
        'contactEmail': recipientEmail,
        'timestamp': FieldValue.serverTimestamp(),
      });
    });
  }

  Stream<List<TransactionModel>> getTransactionsStream() {
    if (currentUser == null) return const Stream.empty();
    return _firestore
        .collection('users')
        .doc(currentUser!.uid)
        .collection('transactions')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data();
              return TransactionModel(
                id: doc.id,
                title: data['title'] ?? '',
                amount: (data['amount'] as num).toDouble(),
                date: data['date'] ?? '',
                message: data['message'],
                contactEmail: data['contactEmail'],
              );
            }).toList());
  }
}
