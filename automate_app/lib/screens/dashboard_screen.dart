import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../session.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/logo.dart';
import 'login_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  int _tab = 0;

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Logout'),
        content: const Text('Kya aap logout karna chahte hain?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Logout',
                  style: TextStyle(color: AppColors.red))),
        ],
      ),
    );
    if (ok != true) return;
    await Session.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const _HomeTab(),
      const _PlaceholderTab(
          icon: Icons.bar_chart_rounded,
          title: 'Analytics',
          subtitle: 'Market analysis aur performance reports yahan dikhenge.'),
      _SettingsTab(onLogout: _logout),
      const _PlaceholderTab(
          icon: Icons.help_outline_rounded,
          title: 'Help & Support',
          subtitle: 'Madad chahiye? Support jaldi yahan available hoga.'),
    ];

    return Scaffold(
      key: _scaffoldKey,
      drawer: _AppDrawer(onLogout: _logout),
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _TopBar(onMenu: () => _scaffoldKey.currentState?.openDrawer()),
              Expanded(
                child: IndexedStack(index: _tab, children: pages),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _BottomBar(
        index: _tab,
        onChanged: (i) => setState(() => _tab = i),
      ),
    );
  }
}

// ───────────────────────── Top bar ─────────────────────────

class _TopBar extends StatelessWidget {
  final VoidCallback onMenu;
  const _TopBar({required this.onMenu});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          _SquareBtn(icon: Icons.menu, onTap: onMenu),
          const Expanded(child: Center(child: AutomateLogo(size: 0.62))),
          _SquareBtn(
            icon: Icons.notifications_none_rounded,
            onTap: () => ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                  const SnackBar(content: Text('Koi nayi notification nahi'))),
          ),
        ],
      ),
    );
  }
}

class _SquareBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _SquareBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: AppColors.surfaceAlt,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Icon(icon, size: 28),
        ),
      );
}

// ───────────────────────── Home tab ─────────────────────────

class _HomeTab extends StatefulWidget {
  const _HomeTab();

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  bool _auto = Session.autoTrading;

  /// Deterministic masked connector token derived from the User ID.
  String get _connector {
    var h = 5381;
    for (final c in Session.userId.codeUnits) {
      h = ((h * 33) ^ c) & 0x7fffffff;
    }
    String hex(int seed, int len) {
      var x = seed;
      final b = StringBuffer();
      for (var i = 0; i < len; i++) {
        x = (x * 1103515245 + 12345) & 0x7fffffff;
        b.write((x >> 8 & 0xF).toRadixString(16));
      }
      return b.toString();
    }

    return 'ct_${hex(h, 12)}******${hex(h ^ 0x5a5a, 4)}';
  }

