import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:convert';
import '../services/firebase_service.dart';
import '../models/transaction_model.dart';
import '../widgets/progress_bar.dart';
import 'dart:async';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double _balance = 0.0;
  String _userName = 'Usuário';
  String? _photoUrl;
  List<TransactionModel> _transactions = [];
  bool _isLoading = true;
  bool _isUploadingPhoto = false;
  StreamSubscription? _txSubscription;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _listenToTransactions();
  }

  Future<void> _loadUserData() async {
    try {
      final userData = await FirebaseService.instance.getUserData();
      if (mounted) {
        setState(() {
          _userName = userData['name'] ?? 'Usuário';
          _balance = (userData['balance'] as num?)?.toDouble() ?? 0.0;
          _photoUrl = userData['photoUrl'];
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _listenToTransactions() {
    _txSubscription = FirebaseService.instance.getTransactionsStream().listen((txList) {
      if (mounted) setState(() => _transactions = txList);
    });
  }

  @override
  void dispose() {
    _txSubscription?.cancel();
    super.dispose();
  }

  ImageProvider _getImageProvider(String url) {
    if (url.startsWith('http')) {
      return NetworkImage(url);
    } else {
      return MemoryImage(base64Decode(url));
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 30, maxWidth: 250, maxHeight: 250);
    if (pickedFile == null) return;
    setState(() => _isUploadingPhoto = true);
    
    try {
      final bytes = await pickedFile.readAsBytes();
      final base64Image = base64Encode(bytes);
      
      await FirebaseService.instance.updatePhotoUrl(base64Image);
      if (!mounted) return;
      setState(() => _photoUrl = base64Image);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Falha ao salvar a foto.', style: TextStyle(color: Colors.white)),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isUploadingPhoto = false);
    }
  }

  void _shareComprovante(TransactionModel t) {
    final String valor = 'R\$ ${t.amount.abs().toStringAsFixed(2)}';
    final String texto =
        'Comprovante AeroWallet\n\n'
        '${t.title}\n'
        'Valor: $valor\n'
        'Data: ${t.date}'
        '${t.message != null && t.message!.isNotEmpty ? '\nMensagem: ${t.message}' : ''}';
    Share.share(texto);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF245EDC),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/icon/app_icon.png', height: 28),
            const SizedBox(width: 8),
            const Text(
              'AeroWallet',
              style: TextStyle(fontFamily: 'Neuropol X', color: Color(0xFFD3E5FA)),
            ),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app, color: Colors.white),
            onPressed: () async {
              final navigator = Navigator.of(context);
              await FirebaseService.instance.logout();
              navigator.pushReplacementNamed('/login');
            },
          ),
        ],
      ),
      body: _isLoading
          ? const ProgressBar()
          : ListView(
              padding: EdgeInsets.zero,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: _pickImage,
                        child: _isUploadingPhoto
                            ? const SizedBox(width: 60, height: 60, child: ProgressBar())
                            : Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  color: Colors.grey[300],
                                  image: _photoUrl != null && _photoUrl!.isNotEmpty
                                      ? DecorationImage(image: _getImageProvider(_photoUrl!), fit: BoxFit.cover)
                                      : null,
                                ),
                                child: _photoUrl == null || _photoUrl!.isEmpty
                                    ? const Icon(Icons.person, size: 40, color: Colors.grey)
                                    : null,
                              ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _userName,
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                            const SizedBox(height: 4),
                            const Text('Saldo:', style: TextStyle(fontSize: 14, color: Colors.white)),
                            Text(
                              'R\$ ${_balance.toStringAsFixed(2)}',
                              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const Divider(height: 1, color: Colors.black),

                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Text(
                    'Histórico',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),

                if (_transactions.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(32.0),
                    child: Center(
                      child: Text('Nenhuma movimentação ainda.', style: TextStyle(color: Colors.white70)),
                    ),
                  )
                else
                  ..._transactions.map((t) => Column(
                        children: [
                          ListTile(
                            onTap: () => _shareComprovante(t),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.grey[300],
                                border: Border.all(color: Colors.black26),
                              ),
                              child: t.contactEmail == null || t.contactEmail!.isEmpty
                                  ? const Icon(Icons.person, color: Colors.grey)
                                  : FutureBuilder<String?>(
                                      future: FirebaseService.instance.getContactPhoto(t.contactEmail!),
                                      builder: (context, snapshot) {
                                        if (snapshot.connectionState == ConnectionState.waiting) {
                                          return const Icon(Icons.person, color: Colors.grey);
                                        }
                                        final photoUrl = snapshot.data;
                                        if (photoUrl == null || photoUrl.isEmpty) {
                                          return const Icon(Icons.person, color: Colors.grey);
                                        }
                                        return Container(
                                          decoration: BoxDecoration(
                                            image: DecorationImage(
                                              image: _getImageProvider(photoUrl),
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                            ),
                            title: Text(t.title, style: const TextStyle(fontSize: 16, color: Colors.white)),
                            subtitle: Text(
                              '${t.date}${t.message != null && t.message!.isNotEmpty ? '\n"${t.message}"' : ''}',
                              style: const TextStyle(fontSize: 12, color: Colors.white70),
                            ),
                            trailing: Text(
                              t.amount > 0 ? '+ R\$ ${t.amount.toStringAsFixed(2)}' : '- R\$ ${t.amount.abs().toStringAsFixed(2)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          const Divider(height: 1, color: Colors.black),
                        ],
                      )),

                const SizedBox(height: 40),
              ],
            ),
    );
  }
}
