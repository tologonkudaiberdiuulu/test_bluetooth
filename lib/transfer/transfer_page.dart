import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'user_profile.dart';

/// Transfer screen, pre-filled with the recipient's discovered profile.
class TransferPage extends StatefulWidget {
  const TransferPage({super.key, required this.recipient});

  final UserProfile recipient;

  @override
  State<TransferPage> createState() => _TransferPageState();
}

class _TransferPageState extends State<TransferPage> {
  late Account _account = widget.recipient.accounts.first;
  final _amount = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = _amount.text.trim();
    if (amount.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите сумму')),
      );
      return;
    }
    // Mocked transfer.
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Перевод отправлен'),
        content: Text(
          '$amount ${_account.currency} → ${widget.recipient.username}\n'
          'Счёт: ${_account.number}',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Готово'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.recipient;
    return Scaffold(
      appBar: AppBar(title: const Text('Перевод')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: const Color(0xFF12B76A),
                child: Text(r.username.isNotEmpty ? r.username[0] : '?',
                    style: const TextStyle(color: Colors.white)),
              ),
              title: Text(r.username,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text('Получатель'),
            ),
          ),
          const SizedBox(height: 16),
          Text('Счёт получателя',
              style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          DropdownButtonFormField<Account>(
            initialValue: _account,
            decoration: const InputDecoration(border: OutlineInputBorder()),
            items: [
              for (final a in r.accounts)
                DropdownMenuItem(
                  value: a,
                  child: Text('${a.number}  ·  ${a.currency}'),
                ),
            ],
            onChanged: (a) => setState(() => _account = a ?? _account),
          ),
          const SizedBox(height: 16),
          Text('Сумма', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          TextField(
            controller: _amount,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              suffixText: _account.currency,
              hintText: '0.00',
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: const Color(0xFF12B76A),
            ),
            onPressed: _submit,
            child: const Text('Перевести', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }
}
