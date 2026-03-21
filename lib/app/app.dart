import 'package:flutter/material.dart';

import '../presentation/screens/home_screen.dart';

class YutnoriApp extends StatelessWidget {
    const YutnoriApp({super.key});

    @override
    Widget build(BuildContext context) {
        return MaterialApp(
            title: '윷놀이',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
                colorScheme: ColorScheme.fromSeed(seedColor: Colors.brown),
                useMaterial3: true,
            ),
            home: const HomeScreen(),
        );
    }
}

