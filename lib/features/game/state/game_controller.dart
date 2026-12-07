import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/models/game_mode.dart';
import '../../../core/models/player_side.dart';
import '../../../core/models/yut_result.dart';
import '../logic/board_definition.dart';
import '../logic/yut_engine.dart';
import '../models/game_piece.dart';
import '../models/game_state.dart';

class GameController extends ChangeNotifier {
    GameController({
        required GameMode mode,
        YutEngine? yutEngine,
        GameState? initialState,
    }) : _yutEngine = yutEngine ?? YutEngine() {
        _state = initialState ?? _createInitialState(mode);
    }

    final YutEngine _yutEngine;
    late GameState _state;
    bool _isResolvingMove = false;
    bool _isDisposed = false;
    int _session = 0;
    Timer? _comTimer;

    bool get isResolvingMove => _isResolvingMove;

    @override
    void dispose() {
        _isDisposed = true;
        _session += 1;
        _comTimer?.cancel();
        super.dispose();
    }

    GameState get state => _state;

    bool get isCurrentTurnCom {
        return _state.mode == GameMode.userVsCom && _state.currentTurn == PlayerSide.player2;
    }

    String playerLabel(PlayerSide side) {
        if (_state.mode == GameMode.userVsCom && side == PlayerSide.player2) {
            return 'COM';
        }
        return side == PlayerSide.player1 ? '플레이어 1' : '플레이어 2';
    }

    void restart() {
        if (_isDisposed) {
            return;
        }
        _session += 1;
        _comTimer?.cancel();
        _comTimer = null;
        _isResolvingMove = false;
        _state = _createInitialState(_state.mode);
        notifyListeners();
    }

    void throwYut() {
        if (_isDisposed || _state.isGameOver || _state.hasPendingMove || _state.isComThinking || _isResolvingMove) {
            return;
        }

        final YutThrowOutcome outcome = _yutEngine.throwYut();
        final YutResult result = outcome.result;
        final int steps = result.steps;
        final List<String> movable = _buildMovablePieceIds(_state.currentTurn);

        _state = _state.copyWith(
            lastThrow: result,
            lastThrowSticks: outcome.sticks,
            pendingSteps: steps,
            movablePieceIds: movable,
            guideMessage: movable.isEmpty ? '이동할 말이 없습니다. 턴이 넘어갑니다.' : '이동할 말을 선택하세요.',
            logs: _appendLog(
                '${playerLabel(_state.currentTurn)}이(가) ${result.label} (${result.steps}칸)를 던졌습니다.',
            ),
        );
        notifyListeners();

        if (movable.isEmpty) {
            _finishTurn(extraTurn: false);
            return;
        }

        _runComTurnIfNeeded();
    }

