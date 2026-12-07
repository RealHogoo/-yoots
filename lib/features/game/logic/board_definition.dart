import '../../../core/models/board_node.dart';

class BoardDefinition {
    static const int homeNodeId = -1;
    static const int finishNodeId = -2;
    static const int startNodeId = 1;

    static const List<BoardNode> nodes = [
        BoardNode(id: 0, x: 0.10, y: 0.85, nextNodeId: null),
        BoardNode(id: 1, x: 0.25, y: 0.85, nextNodeId: 2),
        BoardNode(id: 2, x: 0.40, y: 0.85, nextNodeId: 3),
        BoardNode(id: 3, x: 0.55, y: 0.85, nextNodeId: 4),
        BoardNode(id: 4, x: 0.70, y: 0.85, nextNodeId: 5),
        BoardNode(id: 5, x: 0.85, y: 0.85, nextNodeId: 6, shortcutNodeId: 20),
        BoardNode(id: 6, x: 0.85, y: 0.70, nextNodeId: 7),
        BoardNode(id: 7, x: 0.85, y: 0.55, nextNodeId: 8),
        BoardNode(id: 8, x: 0.85, y: 0.40, nextNodeId: 9),
        BoardNode(id: 9, x: 0.85, y: 0.25, nextNodeId: 10),
        BoardNode(
            id: 10,
            x: 0.85,
            y: 0.10,
            nextNodeId: 11,
            shortcutNodeId: 25,
            directionRoute: [25, 26, 22, 31, 30],
        ),
        BoardNode(id: 11, x: 0.70, y: 0.10, nextNodeId: 12),
        BoardNode(id: 12, x: 0.55, y: 0.10, nextNodeId: 13),
        BoardNode(id: 13, x: 0.40, y: 0.10, nextNodeId: 14),
        BoardNode(id: 14, x: 0.25, y: 0.10, nextNodeId: 15),
        BoardNode(id: 15, x: 0.10, y: 0.10, nextNodeId: 16),
        BoardNode(id: 16, x: 0.10, y: 0.25, nextNodeId: 17),
        BoardNode(id: 17, x: 0.10, y: 0.40, nextNodeId: 18),
        BoardNode(id: 18, x: 0.10, y: 0.55, nextNodeId: 19),
        BoardNode(id: 19, x: 0.10, y: 0.70, nextNodeId: 0),
        BoardNode(id: 20, x: 0.75, y: 0.75, nextNodeId: 21),
        BoardNode(id: 21, x: 0.63, y: 0.63, nextNodeId: 22),
        BoardNode(
            id: 22,
            x: 0.50,
            y: 0.50,
            nextNodeId: 23,
            shortcutNodeId: 31,
            directionRoute: [31, 30, 0],
        ),
        BoardNode(id: 23, x: 0.37, y: 0.37, nextNodeId: 24),
        BoardNode(id: 24, x: 0.25, y: 0.25, nextNodeId: 15),
        BoardNode(
            id: 25, x: 0.75, y: 0.25, nextNodeId: 26,
            directionRoute: [26, 22, 31, 30, 0],
        ),
        BoardNode(
            id: 26, x: 0.63, y: 0.37, nextNodeId: 22,
            directionRoute: [22, 31, 30, 0],
        ),
        BoardNode(id: 30, x: 0.25, y: 0.75, nextNodeId: 0),
        BoardNode(
            id: 31,
            x: 0.37,
            y: 0.63,
            nextNodeId: 22,
            directionRoute: [30, 0],
        ),
    ];

    static final Map<int, BoardNode> _nodesById = {
        for (final node in nodes) node.id: node,
    };

    static BoardNode? getNode(int id) => _nodesById[id];

    static int advance({
        required int startNodeId,
        required int steps,
        bool useShortcut = true,
    }) {
        final List<int> path = advancePath(
            startNodeId: startNodeId,
            steps: steps,
            useShortcut: useShortcut,
        );
        if (path.isEmpty) {
            return startNodeId;
        }
        return path.last;
    }

    static List<int> advancePath({
        required int startNodeId,
        required int steps,
        bool useShortcut = true,
    }) {
        if (steps <= 0 || startNodeId == finishNodeId) {
            return const [];
        }

        if (startNodeId == homeNodeId) {
            final int entryNode = BoardDefinition.startNodeId;
            if (steps == 1) {
                return <int>[entryNode];
            }
            final List<int> tail = _advancePathFromTrack(
                currentNodeId: entryNode,
                remainingSteps: steps - 1,
                useShortcut: useShortcut,
            );
            return <int>[entryNode, ...tail];
        }

        if (useShortcut) {
            final BoardNode? startNode = _nodesById[startNodeId];
            if (startNode != null && startNode.directionRoute.isNotEmpty) {
                return _resolveRoutePath(
                    route: startNode.directionRoute,
                    steps: steps,
                );
            }
        }

        return _advancePathFromTrack(
            currentNodeId: startNodeId,
            remainingSteps: steps,
            useShortcut: useShortcut,
        );
    }

    static List<int> _resolveRoutePath({
        required List<int> route,
        required int steps,
    }) {
        if (steps <= route.length) {
            return route.sublist(0, steps);
        }

        final int last = route.last;
        if (last == finishNodeId) {
            return route;
        }

        final List<int> tail = _advancePathFromTrack(
            currentNodeId: last,
            remainingSteps: steps - route.length,
            useShortcut: true,
        );
        return <int>[...route, ...tail];
    }

    static List<int> _advancePathFromTrack({
        required int currentNodeId,
        required int remainingSteps,
        required bool useShortcut,
    }) {
        int current = currentNodeId;
        final List<int> path = [];

        for (int i = 0; i < remainingSteps; i++) {
            final BoardNode? node = _nodesById[current];
            int? next = node?.nextNodeId;
            final bool canUseShortcutThisStep = useShortcut && i == 0;
            if (canUseShortcutThisStep && node?.shortcutNodeId != null) {
                next = node!.shortcutNodeId;
            }
            if (next == null) {
                path.add(finishNodeId);
                return path;
            }
            current = next;
            path.add(current);
        }

        return path;
    }

    static int progressScore(int nodeId) {
        if (nodeId == homeNodeId) {
            return -1;
        }
        if (nodeId == finishNodeId) {
            return 1000;
        }

        switch (nodeId) {
            case 0:
                return 24;
            case 20:
                return 6;
            case 21:
                return 8;
            case 22:
                return 10;
            case 23:
                return 12;
            case 24:
                return 14;
            case 25:
                return 10;
            case 26:
                return 10;
            case 30:
                return 16;
            case 31:
                return 12;
            default:
                return nodeId;
        }
    }
}
