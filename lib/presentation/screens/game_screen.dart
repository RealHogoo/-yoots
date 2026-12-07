import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/models/game_mode.dart';
import '../../core/models/player_side.dart';
import '../../features/game/state/game_controller.dart';
import 'home_screen.dart';
import 'result_screen.dart';
import '../widgets/board_view.dart';
import '../widgets/yut_sticks_view.dart';

class GameScreen extends StatefulWidget {
    const GameScreen({super.key, required this.mode});

    final GameMode mode;

    @override
    State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
    late final GameController _controller;
    bool _resultPushed = false;
    List<bool> _lastThrowSticksRef = const [];
    int _throwTick = 0;

    @override
    void initState() {
        super.initState();
        _controller = GameController(mode: widget.mode);
        _controller.addListener(_handleControllerChanges);
    }

    @override
    void dispose() {
        _controller.removeListener(_handleControllerChanges);
        _controller.dispose();
        super.dispose();
    }

    void _handleControllerChanges() {
        final List<bool> sticks = _controller.state.lastThrowSticks;
        if (sticks.isNotEmpty && !identical(sticks, _lastThrowSticksRef) && mounted) {
            _lastThrowSticksRef = sticks;
            setState(() {
                _throwTick += 1;
            });
        }

        final winner = _controller.state.winner;
        if (winner == null || _resultPushed || !mounted) {
            return;
        }

        _resultPushed = true;
        final String winnerLabel = _controller.playerLabel(winner);
        WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) {
                return;
            }
            Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                    builder: (_) => ResultScreen(
                        winnerLabel: winnerLabel,
                        onRestart: (resultContext) {
                            Navigator.of(resultContext).pushReplacement(
                                MaterialPageRoute(
                                    builder: (_) => GameScreen(mode: widget.mode),
                                ),
                            );
                        },
                        onGoHome: (resultContext) {
                            Navigator.of(resultContext).pushAndRemoveUntil(
                                MaterialPageRoute(builder: (_) => const HomeScreen()),
                                (route) => false,
                            );
                        },
                    ),
                ),
            );
        });
    }

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(
                title: Text('게임 (${widget.mode.label})'),
                actions: [
                    TextButton(
                        onPressed: _showLogsDialog,
                        child: const Text('로그보기'),
                    ),
                    TextButton(
                        onPressed: _controller.restart,
                        child: const Text('새 게임'),
                    ),
                ],
            ),
            body: SafeArea(
                child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: ListenableBuilder(
                        listenable: _controller,
                        builder: (context, _) {
                            final state = _controller.state;
                            return LayoutBuilder(
                                builder: (context, constraints) {
                                    final bool isWide = constraints.maxWidth >= 920 && constraints.maxHeight >= 600;

                                    if (!isWide) {
                                        final double boardSize = math.min(constraints.maxWidth, 420);
                                        return SingleChildScrollView(
                                            child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                                children: [
                                                    _buildTopInfoCard(context),
                                                    const SizedBox(height: 12),
                                                    Center(
                                                        child: SizedBox(
                                                            width: boardSize,
                                                            child: BoardView(pieces: state.pieces),
                                                        ),
                                                    ),
                                                    const SizedBox(height: 12),
                                                    _buildYutThrowArea(),
                                                    const SizedBox(height: 12),
                                                    _buildBottomActions(context),
                                                ],
                                            ),
                                        );
                                    }

                                    final double leftWidth = constraints.maxWidth * 0.63;

                                    return Column(
                                        children: [
                                            Expanded(
                                                child: LayoutBuilder(
                                                    builder: (context, rowConstraints) {
                                                        const double reservePanelEstimate = 96;
                                                        final double maxBoardByHeight = math.max(
                                                            220,
                                                            rowConstraints.maxHeight - reservePanelEstimate,
                                                        );
                                                        final double boardSize = math.min(
                                                            math.min(leftWidth, 560),
                                                            maxBoardByHeight,
                                                        );

                                                        return Row(
                                                            crossAxisAlignment: CrossAxisAlignment.stretch,
                                                            children: [
                                                                SizedBox(
                                                                    width: leftWidth,
                                                                    child: Align(
                                                                        alignment: Alignment.topCenter,
                                                                        child: SizedBox(
                                                                            width: boardSize,
                                                                            child: BoardView(pieces: state.pieces),
                                                                        ),
                                                                    ),
                                                                ),
                                                                const SizedBox(width: 16),
                                                                Expanded(
                                                                    child: Column(
                                                                        crossAxisAlignment:
                                                                            CrossAxisAlignment.stretch,
                                                                        children: [
                                                                            _buildTopInfoCard(context),
                                                                            const SizedBox(height: 12),
                                                                            Expanded(
                                                                                child: _buildYutThrowArea(),
                                                                            ),
                                                                            const SizedBox(height: 12),
                                                                            _buildBottomActions(context),
                                                                        ],
                                                                    ),
                                                                ),
                                                            ],
                                                        );
                                                    },
                                                ),
                                            ),
                                        ],
                                    );
                                },
                            );
                        },
                    ),
                ),
            ),
        );
    }

    Widget _buildTopInfoCard(BuildContext context) {
        final state = _controller.state;
        final String turnLabel = _controller.playerLabel(state.currentTurn);
        final String throwLabel = state.lastThrow?.label ?? '-';
        final String winnerLabel = state.winner == null ? '-' : _controller.playerLabel(state.winner!);

        final MaterialColor turnColor = state.currentTurn == PlayerSide.player1 ? Colors.red : Colors.blue;
        return Card(
            color: turnColor.shade50,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: turnColor.shade700, width: 2),
            ),
            child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                        Text(
                            '현재 턴: $turnLabel · ${state.currentTurn == PlayerSide.player1 ? '빨강' : '파랑'}',
                            style: TextStyle(color: turnColor.shade900, fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                        const SizedBox(height: 4),
                        Text('던진 결과: $throwLabel'),
                        const SizedBox(height: 4),
                        Text(state.guideMessage, style: Theme.of(context).textTheme.bodyMedium),
                        const SizedBox(height: 4),
                        Text('승자: $winnerLabel'),
                    ],
                ),
            ),
        );
    }

    Widget _buildBottomActions(BuildContext context) {
        final state = _controller.state;
        final bool throwEnabled = !state.isGameOver && !state.hasPendingMove && !state.isComThinking;
        final bool canHumanMove = !_controller.isResolvingMove && !state.isGameOver &&
            state.hasPendingMove &&
            !state.isComThinking &&
            !(_controller.isCurrentTurnCom);

        final MaterialColor turnColor = state.currentTurn == PlayerSide.player1 ? Colors.red : Colors.blue;
        return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
                ElevatedButton(
                    onPressed: throwEnabled && !_controller.isCurrentTurnCom ? _controller.throwYut : null,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: turnColor.shade700,
                        foregroundColor: Colors.white,
                    ),
                    child: Text(_controller.isCurrentTurnCom ? 'COM 턴 대기 중' : '윷 던지기'),
                ),
                const SizedBox(height: 8),
                Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                        for (final pieceId in state.movablePieceIds)
                            OutlinedButton(
                                onPressed: canHumanMove ? () => _controller.movePiece(pieceId) : null,
                                style: OutlinedButton.styleFrom(
                                    foregroundColor: turnColor.shade800,
                                    side: BorderSide(color: turnColor.shade700),
                                ),
                                child: Text(_pieceLabel(pieceId)),
                            ),
                    ],
                ),
            ],
        );
    }

    Widget _buildYutThrowArea() {
        final sticks = _controller.state.lastThrowSticks;
        return Container(
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black26),
                color: Colors.black.withOpacity(0.02),
            ),
            padding: const EdgeInsets.all(12),
            child: YutSticksView(
                sticks: sticks,
                throwTick: _throwTick,
            ),
        );
    }

    void _showLogsDialog() {
        final logs = _controller.state.logs;
        showDialog<void>(
            context: context,
            builder: (context) {
                return AlertDialog(
                    title: const Text('진행 로그'),
                    content: SizedBox(
                        width: 420,
                        height: 360,
                        child: logs.isEmpty
                            ? const Center(child: Text('로그가 없습니다.'))
                            : ListView.separated(
                                itemCount: logs.length,
                                separatorBuilder: (_, __) => const Divider(height: 1),
                                itemBuilder: (context, index) {
                                    return Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 8),
                                        child: Text(logs[index]),
                                    );
                                },
                            ),
                    ),
                    actions: [
                        TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('닫기'),
                        ),
                    ],
                );
            },
        );
    }

    String _pieceLabel(String pieceId) {
        final parts = pieceId.split('_');
        if (parts.length == 2) {
            return '말 ${parts[1]} 이동';
        }
        return '$pieceId 이동';
    }
}