    Future<void> movePiece(String pieceId) async {
        if (_isDisposed || _state.isGameOver || !_state.hasPendingMove || _state.isComThinking || _isResolvingMove) {
            return;
        }
        if (!_state.movablePieceIds.contains(pieceId)) {
            return;
        }

        final GamePiece? selected = _state.pieces.cast<GamePiece?>().firstWhere(
              (piece) => piece?.id == pieceId,
              orElse: () => null,
            );
        if (selected == null) {
            return;
        }

        final int steps = _state.pendingSteps!;
        final List<GamePiece> movingGroup = _movingGroup(selected);
        final List<String> movingIds = movingGroup.map((piece) => piece.id).toList();
        final List<int> path = BoardDefinition.advancePath(
            startNodeId: selected.nodeId,
            steps: steps,
        );

        final int session = _session;
        _isResolvingMove = true;
        List<GamePiece> animatedPieces = _state.pieces;
        for (final stepNode in path) {
            animatedPieces = animatedPieces.map((piece) {
                if (movingIds.contains(piece.id)) {
                    return piece.copyWith(
                        nodeId: stepNode,
                        isFinished: false,
                    );
                }
                return piece;
            }).toList();

            _state = _state.copyWith(
                pieces: animatedPieces,
                guideMessage: '${_pieceLabel(selected.id)} 이동 중...',
            );
            notifyListeners();
            await Future<void>.delayed(const Duration(milliseconds: 170));
            if (_isDisposed || session != _session) {
                return;
            }
        }

        final int targetNode = path.isEmpty ? selected.nodeId : path.last;
        final bool captured = animatedPieces.any(
            (piece) => _isCapturableTarget(
                piece: piece,
                movedBy: selected.owner,
                targetNode: targetNode,
            ),
        );

        final List<GamePiece> updated = animatedPieces.map((piece) {
            final bool isMoving = movingIds.contains(piece.id);
            if (isMoving) {
                return piece.copyWith(
                    nodeId: targetNode,
                    isFinished: targetNode == BoardDefinition.finishNodeId,
                );
            }

            if (_isCapturableTarget(
                piece: piece,
                movedBy: selected.owner,
                targetNode: targetNode,
            )) {
                return piece.copyWith(
                    nodeId: BoardDefinition.homeNodeId,
                    isFinished: false,
                );
            }

            return piece;
        }).toList();

        final List<String> logs = _appendLog(
            '${playerLabel(_state.currentTurn)} ${_pieceLabel(selected.id)} ${movingGroup.length}개 이동 ($steps칸)',
        );
        if (captured) {
            logs.insert(0, '${playerLabel(_state.currentTurn)}이(가) 상대 말을 잡았습니다.');
        }

        _state = _state.copyWith(
            pieces: updated,
            logs: logs,
            clearPendingSteps: true,
            movablePieceIds: const [],
            guideMessage: '턴을 정리하는 중...',
        );

        final PlayerSide? winner = _findWinner(updated);
        if (winner != null) {
            _state = _state.copyWith(
                winner: winner,
                guideMessage: '${playerLabel(winner)} 승리!',
                logs: _appendLog('${playerLabel(winner)} 승리!'),
            );
            _isResolvingMove = false;
            notifyListeners();
            return;
        }

        final bool extraTurn = (_state.lastThrow?.givesExtraTurn ?? false) || captured;
        _isResolvingMove = false;
        _finishTurn(extraTurn: extraTurn);
    }

    void _finishTurn({required bool extraTurn}) {
        final PlayerSide nextTurn = extraTurn ? _state.currentTurn : _toggleTurn(_state.currentTurn);
        final String message = extraTurn ? '추가 턴입니다. 윷을 던지세요.' : '턴이 넘어갔습니다. 윷을 던지세요.';
        final List<String> logs = extraTurn
            ? _appendLog('${playerLabel(_state.currentTurn)} 추가 턴')
            : _appendLog('${playerLabel(nextTurn)} 턴 시작');

        _state = _state.copyWith(
            currentTurn: nextTurn,
            guideMessage: message,
            logs: logs,
            clearPendingSteps: true,
            movablePieceIds: const [],
        );
        notifyListeners();
        _runComTurnIfNeeded();
    }

    void _runComTurnIfNeeded() {
        if (_isDisposed || !isCurrentTurnCom || _state.isGameOver ||
            _state.isComThinking || _isResolvingMove || _comTimer != null) {
            return;
        }

        final int session = _session;
        final bool shouldMove = _state.hasPendingMove;
        _state = _state.copyWith(
            isComThinking: true,
            guideMessage: shouldMove ? 'COM이 말을 고르는 중...' : 'COM이 생각 중...',
        );
        notifyListeners();
        if (_isDisposed || session != _session) {
            return;
        }

        _comTimer = Timer(Duration(milliseconds: shouldMove ? 500 : 600), () {
            _comTimer = null;
            if (_isDisposed || session != _session || _state.isGameOver || !isCurrentTurnCom) {
                return;
            }

            _state = _state.copyWith(isComThinking: false);
            if (shouldMove) {
                final String? pieceId = _chooseComPieceId();
                if (pieceId != null) {
                    unawaited(movePiece(pieceId));
                }
            } else {
                throwYut();
            }
        });
    }

    PlayerSide _toggleTurn(PlayerSide current) {
        return current == PlayerSide.player1 ? PlayerSide.player2 : PlayerSide.player1;
    }

    List<GamePiece> _piecesOf(PlayerSide side) {
        return _state.pieces.where((piece) => piece.owner == side).toList();
    }

    List<GamePiece> _movingGroup(GamePiece selected) {
        if (selected.nodeId == BoardDefinition.homeNodeId || selected.nodeId == BoardDefinition.finishNodeId) {
            return <GamePiece>[selected];
        }
        return _state.pieces
            .where((piece) =>
                piece.owner == selected.owner &&
                !piece.isFinished &&
                piece.nodeId == selected.nodeId)
            .toList();
    }

