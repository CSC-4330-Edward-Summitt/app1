import 'package:flutter/material.dart';

import '../models/account.dart';
import '../services/storage_service.dart';
import 'entries_screen.dart';

class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  final _storage = StorageService();
  List<Account> _accounts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadAccounts();
  }

  Future<void> _loadAccounts() async {
    final accounts = await _storage.getAccounts();
    setState(() {
      _accounts = accounts;
      _loading = false;
    });
  }

  Future<void> _createAccount() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create Account'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Account name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Create'),
          ),
        ],
      ),
    );

    if (name != null && name.isNotEmpty) {
      final account = await _storage.addAccount(name);
      setState(() {
        _accounts.add(account);
      });
    }
  }

  void _openAccount(Account account) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => EntriesScreen(account: account)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Picture Journal')),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : LayoutBuilder(
                builder: (context, constraints) {
                  return Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: constraints.maxWidth * 0.06,
                      vertical: constraints.maxHeight * 0.04,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Select an account',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        SizedBox(height: constraints.maxHeight * 0.03),
                        Expanded(
                          child: _accounts.isEmpty
                              ? const Center(
                                  child: Text('No accounts yet. Create one below.'),
                                )
                              : Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: Theme.of(context).colorScheme.outline,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: ListView.separated(
                                    padding: const EdgeInsets.all(8),
                                    itemCount: _accounts.length,
                                    separatorBuilder: (_, __) => const Divider(height: 1),
                                    itemBuilder: (context, index) {
                                      final account = _accounts[index];
                                      return ListTile(
                                        leading: const Icon(Icons.account_circle),
                                        title: Text(account.name),
                                        onTap: () => _openAccount(account),
                                      );
                                    },
                                  ),
                                ),
                        ),
                        SizedBox(height: constraints.maxHeight * 0.03),
                        SizedBox(
                          height: constraints.maxHeight * 0.07,
                          child: FilledButton.icon(
                            onPressed: _createAccount,
                            icon: const Icon(Icons.add),
                            label: const Text('Create Account'),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}
