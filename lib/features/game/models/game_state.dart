import '../../../core/models/game_mode.dart';
import '../../../core/models/player_side.dart';
import '../../../core/models/yut_result.dart';
import 'game_piece.dart';

class GameState {
    const GameState({
        required this.mode,
        required this.currentTurn,
        required this.pieces,
        required this.logs,
        required this.guideMessage,
        this.lastThrow,
        this.pendingSteps,
        this.movablePieceIds = const [],
        this.lastThrowSticks = const [],
        this.winner,
        this.isComThinking = false,
    });

    final GameMode mode;
    final PlayerSide currentTurn;
    final List<GamePiece> pieces;
    final List<String> logs;
    final String guideMessage;
    final YutResult? lastThrow;
    final int? pendingSteps;
    final List<String> movablePieceIds;
    final List<bool> lastThrowSticks;
    final PlayerSide? winner;
    final bool isComThinking;

    bool get isGameOver => winner != null;
    bool get hasPendingMove => pendingSteps != null;

    GameState copyWith({
        GameMode? mode,
        PlayerSide? currentTurn,
        List<GamePiece>? pieces,
        List<String>? logs,
        String? guideMessage,
        YutResult? lastThrow,
        bool clearLastThrow = false,
        int? pendingSteps,
        bool clearPendingSteps = false,
        List<String>? movablePieceIds,
        List<bool>? lastThrowSticks,
        bool clearLastThrowSticks = false,
        PlayerSide? winner,
        bool clearWinner = false,
        bool? isComThinking,
    }) {
        return GameState(
            mode: mode ?? this.mode,
            currentTurn: currentTurn ?? this.currentTurn,
            pieces: pieces ?? this.pieces,
            logs: logs ?? this.logs,
            guideMessage: guideMessage ?? this.guideMessage,
            lastThrow: clearLastThrow ? null : (lastThrow ?? this.lastThrow),
            pendingSteps: clearPendingSteps ? null : (pendingSteps ?? this.pendingSteps),
            movablePieceIds: movablePieceIds ?? this.movablePieceIds,
            lastThrowSticks: clearLastThrowSticks ? const [] : (lastThrowSticks ?? this.lastThrowSticks),
            winner: clearWinner ? null : (winner ?? this.winner),
            isComThinking: isComThinking ?? this.isComThinking,
        );
    }
}
