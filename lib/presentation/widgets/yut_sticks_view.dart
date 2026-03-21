import 'package:flutter/material.dart';

class YutSticksView extends StatelessWidget {
    const YutSticksView({
        super.key,
        required this.sticks,
        this.throwTick = 0,
    });

    final List<bool> sticks;
    final int throwTick;

    @override
    Widget build(BuildContext context) {
        if (sticks.isEmpty) {
            return const Center(
                child: Text('윷을 던져 주세요.'),
            );
        }

        return Wrap(
            spacing: 18,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
                for (int i = 0; i < sticks.length; i++)
                    _YutStick(
                        isFront: sticks[i],
                        spinTurns: throwTick * (1.2 + (i * 0.35)),
                        duration: Duration(milliseconds: 450 + (i * 120)),
                    ),
            ],
        );
    }
}

class _YutStick extends StatelessWidget {
    const _YutStick({
        required this.isFront,
        required this.spinTurns,
        required this.duration,
    });

    final bool isFront;
    final double spinTurns;
    final Duration duration;

    @override
    Widget build(BuildContext context) {
        final Color baseColor = isFront ? const Color(0xFF4E342E) : const Color(0xFFFFF8E1);

        return AnimatedRotation(
            turns: spinTurns,
            duration: duration,
            curve: Curves.easeOutCubic,
            child: Container(
                width: 51,
                height: 141,
                decoration: BoxDecoration(
                    color: baseColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.black26),
                ),
                alignment: Alignment.center,
                child: isFront
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                            _XMark(),
                            SizedBox(height: 10),
                            _XMark(),
                            SizedBox(height: 10),
                            _XMark(),
                        ],
                    )
                    : null,
            ),
        );
    }
}

class _XMark extends StatelessWidget {
    const _XMark();

    @override
    Widget build(BuildContext context) {
        return const Text(
            'X',
            style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                height: 1,
            ),
        );
    }
}
