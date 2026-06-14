import 'package:flutter/material.dart';

class PageShell extends StatelessWidget {
  const PageShell({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth < 760 ? constraints.maxWidth : 760.0;
          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: child,
              ),
            ),
          );
        },
      ),
    );
  }
}

class AppButtonRow extends StatelessWidget {
  const AppButtonRow({super.key, this.onBack, required this.onNext, required this.nextText});

  final VoidCallback? onBack;
  final VoidCallback onNext;
  final String nextText;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      alignment: WrapAlignment.end,
      children: [
        if (onBack != null) OutlinedButton(onPressed: onBack, child: const Text('Voltar')),
        FilledButton(onPressed: onNext, child: Text(nextText)),
      ],
    );
  }
}
