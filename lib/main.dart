import 'package:flutter/material.dart';

import 'app_state.dart';
import 'screens/calendar.dart';
import 'screens/goal_select.dart';
import 'screens/home.dart';
import 'screens/menu.dart';
import 'screens/mypage.dart';
import 'screens/strength.dart';
import 'theme.dart';
import 'widgets/common.dart';

void main() {
  runApp(const GymgoApp());
}

class GymgoApp extends StatefulWidget {
  const GymgoApp({super.key});

  @override
  State<GymgoApp> createState() => _GymgoAppState();
}

class _GymgoAppState extends State<GymgoApp> {
  final _state = AppState();
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _state.load().then((_) {
      if (mounted) setState(() => _ready = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: MaterialApp(
        title: 'GYMGO',
        debugShowCheckedModeBanner: false,
        theme: buildGymgoTheme(),
        builder: (context, child) =>
            PhoneFrame(child: child ?? const SizedBox.shrink()),
        home: _ready ? const _Root() : const _Splash(),
      ),
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: HexBackground(
        child: Center(
          child: Text(
            'GYMGO',
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w900,
              color: GgColors.textPrimary,
              letterSpacing: 6,
            ),
          ),
        ),
      ),
    );
  }
}

/// 初回は目的選択、以降は下タブ付きの本体を表示する。
class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return state.onboarded ? const RootShell() : const GoalSelectScreen();
  }
}

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  static const _items = [
    (Icons.home_rounded, 'ホーム'),
    (Icons.list_alt_rounded, 'メニュー'),
    (Icons.hexagon_outlined, 'STRENGTH'),
    (Icons.calendar_month_rounded, '履歴'),
    (Icons.person_rounded, 'マイページ'),
  ];

  void _go(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(onNavigate: _go),
          const MenuScreen(),
          const StrengthScreen(),
          const CalendarScreen(),
          const MyPageScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0A101C),
          border: Border(top: BorderSide(color: GgColors.line)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 60,
            child: Row(
              children: List.generate(_items.length, (i) {
                final active = i == _index;
                final (icon, label) = _items[i];
                return Expanded(
                  child: InkWell(
                    onTap: () => _go(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          icon,
                          size: 21,
                          color: active
                              ? GgColors.neonBright
                              : GgColors.textFaint,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight:
                                active ? FontWeight.w700 : FontWeight.w400,
                            color: active
                                ? GgColors.neonBright
                                : GgColors.textFaint,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
