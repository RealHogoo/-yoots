enum YutResult {
    do1('도', 1),
    gae('개', 2),
    geol('걸', 3),
    yut('윷', 4),
    mo('모', 5);

    const YutResult(this.label, this.steps);

    final String label;
    final int steps;

    bool get givesExtraTurn => this == YutResult.yut || this == YutResult.mo;
}

