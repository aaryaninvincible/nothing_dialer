import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nothing_dialer/main.dart';
import 'package:nothing_dialer/core/utils/t9_search.dart';
import 'package:nothing_dialer/core/theme/nothing_colors.dart';
import 'package:nothing_dialer/data/models/call_log_model.dart';

void main() {
  group('T9 Search Unit Tests', () {
    test('Converts names to correct T9 digit sequence', () {
      expect(T9Search.nameToT9('Carl'), '2275');
      expect(T9Search.nameToT9('Nothing'), '6684464');
    });

    test('Matches contact names and phone numbers against digit query', () {
      expect(T9Search.matches('2275', 'Carl Pei', '+15550192831'), isTrue);
      expect(T9Search.matches('555', 'Carl Pei', '+15550192831'), isTrue);
      expect(T9Search.matches('9999', 'Carl Pei', '+15550192831'), isFalse);
    });
  });

  group('CallLogModel Tests', () {
    test('Serializes and deserializes CallLogModel correctly', () {
      final now = DateTime.now();
      final log = CallLogModel(
        id: 1,
        phoneNumber: '+15550192831',
        contactName: 'Carl Pei',
        type: CallLogType.incoming,
        timestamp: now,
        durationSeconds: 120,
        simSlot: 0,
      );

      final map = log.toMap();
      final recovered = CallLogModel.fromMap(map);

      expect(recovered.phoneNumber, '+15550192831');
      expect(recovered.contactName, 'Carl Pei');
      expect(recovered.type, CallLogType.incoming);
      expect(recovered.durationSeconds, 120);
    });
  });

  group('Theme & Colors Tests', () {
    test('AMOLED colors adhere strictly to pure black standards', () {
      expect(NothingColors.black.value, 0xFF000000);
      expect(NothingColors.darkBackground.value, 0xFF080808);
      expect(NothingColors.textPrimary.value, 0xFFFFFFFF);
      expect(NothingColors.nothingRed.value, 0xFFD71920);
    });
  });

  testWidgets('NothingDialerApp boots successfully with ProviderScope', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: NothingDialerApp(),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.byType(NothingDialerApp), findsOneWidget);
  });
}
