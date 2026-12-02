import 'package:flutter/material.dart';

Future<bool> salvarProgresso(
  BuildContext context,
  Future<void> Function() salvar,
) async {
  try {
    await salvar();
    return true;
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível salvar. Tente novamente.'),
        ),
      );
    }
    return false;
  }
}