  void _copy() {
    Clipboard.setData(ClipboardData(text: _connector));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Connector copy ho gaya')));
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      children: [
        // User ID
        GlassCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 82,
                height: 82,
                decoration: const BoxDecoration(
                    shape: BoxShape.circle, color: AppColors.surfaceAlt),
                child: const Icon(Icons.person,
                    size: 46, color: Color(0xFFD7DAE0)),
              ),
              const SizedBox(width: 14),
              Container(width: 1, height: 64, color: AppColors.border),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('User ID',
                        style: TextStyle(
                            color: AppColors.textMuted, fontSize: 17)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            Session.userId,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 23, fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.verified,
                            color: AppColors.green, size: 24),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Connector
        GlassCard(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                        color: AppColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(16)),
                    child: const Icon(Icons.link,
                        size: 34, color: Color(0xFFD7DAE0)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Connector',
                            style: TextStyle(
                                color: AppColors.textMuted, fontSize: 17)),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(_connector,
                              style: const TextStyle(
                                  fontSize: 21, letterSpacing: 0.3)),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: _copy,
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                          color: AppColors.surfaceAlt,
                          borderRadius: BorderRadius.circular(14)),
                      child: const Icon(Icons.copy_rounded, size: 26),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                height: 54,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.green.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                  border:
                      Border.all(color: AppColors.green.withValues(alpha: 0.45)),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.circle, color: AppColors.green, size: 14),
                    SizedBox(width: 12),
                    Text('Connected',
                        style: TextStyle(
                            color: AppColors.green,
                            fontSize: 22,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Autotrading
        GlassCard(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.smart_toy_outlined,
                      size: 58, color: Color(0xFFE3E6EC)),
                  const SizedBox(width: 18),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Autotrading',
                            style: TextStyle(
                                fontSize: 26, fontWeight: FontWeight.w800)),
                        SizedBox(height: 2),
                        Text('Let the bot trade for you',
                            style: TextStyle(
                                color: AppColors.textMuted, fontSize: 17)),
                      ],
                    ),
                  ),
                  Transform.scale(
                    scale: 1.2,
                    child: Switch(
                      value: _auto,
                      activeThumbColor: Colors.white,
                      activeTrackColor: AppColors.red,
                      inactiveTrackColor: AppColors.surfaceAlt,
                      inactiveThumbColor: AppColors.textMuted,
                      onChanged: (v) {
                        setState(() => _auto = v);
                        Session.setAutoTrading(v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(color: AppColors.border, height: 1),
              const SizedBox(height: 14),
              Row(
                children: [
                  _Feature(
                      icon: Icons.signal_cellular_alt_rounded,
                      label: 'Auto Analyze',
                      on: _auto),
                  const SizedBox(width: 10),
                  _Feature(
                      icon: Icons.bolt_rounded, label: 'Auto Trade', on: _auto),
                  const SizedBox(width: 10),
                  _Feature(
                      icon: Icons.shield_outlined,
                      label: 'Risk Control',
                      on: _auto),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Status
        GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          child: Row(
            children: [
              const Icon(Icons.workspace_premium,
                  color: AppColors.gold, size: 44),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Account Status',
                        style: TextStyle(
                            color: AppColors.textMuted, fontSize: 16)),
                    SizedBox(height: 2),
                    Text('Active',
                        style: TextStyle(
                            color: AppColors.green,
                            fontSize: 30,
                            fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
              Container(width: 1, height: 56, color: AppColors.border),
              const SizedBox(width: 18),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Plan',
                        style: TextStyle(
                            color: AppColors.textMuted, fontSize: 16)),
                    SizedBox(height: 2),
                    Row(children: [
                      Text('Pro',
                          style: TextStyle(
                              color: AppColors.red,
                              fontSize: 30,
                              fontWeight: FontWeight.w800)),
                      SizedBox(width: 8),
                      Icon(Icons.workspace_premium,
                          color: AppColors.gold, size: 26),
                    ]),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Center(
          child: Text.rich(
            TextSpan(children: [
              TextSpan(text: 'Made by '),
              TextSpan(
                  text: 'HardDeveloper16',
                  style: TextStyle(
                      color: AppColors.red, fontWeight: FontWeight.w600)),
            ]),
            style: TextStyle(color: AppColors.textMuted, fontSize: 16),
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}

class _Feature extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool on;
  const _Feature({required this.icon, required this.label, required this.on});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 250),
        opacity: on ? 1 : 0.45,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.surfaceAlt,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Icon(icon, size: 30, color: const Color(0xFFE3E6EC)),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label,
                    style: const TextStyle(
                        fontSize: 15, color: Color(0xFFD7DAE0))),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── Other tabs ─────────────────────────

class _PlaceholderTab extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _PlaceholderTab(
      {required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surfaceAlt,
                border: Border.all(color: AppColors.border),
              ),
              child: Icon(icon, size: 48, color: AppColors.red),
            ),
            const SizedBox(height: 20),
            Text(title,
                style:
                    const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(subtitle,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(color: AppColors.textMuted, fontSize: 16)),
          ],
        ),
      ),
    );
  }
}

class _SettingsTab extends StatelessWidget {
  final VoidCallback onLogout;
  const _SettingsTab({required this.onLogout});

  @override
  Widget build(BuildContext context) {
    Widget row(IconData i, String t, String? s) => ListTile(
          leading: Icon(i, color: const Color(0xFFD7DAE0)),
          title: Text(t),
          subtitle: s == null
              ? null
              : Text(s, style: const TextStyle(color: AppColors.textMuted)),
        );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 12, top: 4),
          child: Text('Settings',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
        ),
        GlassCard(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              row(Icons.person_outline, 'User ID', Session.userId),
              const Divider(color: AppColors.border, height: 1),
              row(Icons.mail_outline, 'Email', Session.email),
              const Divider(color: AppColors.border, height: 1),
              row(Icons.info_outline, 'App version', '1.0.0'),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GlassCard(
          padding: EdgeInsets.zero,
          child: ListTile(
            onTap: onLogout,
            leading: const Icon(Icons.logout, color: AppColors.red),
            title: const Text('Logout',
                style: TextStyle(
                    color: AppColors.red, fontWeight: FontWeight.w700)),
            subtitle: const Text('Aap tab tak logged in rahenge jab tak logout na karein',
                style: TextStyle(color: AppColors.textMuted)),
          ),
        ),
      ],
    );
  }
}

// ───────────────────────── Drawer & bottom bar ─────────────────────────

class _AppDrawer extends StatelessWidget {
  final VoidCallback onLogout;
  const _AppDrawer({required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.surface,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: AutomateLogo(size: 0.7),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const CircleAvatar(
                  backgroundColor: AppColors.surfaceAlt,
                  child: Icon(Icons.person)),
              title: Text(Session.userId,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(Session.email,
                  style: const TextStyle(color: AppColors.textMuted)),
            ),
            const Divider(color: AppColors.border),
            const Spacer(),
            ListTile(
              leading: const Icon(Icons.logout, color: AppColors.red),
              title: const Text('Logout',
                  style: TextStyle(color: AppColors.red)),
              onTap: () {
                Navigator.pop(context);
                onLogout();
              },
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 4, 20, 16),
              child: Text('Made by HardDeveloper16',
                  style: TextStyle(color: AppColors.textMuted)),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;
  const _BottomBar({required this.index, required this.onChanged});

  static const _items = [
    (Icons.home_rounded, 'Dashboard'),
    (Icons.bar_chart_rounded, 'Analytics'),
    (Icons.settings, 'Settings'),
    (Icons.help_outline_rounded, 'Help'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onChanged(i),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_items[i].$1,
                            size: 32,
                            color: i == index
                                ? AppColors.red
                                : AppColors.textMuted),
                        const SizedBox(height: 4),
                        Text(_items[i].$2,
                            style: TextStyle(
                                fontSize: 14,
                                color: i == index
                                    ? AppColors.red
                                    : AppColors.textMuted,
                                fontWeight: i == index
                                    ? FontWeight.w700
                                    : FontWeight.w400)),
                        const SizedBox(height: 4),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          height: 3,
                          width: i == index ? 70 : 0,
                          color: AppColors.red,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
