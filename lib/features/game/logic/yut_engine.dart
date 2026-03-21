import 'dart:math';

import '../../../core/models/yut_result.dart';

class YutThrowOutcome {
    const YutThrowOutcome({
        required this.sticks,
        required this.result,
    });

    final List<bool> sticks;
    final YutResult result;
}

class YutEngine {
    YutEngine({Random? random}) : _random = random ?? Random();

    final Random _random;

    YutThrowOutcome throwYut() {
        final List<bool> sticks = List<bool>.generate(4, (_) => _random.nextBool());
        return YutThrowOutcome(
            sticks: sticks,
            result: resultFromSticks(sticks),
        );
    }

    static YutResult resultFromSticks(List<bool> sticks) {
        final int frontCount = sticks.where((value) => value).length;
        switch (frontCount) {
            case 4:
                return YutResult.mo;
            case 3:
                return YutResult.do1;
            case 2:
                return YutResult.gae;
            case 1:
                return YutResult.geol;
            case 0:
                return YutResult.yut;
            default:
                return YutResult.do1;
        }
    }
}
