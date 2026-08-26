import 'dart:io';

import 'package:flutter/material.dart';

import '../models/entry.dart';

class ViewEntryScreen extends StatelessWidget {
  final JournalEntry entry;

  const ViewEntryScreen({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(entry.name)),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: InteractiveViewer(
              child: Image.file(File(entry.imagePath)),
            ),
          ),
        ),
      ),
    );
  }
}
