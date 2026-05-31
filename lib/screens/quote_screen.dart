import 'dart:async';
import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import '../services/quote_service.dart';
import '../widgets/progress_bar.dart';

class QuoteScreen extends StatefulWidget {
  const QuoteScreen({super.key});

  @override
  State<QuoteScreen> createState() => _QuoteScreenState();
}

class _QuoteScreenState extends State<QuoteScreen> {
  final QuoteService _quoteService = QuoteService();
  Map<String, dynamic>? _currencies;
  bool _isLoading = true;
  String _errorMessage = '';
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _loadQuotes();
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) => _loadQuotes());
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadQuotes() async {
    if (!mounted) return;
    if (_currencies == null) setState(() => _isLoading = true);
    try {
      final data = await _quoteService.fetchQuotes();
      if (mounted) {
        setState(() {
          _currencies = data;
          _isLoading = false;
          _errorMessage = '';
        });
      }
    } catch (e) {
      if (mounted && _currencies == null) {
        setState(() {
          _errorMessage = 'Erro ao buscar cotações. Tente novamente.';
          _isLoading = false;
        });
      }
    }
  }

  void _openCalculator(String currencyName, double rate) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      transitionDuration: Duration.zero,
      pageBuilder: (ctx, _, __) => Dialog(
        backgroundColor: const Color(0xFF245EDC),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        insetPadding: const EdgeInsets.all(24),
        child: _CalculatorSheet(currencyName: currencyName, rate: rate),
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
      body: _isLoading
          ? const ProgressBar()
          : _errorMessage.isNotEmpty
              ? Center(
                  child: Text(_errorMessage, style: const TextStyle(color: Colors.white70)),
                )
              : _buildList(),
    );
  }

  Widget _buildList() {
    final items = <_QuoteItem>[];
    if (_currencies != null) {
      final usd = _currencies!['USD'];
      final eur = _currencies!['EUR'];
      final btc = _currencies!['BTC'];
      if (usd != null) items.add(_QuoteItem(name: 'Dólar (USD)', rate: (usd['buy'] as num?)?.toDouble() ?? 0.0, variation: (usd['variation'] as num?)?.toDouble() ?? 0.0));
      if (eur != null) items.add(_QuoteItem(name: 'Euro (EUR)', rate: (eur['buy'] as num?)?.toDouble() ?? 0.0, variation: (eur['variation'] as num?)?.toDouble() ?? 0.0));
      if (btc != null) items.add(_QuoteItem(name: 'Bitcoin (BTC)', rate: (btc['buy'] as num?)?.toDouble() ?? 0.0, variation: (btc['variation'] as num?)?.toDouble() ?? 0.0));
    }

    return ListView(
      padding: EdgeInsets.zero,
      children: items.map((item) => Column(
        children: [
          InkWell(
            onTap: () => _openCalculator(item.name, item.rate),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(
                            item.variation >= 0 ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                            color: Colors.white,
                            size: 18,
                          ),
                          Text(
                            '${item.variation >= 0 ? '+' : ''}${item.variation.toStringAsFixed(2)}%',
                            style: const TextStyle(fontSize: 12, color: Colors.white),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('R\$ ${item.rate.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)),
                      const Text('Toque para calcular', style: TextStyle(fontSize: 10, color: Colors.white54)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1, color: Colors.black),
        ],
      )).toList(),
    );
  }
}

class _QuoteItem {
  final String name;
  final double rate;
  final double variation;
  const _QuoteItem({required this.name, required this.rate, required this.variation});
}

class _CalculatorSheet extends StatefulWidget {
  final String currencyName;
  final double rate;
  const _CalculatorSheet({required this.currencyName, required this.rate});

  @override
  State<_CalculatorSheet> createState() => _CalculatorSheetState();
}

class _CalculatorSheetState extends State<_CalculatorSheet> {
  final TextEditingController _controller = TextEditingController();
  bool _brlToCurrency = true;
  double _result = 0.0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _calculate(String value) {
    final double? input = double.tryParse(value.replaceAll(',', '.'));
    setState(() => _result = input == null ? 0.0 : (_brlToCurrency ? input / widget.rate : input * widget.rate));
  }

  void _swap() {
    setState(() {
      _brlToCurrency = !_brlToCurrency;
      _controller.clear();
      _result = 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final String fromLabel = _brlToCurrency ? 'R\$ (Real)' : widget.currencyName;
    final String toLabel = _brlToCurrency ? widget.currencyName : 'R\$ (Real)';

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(widget.currencyName, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              IconButton(icon: const Icon(Icons.close, color: Colors.white70), onPressed: () => Navigator.pop(context)),
            ],
          ),
          Text('Cotação: R\$ ${widget.rate.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: Text(fromLabel, style: const TextStyle(color: Colors.white, fontSize: 14))),
              IconButton(icon: const Icon(Icons.swap_vert, color: Colors.white), onPressed: _swap),
              Expanded(child: Text(toLabel, style: const TextStyle(color: Colors.white, fontSize: 14), textAlign: TextAlign.right)),
            ],
          ),
          TextField(
            controller: _controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            autofocus: true,
            onChanged: _calculate,
            decoration: const InputDecoration(hintText: 'Digite o valor...', hintStyle: TextStyle(color: Colors.black45)),
          ),
          const SizedBox(height: 16),
          Text(
            _result.toStringAsFixed(_brlToCurrency ? 6 : 2),
            style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
