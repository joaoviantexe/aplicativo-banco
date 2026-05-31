import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import '../services/firebase_service.dart';
import '../models/transaction_model.dart';
import '../widgets/progress_bar.dart';
import '../widgets/button.dart';

class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  final _emailController = TextEditingController();
  final _amountController = TextEditingController();
  final _messageController = TextEditingController();

  bool _isProcessing = false;
  double _currentBalance = 0.0;
  bool _isLoadingBalance = true;
  String? _currentUserEmail;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _amountController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    try {
      final userData = await FirebaseService.instance.getUserData();
      if (mounted) {
        setState(() {
          _currentBalance = (userData['balance'] as num?)?.toDouble() ?? 0.0;
          _currentUserEmail = userData['email'];
          _isLoadingBalance = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingBalance = false);
    }
  }

  Future<void> _processTransfer() async {
    final email = _emailController.text.trim();

    if (email.isEmpty || _amountController.text.isEmpty) {
      _showError('Preencha os campos obrigatórios (Email, Valor).');
      return;
    }
    if (email == _currentUserEmail) {
      _showError('Você não pode enviar saldo para si mesmo.');
      return;
    }
    final double? amount = double.tryParse(_amountController.text.replaceAll(',', '.'));
    if (amount == null || amount <= 0) {
      _showError('Insira um valor válido e positivo.');
      return;
    }
    if (amount > _currentBalance) {
      _showError('Saldo insuficiente. Você possui R\$ ${_currentBalance.toStringAsFixed(2)}');
      return;
    }

    setState(() => _isProcessing = true);

    try {
      final recipientData = await FirebaseService.instance.checkIfEmailExists(email);
      if (recipientData == null) {
        final bool confirm = await _showConfirmationDialog();
        if (!confirm) {
          setState(() => _isProcessing = false);
          return;
        }
      }

      final String recipientName = recipientData?['name'] ?? 'Usuário Externo';
      final now = DateTime.now();
      final String formattedDate = '${DateFormat('dd/MM/yyyy').format(now)} | ${DateFormat('HH:mm').format(now)}';

      // Executa a transferência dupla (remetente -> destinatário)
      await FirebaseService.instance.processTransfer(email, amount, _messageController.text.trim(), formattedDate);
      
      await _loadUserData();

      if (!mounted) return;

      final String msgCapture = _messageController.text.trim();
      _clearFields();

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          title: const Text('Sucesso!'),
          content: Text('Valor: R\$ ${amount.toStringAsFixed(2)}\nDestinatário: $recipientName'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                Share.share(
                  'Comprovante AeroWallet\n\n'
                  'Transferência de R\$ ${amount.toStringAsFixed(2)}\n'
                  'Para: $recipientName ($email)\n'
                  'Mensagem: $msgCapture\n'
                  'Data: $formattedDate\n\n'
                  'Seu dinheiro em movimento!',
                );
              },
              child: const Text('Compartilhar Comprovante'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _clearFields() {
    _emailController.clear();
    _amountController.clear();
    _messageController.clear();
  }

  Future<bool> _showConfirmationDialog() async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
            title: const Text('Atenção'),
            content: const Text('Este usuário ainda não está registrado no AeroPay. Enviar mesmo assim?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancelar', style: TextStyle(color: Colors.red)),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Enviar mesmo assim', style: TextStyle(color: Colors.blue)),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.red,
      ),
    );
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
            const Text('AeroWallet', style: TextStyle(fontFamily: 'Neuropol X', color: Color(0xFFD3E5FA))),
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
      body: _isLoadingBalance
          ? const ProgressBar()
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'E-mail'),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Valor'),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _messageController,
                    keyboardType: TextInputType.text,
                    decoration: const InputDecoration(labelText: 'Mensagem (Opcional)'),
                  ),
                  const SizedBox(height: 24),
                  Button(text: 'Enviar', onPressed: _processTransfer, isLoading: _isProcessing),
                ],
              ),
            ),
    );
  }
}
