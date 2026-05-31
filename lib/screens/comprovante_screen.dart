import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../models/transaction_model.dart';

class ComprovanteScreen extends StatelessWidget {
  const ComprovanteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final transaction = ModalRoute.of(context)!.settings.arguments as TransactionModel;
    final bool isReceived = transaction.amount > 0;
    final String valor = 'R\$ ${transaction.amount.abs().toStringAsFixed(2)}';
    final String shareText =
        'Comprovante AeroWallet\n\n'
        '${transaction.title}\n'
        'Valor: $valor\n'
        'Data: ${transaction.date}'
        '${transaction.message != null && transaction.message!.isNotEmpty ? '\nMensagem: ${transaction.message}' : ''}';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Comprovante',
          style: TextStyle(fontFamily: 'Neuropol X', color: Color(0xFFD3E5FA)),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      backgroundColor: const Color(0xFF245EDC),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Icon(
                      isReceived ? Icons.arrow_downward : Icons.arrow_upward,
                      size: 48,
                      color: isReceived ? Colors.green : Colors.red,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      isReceived ? 'Valor Recebido' : 'Valor Enviado',
                      style: const TextStyle(fontSize: 14, color: Colors.black54),
                    ),
                  ),
                  Center(
                    child: Text(
                      valor,
                      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Divider(height: 1, color: Colors.black12),
                  const SizedBox(height: 16),
                  _row('Descrição', transaction.title),
                  const SizedBox(height: 12),
                  _row('Data', transaction.date),
                  if (transaction.message != null && transaction.message!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _row('Mensagem', transaction.message!),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => Share.share(shareText),
              icon: const Icon(Icons.share),
              label: const Text('Compartilhar Comprovante'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87)),
        Expanded(child: Text(value, style: const TextStyle(fontSize: 14, color: Colors.black87))),
      ],
    );
  }
}