    PlayerSide? _findWinner(List<GamePiece> pieces) {
        final bool p1AllFinished = pieces
            .where((piece) => piece.owner == PlayerSide.player1)
            .every((piece) => piece.isFinished);
        if (p1AllFinished) {
            return PlayerSide.player1;
        }

        final bool p2AllFinished = pieces
            .where((piece) => piece.owner == PlayerSide.player2)
            .every((piece) => piece.isFinished);
        if (p2AllFinished) {
            return PlayerSide.player2;
        }

        return null;
    }

    bool _isCapturableTarget({
        required GamePiece piece,
        required PlayerSide movedBy,
        required int targetNode,
    }) {
        if (targetNode == BoardDefinition.homeNodeId || targetNode == BoardDefinition.finishNodeId) {
            return false;
        }
        if (piece.owner == movedBy || piece.isFinished) {
            return false;
        }
        return piece.nodeId == targetNode;
    }

    List<String> _appendLog(String message) {
        return <String>[message, ..._state.logs];
    }

    String? _chooseComPieceId() {
        if (_state.movablePieceIds.isEmpty || _state.pendingSteps == null) {
            return null;
        }

        final int steps = _state.pendingSteps!;
        final List<GamePiece> enemyPieces = _piecesOf(PlayerSide.player1);
        String? bestId;
        int bestScore = -1 << 30;

        for (final pieceId in _state.movablePieceIds) {
            final GamePiece? piece = _findPieceById(pieceId);
            if (piece == null) {
                continue;
            }
            final int target = BoardDefinition.advance(startNodeId: piece.nodeId, steps: steps);
            final int groupSize = _movingGroup(piece).length;

            int score = 0;
            if (target == BoardDefinition.finishNodeId) {
                score += 10000;
            }
            if (_canCaptureOnNode(enemyPieces: enemyPieces, targetNodeId: target)) {
                score += 5000;
            }
            score += BoardDefinition.progressScore(target) * 10;
            score -= BoardDefinition.progressScore(piece.nodeId);
            score += (groupSize - 1) * 50;

            if (score > bestScore) {
                bestScore = score;
                bestId = pieceId;
            }
        }

        return bestId ?? _state.movablePieceIds.first;
    }

    GamePiece? _findPieceById(String pieceId) {
        for (final piece in _state.pieces) {
            if (piece.id == pieceId) {
                return piece;
            }
        }
        return null;
    }

    bool _canCaptureOnNode({
        required List<GamePiece> enemyPieces,
        required int targetNodeId,
    }) {
        if (targetNodeId == BoardDefinition.homeNodeId || targetNodeId == BoardDefinition.finishNodeId) {
            return false;
        }
        return enemyPieces.any((piece) => !piece.isFinished && piece.nodeId == targetNodeId);
    }

    List<String> _buildMovablePieceIds(PlayerSide side) {
        final List<GamePiece> candidates = _state.pieces
            .where((piece) => piece.owner == side && !piece.isFinished)
            .toList();

        final List<String> movable = [];
        final Set<int> handledNodeIds = {};

        for (final piece in candidates) {
            if (piece.nodeId == BoardDefinition.homeNodeId) {
                movable.add(piece.id);
                continue;
            }
            if (handledNodeIds.add(piece.nodeId)) {
                movable.add(piece.id);
            }
        }
        return movable;
    }

    String _pieceLabel(String pieceId) {
        final List<String> parts = pieceId.split('_');
        if (parts.length < 2) {
            return pieceId;
        }
        return '말 ${parts[1]}';
    }

    GameState _createInitialState(GameMode mode) {
        final List<GamePiece> pieces = <GamePiece>[
            ...List<GamePiece>.generate(
                4,
                (index) => GamePiece(
                    id: 'p1_${index + 1}',
                    owner: PlayerSide.player1,
                    nodeId: BoardDefinition.homeNodeId,
                    isFinished: false,
                ),
            ),
            ...List<GamePiece>.generate(
                4,
                (index) => GamePiece(
                    id: 'p2_${index + 1}',
                    owner: PlayerSide.player2,
                    nodeId: BoardDefinition.homeNodeId,
                    isFinished: false,
                ),
            ),
        ];

        return GameState(
            mode: mode,
            currentTurn: PlayerSide.player1,
            pieces: pieces,
            logs: const ['게임 시작'],
            guideMessage: '윷을 던지세요.',
            lastThrowSticks: const [],
        );
    }
}
