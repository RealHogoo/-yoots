import 'package:flutter_test/flutter_test.dart';
import 'package:yoots/app/app.dart';

void main() {
    testWidgets('홈 화면이 렌더링된다', (WidgetTester tester) async {
        await tester.pumpWidget(const YutnoriApp());

        expect(find.text('윷놀이'), findsWidgets);
        expect(find.text('게임 시작'), findsOneWidget);
    });
}
