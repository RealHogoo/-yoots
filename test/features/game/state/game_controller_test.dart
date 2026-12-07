import 'package:flutter_test/flutter_test.dart';
import 'package:yoots/core/models/game_mode.dart';
import 'package:yoots/core/models/player_side.dart';
import 'package:yoots/core/models/yut_result.dart';
import 'package:yoots/features/game/logic/board_definition.dart';
import 'package:yoots/features/game/logic/yut_engine.dart';
import 'package:yoots/features/game/models/game_piece.dart';
import 'package:yoots/features/game/models/game_state.dart';
import 'package:yoots/features/game/state/game_controller.dart';

void main() {
    group('GameController lifecycle', () {
        testWidgets('COM은 던진 뒤 말을 이동하고 턴을 넘긴다', (tester) async {
            final controller = GameController(
                mode: GameMode.userVsCom,
                yutEngine: _FixedYutEngine([YutResult.gae, YutResult.do1]),
            );
            addTearDown(controller.dispose);
            controller.throwYut();
            final move = controller.movePiece('p1_1');
            await tester.pump(const Duration(milliseconds: 170));
            await tester.pump(const Duration(milliseconds: 170));
            await move;
            await tester.pump(const Duration(milliseconds: 600));
            await tester.pump(const Duration(milliseconds: 500));
            await tester.pump(const Duration(milliseconds: 170));
            expect(_piece(controller, 'p2_1').nodeId, 1);
            expect(controller.state.currentTurn, PlayerSide.player1);
            expect(controller.state.isComThinking, isFalse);
        });

        testWidgets('COM이 잡기로 얻은 추가 턴도 자동으로 진행한다', (tester) async {
            final controller = GameController(
                mode: GameMode.userVsCom,
                yutEngine: _FixedYutEngine([YutResult.do1]),
            );
            addTearDown(controller.dispose);
            controller.throwYut();
            final move = controller.movePiece('p1_1');
            await tester.pump(const Duration(milliseconds: 170));
            await move;
            for (int turn = 0; turn < 2; turn++) {
                await tester.pump(const Duration(milliseconds: 600));
                await tester.pump(const Duration(milliseconds: 500));
                await tester.pump(const Duration(milliseconds: 170));
            }
            expect(_piece(controller, 'p1_1').nodeId, BoardDefinition.homeNodeId);
            expect(_piece(controller, 'p2_1').nodeId, 2);
            expect(controller.state.currentTurn, PlayerSide.player1);
        });

        testWidgets('COM 대기 중 새 게임은 예약된 던지기를 취소한다', (tester) async {
            final controller = GameController(
                mode: GameMode.userVsCom,
                yutEngine: _FixedYutEngine([YutResult.do1]),
            );
            addTearDown(controller.dispose);
            controller.throwYut();
            final move = controller.movePiece('p1_1');
            await tester.pump(const Duration(milliseconds: 170));
            await move;
            controller.restart();
            final state = controller.state;
            await tester.pump(const Duration(seconds: 2));
            expect(identical(controller.state, state), isTrue);
            expect(controller.isResolvingMove, isFalse);
        });

        testWidgets('이동 중 새 게임은 이전 이동을 무효화한다', (tester) async {
            final controller = GameController(
                mode: GameMode.userVsUser,
                yutEngine: _FixedYutEngine([YutResult.yut, YutResult.do1]),
            );
            addTearDown(controller.dispose);
            controller.throwYut();
            final oldMove = controller.movePiece('p1_1');
            controller.restart();
            controller.throwYut();
            final newMove = controller.movePiece('p1_2');
            await tester.pump(const Duration(milliseconds: 170));
            await tester.pump(const Duration(seconds: 1));
            await oldMove;
            await newMove;
            expect(_piece(controller, 'p1_1').nodeId, BoardDefinition.homeNodeId);
            expect(_piece(controller, 'p1_2').nodeId, 1);
            expect(controller.state.currentTurn, PlayerSide.player2);
        });

        testWidgets('화면 종료 후 대기 중인 COM 처리가 실행되지 않는다', (tester) async {
            final controller = GameController(
                mode: GameMode.userVsCom,
                yutEngine: _FixedYutEngine([YutResult.do1]),
            );
            controller.throwYut();
            final move = controller.movePiece('p1_1');
            await tester.pump(const Duration(milliseconds: 170));
            await move;
            final state = controller.state;
            controller.dispose();
            await tester.pump(const Duration(seconds: 2));
            expect(identical(controller.state, state), isTrue);
        });

        testWidgets('화면 종료 후 이동 애니메이션이 상태를 변경하지 않는다', (tester) async {
            final controller = GameController(
                mode: GameMode.userVsUser,
                yutEngine: _FixedYutEngine([YutResult.yut]),
            );
            controller.throwYut();
            final move = controller.movePiece('p1_1');
            final state = controller.state;
            controller.dispose();
            for (int i = 0; i < 5; i++) {
                await tester.pump(const Duration(milliseconds: 170));
            }
            await move;
            expect(identical(controller.state, state), isTrue);
        });
    });

    group('GameController rules', () {
        test('마지막 말은 0번에 머문 뒤 한 번 더 이동해야 승리한다', () async {
            final controller = GameController(
                mode: GameMode.userVsUser,
                yutEngine: _FixedYutEngine([YutResult.do1]),
                initialState: _baseState(pieces: [
                    const GamePiece(id: 'p1_1', owner: PlayerSide.player1, nodeId: 30, isFinished: false),
                    for (int i = 2; i <= 4; i++)
                        GamePiece(id: 'p1_$i', owner: PlayerSide.player1,
                            nodeId: BoardDefinition.finishNodeId, isFinished: true),
                    for (int i = 1; i <= 4; i++)
                        GamePiece(id: 'p2_$i', owner: PlayerSide.player2,
                            nodeId: BoardDefinition.homeNodeId, isFinished: false),
                ]),
            );
            addTearDown(controller.dispose);
            controller.throwYut();
            await controller.movePiece('p1_1');
            expect(_piece(controller, 'p1_1').nodeId, 0);
            expect(_piece(controller, 'p1_1').isFinished, isFalse);
            expect(controller.state.winner, isNull);
            expect(controller.state.currentTurn, PlayerSide.player2);

            controller.throwYut();
            await controller.movePiece('p2_1');
            controller.throwYut();
            expect(controller.state.movablePieceIds, contains('p1_1'));
            await controller.movePiece('p1_1');
            expect(_piece(controller, 'p1_1').isFinished, isTrue);
            expect(controller.state.winner, PlayerSide.player1);
        });

        test('업기: 같은 칸의 같은 팀 말이 함께 이동한다', () async {
            final controller = GameController(
                mode: GameMode.userVsUser,
                yutEngine: _FixedYutEngine([YutResult.do1]),
                initialState: _baseState(
                    pieces: [
                        const GamePiece(id: 'p1_1', owner: PlayerSide.player1, nodeId: 3, isFinished: false),
                        const GamePiece(id: 'p1_2', owner: PlayerSide.player1, nodeId: 3, isFinished: false),
                        const GamePiece(
                            id: 'p1_3',
                            owner: PlayerSide.player1,
                            nodeId: BoardDefinition.homeNodeId,
                            isFinished: false,
                        ),
                        const GamePiece(
                            id: 'p1_4',
                            owner: PlayerSide.player1,
                            nodeId: BoardDefinition.homeNodeId,
                            isFinished: false,
                        ),
                        const GamePiece(
                            id: 'p2_1',
                            owner: PlayerSide.player2,
                            nodeId: BoardDefinition.homeNodeId,
                            isFinished: false,
                        ),
                        const GamePiece(
                            id: 'p2_2',
                            owner: PlayerSide.player2,
                            nodeId: BoardDefinition.homeNodeId,
                            isFinished: false,
                        ),
                        const GamePiece(
                            id: 'p2_3',
                            owner: PlayerSide.player2,
                            nodeId: BoardDefinition.homeNodeId,
                            isFinished: false,
                        ),
                        const GamePiece(
                            id: 'p2_4',
                            owner: PlayerSide.player2,
                            nodeId: BoardDefinition.homeNodeId,
                            isFinished: false,
                        ),
                    ],
                ),
            );

            controller.throwYut();
            await controller.movePiece('p1_1');

            expect(_piece(controller, 'p1_1').nodeId, 4);
            expect(_piece(controller, 'p1_2').nodeId, 4);
        });

        test('잡기: 상대 말을 잡으면 추가 턴을 얻는다', () async {
            final controller = GameController(
                mode: GameMode.userVsUser,
                yutEngine: _FixedYutEngine([YutResult.do1]),
                initialState: _baseState(
                    pieces: [
                        const GamePiece(id: 'p1_1', owner: PlayerSide.player1, nodeId: 1, isFinished: false),
                        const GamePiece(
                            id: 'p1_2',
                            owner: PlayerSide.player1,
                            nodeId: BoardDefinition.homeNodeId,
                            isFinished: false,
                        ),
                        const GamePiece(
                            id: 'p1_3',
                            owner: PlayerSide.player1,
                            nodeId: BoardDefinition.homeNodeId,
                            isFinished: false,
                        ),
                        const GamePiece(
                            id: 'p1_4',
                            owner: PlayerSide.player1,
                            nodeId: BoardDefinition.homeNodeId,
                            isFinished: false,
                        ),
                        const GamePiece(id: 'p2_1', owner: PlayerSide.player2, nodeId: 2, isFinished: false),
                        const GamePiece(
                            id: 'p2_2',
                            owner: PlayerSide.player2,
                            nodeId: BoardDefinition.homeNodeId,
                            isFinished: false,
                        ),
                        const GamePiece(
                            id: 'p2_3',
                            owner: PlayerSide.player2,
                            nodeId: BoardDefinition.homeNodeId,
                            isFinished: false,
                        ),
                        const GamePiece(
                            id: 'p2_4',
                            owner: PlayerSide.player2,
                            nodeId: BoardDefinition.homeNodeId,
                            isFinished: false,
                        ),
                    ],
                ),
            );

            controller.throwYut();
            await controller.movePiece('p1_1');

            expect(_piece(controller, 'p2_1').nodeId, BoardDefinition.homeNodeId);
            expect(controller.state.currentTurn, PlayerSide.player1);
        });

        test('윷/모: 이동 후 추가 턴을 얻는다', () async {
            final controller = GameController(
                mode: GameMode.userVsUser,
                yutEngine: _FixedYutEngine([YutResult.yut]),
            );

            controller.throwYut();
            final String selected = controller.state.movablePieceIds.first;
            await controller.movePiece(selected);

            expect(controller.state.currentTurn, PlayerSide.player1);
        });
    });
}

GameState _baseState({
    required List<GamePiece> pieces,
}) {
    return GameState(
        mode: GameMode.userVsUser,
        currentTurn: PlayerSide.player1,
        pieces: pieces,
        logs: const ['test'],
        guideMessage: 'test',
    );
}

GamePiece _piece(GameController controller, String id) {
    return controller.state.pieces.firstWhere((piece) => piece.id == id);
}

class _FixedYutEngine extends YutEngine {
    _FixedYutEngine(this.results);

    final List<YutResult> results;
    int _index = 0;

    @override
    YutThrowOutcome throwYut() {
        final YutResult result = results[_index % results.length];
        _index += 1;
        return YutThrowOutcome(
            sticks: _sticksFor(result),
            result: result,
        );
    }

    List<bool> _sticksFor(YutResult result) {
        switch (result) {
            case YutResult.do1:
                return const [true, true, true, false];
            case YutResult.gae:
                return const [true, true, false, false];
            case YutResult.geol:
                return const [true, false, false, false];
            case YutResult.yut:
                return const [false, false, false, false];
            case YutResult.mo:
                return const [true, true, true, true];
        }
    }
}
