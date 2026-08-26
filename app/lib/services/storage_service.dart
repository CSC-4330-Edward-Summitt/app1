import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/account.dart';
import '../models/entry.dart';

/// Handles persistence of accounts and journal entries using
/// SharedPreferences for metadata and the filesystem for drawing images.
class StorageService {
  static const _accountsKey = 'accounts';

  Future<Directory> _drawingsDir() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final dir = Directory('${docsDir.path}/drawings');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<List<Account>> getAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_accountsKey) ?? [];
    return raw
        .map((s) => Account.fromJson(jsonDecode(s) as Map<String, dynamic>))
        .toList();
  }

  Future<Account> addAccount(String name) async {
    final prefs = await SharedPreferences.getInstance();
    final accounts = await getAccounts();
    final account = Account(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name,
    );
    accounts.add(account);
    await prefs.setStringList(
      _accountsKey,
      accounts.map((a) => jsonEncode(a.toJson())).toList(),
    );
    return account;
  }

  String _entriesKey(String accountId) => 'entries_$accountId';

  Future<List<JournalEntry>> getEntries(String accountId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_entriesKey(accountId)) ?? [];
    final entries = raw
        .map(
          (s) => JournalEntry.fromJson(jsonDecode(s) as Map<String, dynamic>),
        )
        .toList();
    entries.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return entries;
  }

  Future<JournalEntry> addEntry({
    required String accountId,
    required String name,
    required Uint8List pngBytes,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final dir = await _drawingsDir();
    final file = File('${dir.path}/$id.png');
    await file.writeAsBytes(pngBytes);

    final entry = JournalEntry(
      id: id,
      accountId: accountId,
      name: name,
      timestamp: DateTime.now(),
      imagePath: file.path,
    );

    final entries = await getEntries(accountId);
    entries.add(entry);
    await prefs.setStringList(
      _entriesKey(accountId),
      entries.map((e) => jsonEncode(e.toJson())).toList(),
    );
    return entry;
  }
}
