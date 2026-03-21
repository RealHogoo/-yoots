import 'package:flutter/material.dart';

import '../../core/models/game_mode.dart';
import 'game_screen.dart';
import '../widgets/mode_select_button.dart';

class HomeScreen extends StatefulWidget {
    const HomeScreen({super.key});

    @override
    State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
    GameMode _selectedMode = GameMode.userVsUser;

    void _startGame() {
        Navigator.of(context).push(
            MaterialPageRoute(
                builder: (_) => GameScreen(mode: _selectedMode),
            ),
        );
    }

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(title: const Text('윷놀이')),
            body: SafeArea(
                child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                            const SizedBox(height: 24),
                            Text(
                                '모드 선택',
                                style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 16),
                            ModeSelectButton(
                                title: GameMode.userVsUser.label,
                                isSelected: _selectedMode == GameMode.userVsUser,
                                onTap: () {
                                    setState(() {
                                        _selectedMode = GameMode.userVsUser;
                                    });
                                },
                            ),
                            const SizedBox(height: 12),
                            ModeSelectButton(
                                title: GameMode.userVsCom.label,
                                isSelected: _selectedMode == GameMode.userVsCom,
                                onTap: () {
                                    setState(() {
                                        _selectedMode = GameMode.userVsCom;
                                    });
                                },
                            ),
                            const Spacer(),
                            ElevatedButton(
                                onPressed: _startGame,
                                style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                ),
                                child: const Text('게임 시작'),
                            ),
                        ],
                    ),
                ),
            ),
        );
    }
}

