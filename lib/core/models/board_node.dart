class BoardNode {
    const BoardNode({
        required this.id,
        required this.x,
        required this.y,
        required this.nextNodeId,
        this.shortcutNodeId,
        this.directionRoute = const [],
    });

    final int id;
    final double x;
    final double y;
    final int? nextNodeId;
    final int? shortcutNodeId;
    final List<int> directionRoute;
}
