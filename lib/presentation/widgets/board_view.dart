import 'package:flutter/material.dart';

import '../../core/models/player_side.dart';
import '../../features/game/logic/board_definition.dart';
import '../../features/game/models/game_piece.dart';

class BoardView extends StatelessWidget {
    const BoardView({
        super.key,
        required this.pieces,
    });

    final List<GamePiece> pieces;

    @override
    Widget build(BuildContext context) {
        final List<GamePiece> p1Home = _piecesBy(owner: PlayerSide.player1, nodeId: BoardDefinition.homeNodeId);
        final List<GamePiece> p2Home = _piecesBy(owner: PlayerSide.player2, nodeId: BoardDefinition.homeNodeId);
        final List<GamePiece> p1Goal = _piecesBy(owner: PlayerSide.player1, nodeId: BoardDefinition.finishNodeId);
        final List<GamePiece> p2Goal = _piecesBy(owner: PlayerSide.player2, nodeId: BoardDefinition.finishNodeId);

        return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
                AspectRatio(
                    aspectRatio: 1,
                    child: LayoutBuilder(
                        builder: (context, constraints) {
                            final double size = constraints.maxWidth;
                            final Map<int, List<GamePiece>> grouped = _groupByNode(pieces);

                            return Container(
                                decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.surfaceContainerLow,
                                    borderRadius: BorderRadius.circular(12),
                                ),
                                child: Stack(
                                    children: [
                                        ...BoardDefinition.nodes.map((node) {
                                            final Offset point = Offset(node.x * size, node.y * size);
                                            return Positioned(
                                                left: point.dx - 10,
                                                top: point.dy - 10,
                                                child: _NodeDot(id: node.id),
                                            );
                                        }),
                                        ...grouped.entries
                                            .where((entry) =>
                                                entry.key != BoardDefinition.homeNodeId &&
                                                entry.key != BoardDefinition.finishNodeId)
                                            .expand((entry) {
                                                return _buildPiecesOnNode(
                                                    nodeId: entry.key,
                                                    piecesOnNode: entry.value,
                                                    size: size,
                                                );
                                            }),
                                    ],
                                ),
                            );
                        },
                    ),
                ),
                const SizedBox(height: 6),
                Row(
                    children: [
                        Expanded(
                            child: _ReservePanel(
                                title: 'P1 HOME',
                                color: Colors.red.shade700,
                                pieces: p1Home,
                            ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                            child: _ReservePanel(
                                title: 'GOAL',
                                color: Colors.green.shade700,
                                pieces: [...p1Goal, ...p2Goal],
                            ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                            child: _ReservePanel(
                                title: 'P2 HOME',
                                color: Colors.blue.shade700,
                                pieces: p2Home,
                            ),
                        ),
                    ],
                ),
            ],
        );
    }

    List<Widget> _buildPiecesOnNode({
        required int nodeId,
        required List<GamePiece> piecesOnNode,
        required double size,
    }) {
        final List<Widget> widgets = [];

        for (int i = 0; i < piecesOnNode.length; i++) {
            final GamePiece piece = piecesOnNode[i];
            final Offset base = _pieceBasePosition(piece: piece, size: size, nodeId: nodeId);
            widgets.add(
                Positioned(
                    left: base.dx + (i % 2) * 14 - 8,
                    top: base.dy + (i ~/ 2) * 14 - 8,
                    child: _PieceDot(piece: piece),
                ),
            );
        }

        return widgets;
    }

    Offset _pieceBasePosition({
        required GamePiece piece,
        required double size,
        required int nodeId,
    }) {
        final node = BoardDefinition.getNode(nodeId);
        if (node == null) {
            return Offset(size * 0.50, size * 0.50);
        }
        return Offset(node.x * size, node.y * size);
    }

    Map<int, List<GamePiece>> _groupByNode(List<GamePiece> items) {
        final Map<int, List<GamePiece>> grouped = {};
        for (final piece in items) {
            grouped.putIfAbsent(piece.nodeId, () => []);
            grouped[piece.nodeId]!.add(piece);
        }
        return grouped;
    }

    List<GamePiece> _piecesBy({
        required PlayerSide owner,
        required int nodeId,
    }) {
        return pieces.where((piece) => piece.owner == owner && piece.nodeId == nodeId).toList();
    }
}

class _NodeDot extends StatelessWidget {
    const _NodeDot({required this.id});

    final int id;

    @override
    Widget build(BuildContext context) {
        return Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: Colors.black26),
            ),
            alignment: Alignment.center,
            child: Text(
                '$id',
                style: const TextStyle(fontSize: 8),
            ),
        );
    }
}

class _PieceDot extends StatelessWidget {
    const _PieceDot({required this.piece});

    final GamePiece piece;

    @override
    Widget build(BuildContext context) {
        final Color color = piece.owner == PlayerSide.player1 ? Colors.red : Colors.blue;
        final String number = _pieceNumber(piece.id);
        return Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
            ),
            alignment: Alignment.center,
            child: Text(
                number,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    height: 1,
                ),
            ),
        );
    }

    String _pieceNumber(String pieceId) {
        final List<String> parts = pieceId.split('_');
        if (parts.length == 2) {
            return parts[1];
        }
        return '?';
    }
}

class _ReservePanel extends StatelessWidget {
    const _ReservePanel({
        required this.title,
        required this.color,
        required this.pieces,
    });

    final String title;
    final Color color;
    final List<GamePiece> pieces;

    @override
    Widget build(BuildContext context) {
        return Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: color.withOpacity(0.6)),
            ),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                    Text(
                        title,
                        style: TextStyle(
                            color: color,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                        ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                        spacing: 3,
                        runSpacing: 3,
                        children: pieces
                            .map((piece) => _ReservePieceChip(
                                  color: piece.owner == PlayerSide.player1 ? Colors.red : Colors.blue,
                                  label: _pieceNumber(piece.id),
                              ))
                            .toList(),
                    ),
                ],
            ),
        );
    }

    String _pieceNumber(String pieceId) {
        final List<String> parts = pieceId.split('_');
        if (parts.length == 2) {
            return parts[1];
        }
        return '?';
    }
}

class _ReservePieceChip extends StatelessWidget {
    const _ReservePieceChip({
        required this.color,
        required this.label,
    });

    final Color color;
    final String label;

    @override
    Widget build(BuildContext context) {
        return Container(
            width: 14,
            height: 14,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
            ),
            child: Text(
                label,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 7,
                    fontWeight: FontWeight.bold,
                    height: 1,
                ),
            ),
        );
    }
}
