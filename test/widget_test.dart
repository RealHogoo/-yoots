import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yoots/core/models/game_mode.dart';
import 'package:yoots/presentation/screens/game_screen.dart';
import 'package:yoots/app/app.dart';

void main() {
    for (final size in [const Size(320, 640), const Size(1000, 400), const Size(1200, 800)]) {
        testWidgets('게임 화면은 ${size.width} × ${size.height}에서 조작 가능하다', (tester) async {
            await tester.binding.setSurfaceSize(size);
            addTearDown(() => tester.binding.setSurfaceSize(null));
            await tester.pumpWidget(const MaterialApp(
                home: GameScreen(mode: GameMode.userVsUser),
            ));
            expect(tester.takeException(), isNull);
            final turnText = tester.widget<Text>(find.text('현재 턴: 플레이어 1 · 빨강'));
            expect(turnText.style?.color, Colors.red.shade900);
            expect(tester.widget<Card>(find.byType(Card).first).color, Colors.red.shade50);
            await tester.ensureVisible(find.text('윷 던지기'));
            await tester.tap(find.text('윷 던지기'));
            await tester.pumpAndSettle();
            expect(find.text('말 1 이동'), findsOneWidget);
            expect(tester.takeException(), isNull);
        });
    }

    testWidgets('홈 화면이 렌더링된다', (WidgetTester tester) async {
        await tester.pumpWidget(const YutnoriApp());

        expect(find.text('윷놀이'), findsWidgets);
        expect(find.text('게임 시작'), findsOneWidget);
    });
}
