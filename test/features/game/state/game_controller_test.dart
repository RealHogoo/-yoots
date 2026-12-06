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
    group('GameController rules', () {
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
