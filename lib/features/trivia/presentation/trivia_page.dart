import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';

/// Lugar reservado para la trivia "¿Quien es este Pokemon?" (Fase 6).
class TriviaPage extends StatelessWidget {
  const TriviaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.triviaTitle)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            context.l10n.triviaComingSoon,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
