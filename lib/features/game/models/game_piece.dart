import '../../../core/models/player_side.dart';

class GamePiece {
    const GamePiece({
        required this.id,
        required this.owner,
        required this.nodeId,
        required this.isFinished,
    });

    final String id;
    final PlayerSide owner;
    final int nodeId;
    final bool isFinished;

    GamePiece copyWith({
        String? id,
        PlayerSide? owner,
        int? nodeId,
        bool? isFinished,
    }) {
        return GamePiece(
            id: id ?? this.id,
            owner: owner ?? this.owner,
            nodeId: nodeId ?? this.nodeId,
            isFinished: isFinished ?? this.isFinished,
        );
    }
}

