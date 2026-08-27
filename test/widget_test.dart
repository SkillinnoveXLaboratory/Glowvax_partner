import 'package:flutter_test/flutter_test.dart';
import 'package:glowvax_partner/app.dart';
import 'package:glowvax_partner/core/storage/token_storage.dart';
import 'package:glowvax_partner/presentation/providers/theme_provider.dart';

void main() {
  testWidgets('Partner app loads', (tester) async {
    final tokenStorage = TokenStorage();
    final themeProvider = ThemeProvider();
    await tester.pumpWidget(GlowvaxPartnerApp(
      tokenStorage: tokenStorage,
      themeProvider: themeProvider,
    ));
    await tester.pump();
    expect(find.byType(GlowvaxPartnerApp), findsOneWidget);
  });
}
