import 'package:flutter/material.dart';

class ResultScreen extends StatelessWidget {
    const ResultScreen({
        super.key,
        required this.winnerLabel,
        required this.onRestart,
        required this.onGoHome,
    });

    final String winnerLabel;
    final void Function(BuildContext context) onRestart;
    final void Function(BuildContext context) onGoHome;

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(title: const Text('게임 결과')),
            body: SafeArea(
                child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                            const Spacer(),
                            Text(
                                '승리',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 12),
                            Text(
                                winnerLabel,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                ),
                            ),
                            const Spacer(),
                            ElevatedButton(
                                onPressed: () => onRestart(context),
                                style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                ),
                                child: const Text('다시 시작'),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton(
                                onPressed: () => onGoHome(context),
                                style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                ),
                                child: const Text('홈으로'),
                            ),
                        ],
                    ),
                ),
            ),
        );
    }
}
