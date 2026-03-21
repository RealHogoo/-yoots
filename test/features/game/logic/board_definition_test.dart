import 'package:flutter_test/flutter_test.dart';
import 'package:yoots/features/game/logic/board_definition.dart';

void main() {
    group('BoardDefinition.advance', () {
        test('홈에서 도/개/걸/윷/모는 1~5 노드로 이동한다', () {
            expect(
                BoardDefinition.advance(startNodeId: BoardDefinition.homeNodeId, steps: 1),
                1,
            );
            expect(
                BoardDefinition.advance(startNodeId: BoardDefinition.homeNodeId, steps: 2),
                2,
            );
            expect(
                BoardDefinition.advance(startNodeId: BoardDefinition.homeNodeId, steps: 3),
                3,
            );
            expect(
                BoardDefinition.advance(startNodeId: BoardDefinition.homeNodeId, steps: 4),
                4,
            );
            expect(
                BoardDefinition.advance(startNodeId: BoardDefinition.homeNodeId, steps: 5),
                5,
            );
        });

        test('코너 5에서 지름길 시작 시 20 방향으로 이동한다', () {
            final int target = BoardDefinition.advance(startNodeId: 5, steps: 1);
            expect(target, 20);
        });

        test('코너 10에서 지름길 시작 시 25 방향으로 이동한다', () {
            final int target = BoardDefinition.advance(startNodeId: 10, steps: 1);
            expect(target, 25);
        });

        test('코너 22에서 지름길 시작 시 31 방향으로 이동한다', () {
            final int target = BoardDefinition.advance(startNodeId: 22, steps: 1);
            expect(target, 31);
        });

        test('노드 15에서는 노드 16 방향으로 이동한다', () {
            final int target = BoardDefinition.advance(startNodeId: 15, steps: 1);
            expect(target, 16);
        });

        test('노드 22에서 개가 나오면 30으로 이동한다', () {
            final int target = BoardDefinition.advance(startNodeId: 22, steps: 2);
            expect(target, 30);
        });

        test('노드 22에서 걸이 나오면 0으로 이동한다', () {
            final int target = BoardDefinition.advance(startNodeId: 22, steps: 3);
            expect(target, 0);
        });

        test('코너를 지나가기만 하면 지름길로 들어가지 않는다', () {
            final int target = BoardDefinition.advance(
                startNodeId: 4,
                steps: 2,
            );

            expect(target, 6);
        });

        test('노드 10 전용 이동 매핑이 적용된다', () {
            expect(BoardDefinition.advance(startNodeId: 10, steps: 1), 25);
            expect(BoardDefinition.advance(startNodeId: 10, steps: 2), 26);
            expect(BoardDefinition.advance(startNodeId: 10, steps: 3), 22);
            expect(BoardDefinition.advance(startNodeId: 10, steps: 4), 31);
            expect(BoardDefinition.advance(startNodeId: 10, steps: 5), 30);
        });

        test('노드 31에서 개(2)면 노드 0으로 이동한다', () {
            expect(BoardDefinition.advance(startNodeId: 31, steps: 2), 0);
        });

        test('노드 31에서 도(1)면 노드 30으로 이동한다', () {
            expect(BoardDefinition.advance(startNodeId: 31, steps: 1), 30);
        });

        test('마지막 노드 이후에는 finish로 이동한다', () {
            final int target = BoardDefinition.advance(
                startNodeId: 19,
                steps: 1,
            );

            expect(target, 0);
        });
    });
}
