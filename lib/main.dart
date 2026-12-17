import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:dartssh2/dartssh2.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

const String ownerTG = "KyzenOwn86";
const String ownerWA = "628888475256";
const Color bgApp = Color(0xFFF3F6FA);
const Color bgAppBottom = Color(0xFFE8EEF6);
const Color bgCard = Color(0xFFFFFFFF);
const Color accentAmber = Color(0xFFF59E0B);
const Color amberSoft = Color(0xFFFEF3C7);
const Color bluePrimary = Color(0xFF3B82F6);
const Color blueDeep = Color(0xFF1D4ED8);
const Color blueLight = Color(0xFFEFF6FF);
const Color redPrimary = Color(0xFFEF4444);
const Color redLight = Color(0xFFFEF2F2);
const Color greenWa = Color(0xFF10B981);
const Color greenLight = Color(0xFFECFDF5);
const Color textDark = Color(0xFF1E293B);
const Color textMuted = Color(0xFF64748B);
const Color borderSoft = Color(0xFFE2E8F0);

TextStyle biStyle({
  double size = 13,
  Color color = textDark,
  FontWeight weight = FontWeight.w800,
  double letterSpacing = 0.2,
}) {
  return TextStyle(
    fontSize: size,
    color: color,
    fontWeight: weight,
    fontStyle: FontStyle.italic,
    letterSpacing: letterSpacing,
  );
}

void main() => runApp(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: bgApp,
          colorScheme: ColorScheme.fromSeed(seedColor: bluePrimary),
        ),
        home: const LicenseGate(),
      ),
    );
class LiveClockBadge extends StatefulWidget {
  const LiveClockBadge({super.key});
  @override
  State<LiveClockBadge> createState() => _LiveClockBadgeState();
}

class _LiveClockBadgeState extends State<LiveClockBadge> {
  late Timer _timer;
  late DateTime _nowWita;

  @override
  void initState() {
    super.initState();
    _nowWita = _getWitaTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _nowWita = _getWitaTime());
    });
  }

  DateTime _getWitaTime() =>
      DateTime.now().toUtc().add(const Duration(hours: 8));

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    const hari = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    const bulan = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    final tgl =
        "${hari[_nowWita.weekday - 1]}, ${_two(_nowWita.day)} ${bulan[_nowWita.month - 1]} ${_nowWita.year}";
    final jam =
        "${_two(_nowWita.hour)}:${_two(_nowWita.minute)}:${_two(_nowWita.second)} WITA";

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEFF6FF), Color(0xFFDBEAFE)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: bluePrimary.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.access_time_filled, size: 13, color: blueDeep),
          const SizedBox(width: 5),
          Text("$tgl • $jam", style: biStyle(size: 10.5, color: blueDeep)),
        ],
      ),
    );
  }
}
class Btn3D extends StatefulWidget {
  final String t;
  final Color bg, fg;
  final VoidCallback? onTap;
  const Btn3D(this.t, this.bg, this.fg, this.onTap, {super.key});

  @override
  State<Btn3D> createState() => _Btn3DState();
}

class _Btn3DState extends State<Btn3D> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onTap == null;
    return GestureDetector(
      onTapDown: disabled ? null : (_) => setState(() => _pressed = true),
      onTapUp: disabled
          ? null
          : (_) {
              setState(() => _pressed = false);
              widget.onTap?.call();
            },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 110),
        child: AnimatedOpacity(
          opacity: disabled ? 0.5 : 1.0,
          duration: const Duration(milliseconds: 150),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  widget.bg,
                  Color.lerp(widget.bg, Colors.black, 0.08) ?? widget.bg,
                ],
              ),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: Colors.white.withOpacity(0.45),
                width: 1.0,
              ),
              boxShadow: _pressed
                  ? []
                  : [
                      BoxShadow(
                        color: widget.bg.withOpacity(0.28),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
            ),
            child: Text(
              widget.t,
              textAlign: TextAlign.center,
              style: biStyle(size: 12, color: widget.fg),
            ),
          ),
        ),
      ),
    );
  }
}
class LicenseGate extends StatefulWidget {
  const LicenseGate({super.key});
  @override
  State<LicenseGate> createState() => _LicenseGateState();
}

class _LicenseGateState extends State<LicenseGate> {
  String devId = "", lic = "";
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final p = await SharedPreferences.getInstance();
    if (p.getString('dev_id') != null) {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AuthScreen()),
        );
      }
      return;
    }
    final r = Random.secure();
    final h = List.generate(16, (_) => r.nextInt(16).toRadixString(16))
        .join()
        .toUpperCase();
    setState(() {
      devId = h;
      lic =
          "VPS-${h.substring(0, 4)}-${h.substring(4, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}";
      loading = false;
    });
  }
  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        backgroundColor: bgApp,
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [bgApp, bgAppBottom],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: LiveClockBadge()),
                const SizedBox(height: 18),
                Text(
                  "𝘼𝙐𝙏𝙊 𝘾𝙀𝙏𝘼𝙆 𝙇𝙄𝙎𝙀𝙉𝙎𝙄",
                  textAlign: TextAlign.center,
                  style: biStyle(size: 20, color: blueDeep),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: bgCard,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: borderSoft),
                  ),
                  child: Column(
                    children: [
                      Text(
                        "ID Perangkat: $devId",
                        style: biStyle(size: 13, color: textDark),
                      ),
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: lic));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Lisensi disalin!")),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: redLight,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            "Lisensi: $lic 📋",
                            style: biStyle(size: 12.5, color: redPrimary),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: Btn3D(
                          "𝙆𝙊𝙉𝙁𝙄𝙍𝙈𝘼𝙎𝙄 & 𝙈𝘼𝙎𝙐𝙆",
                          bluePrimary,
                          Colors.white,
                          () async {
                            final p = await SharedPreferences.getInstance();
                            await p.setString('dev_id', devId);
                            await p.setString('lic_code', lic);
                            if (mounted) {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const AuthScreen(),
                                ),
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isIn = true;
  final ip = TextEditingController(),
      port = TextEditingController(text: "22"),
      usn = TextEditingController(text: "root"),
      pw = TextEditingController();

  List<Map<String, dynamic>> savedServers = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final p = await SharedPreferences.getInstance();
    final keys = p.getKeys().where((k) => k.startsWith('u_')).toList();
    final List<Map<String, dynamic>> list = [];
    for (final k in keys) {
      final raw = p.getString(k);
      if (raw != null) {
        try {
          final d = jsonDecode(raw) as Map<String, dynamic>;
          list.add({
            'ip': k.substring(2),
            'port': d['port'] ?? '22',
            'usn': d['usn'] ?? 'root',
            'pw': d['pw'] ?? '',
          });
        } catch (_) {}
      }
    }
    if (mounted) setState(() => savedServers = list);
  }

  Future<void> _deleteServer(String targetIp) async {
    final p = await SharedPreferences.getInstance();
    await p.remove('u_$targetIp');
    await _loadData();
    _msg("Server $targetIp dihapus dari daftar.", error: false);
  }

  void _msg(String text, {bool error = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text, style: biStyle(size: 12, color: Colors.white)),
        backgroundColor: error ? redPrimary : greenWa,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  InputDecoration _softInput(String label, IconData icon) => InputDecoration(
        labelText: label,
        labelStyle: biStyle(size: 12, color: textMuted),
        prefixIcon: Icon(icon, size: 18, color: bluePrimary),
        filled: true,
        fillColor: bgApp,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: bluePrimary, width: 1.5),
        ),
      );
  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [bgApp, bgAppBottom],
            ),
          ),
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Center(child: LiveClockBadge()),
                const SizedBox(height: 14),
                Text(
                  "𝙑𝙋𝙎 & 𝙈𝙐𝙇𝙏𝙄-𝘽𝙊𝙏 𝙇𝘼𝙐𝙉𝘾𝙃𝙀𝙍",
                  textAlign: TextAlign.center,
                  style: biStyle(size: 20, color: textDark),
                ),
                const SizedBox(height: 4),
                Text(
                  "𝙏𝙮𝙥𝙚 𝙨𝙤𝙢𝙚𝙩𝙝𝙞𝙣𝙜 𝙩𝙤 𝙨𝙩𝙖𝙧𝙩",
                  textAlign: TextAlign.center,
                  style: biStyle(size: 12, color: bluePrimary),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: bgCard,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: borderSoft),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Btn3D(
                              "SIGN IN",
                              isIn ? bluePrimary : amberSoft,
                              isIn ? Colors.white : textDark,
                              () => setState(() => isIn = true),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Btn3D(
                              "SIGN UP",
                              !isIn ? redPrimary : amberSoft,
                              !isIn ? Colors.white : textDark,
                              () => setState(() => isIn = false),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: ip,
                        style: biStyle(size: 13),
                        decoration: _softInput("IP Address", Icons.dns_rounded),
                      ),
                      if (!isIn) ...[
                        const SizedBox(height: 10),
                        TextField(
                          controller: port,
                          keyboardType: TextInputType.number,
                          style: biStyle(size: 13),
                          decoration: _softInput("Port SSH", Icons.lan_rounded),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: usn,
                          style: biStyle(size: 13),
                          decoration:
                              _softInput("Username", Icons.person_rounded),
                        ),
                      ],
                      const SizedBox(height: 10),
                      TextField(
                        controller: pw,
                        obscureText: true,
                        style: biStyle(size: 13),
                        decoration: _softInput("Password", Icons.lock_rounded),
                      ),
                      const SizedBox(height: 16),
                      Btn3D(
                        isIn ? "𝙈𝘼𝙎𝙐𝙆 𝙎𝙀𝙍𝙑𝙀𝙍" : "𝙎𝙄𝙈𝙋𝘼𝙉 𝙎𝙀𝙍𝙑𝙀𝙍",
                        isIn ? bluePrimary : redPrimary,
                        Colors.white,
                        () async {
                          final cleanIp = ip.text.trim();
                          final cleanPw = pw.text.trim();
                          if (cleanIp.isEmpty || cleanPw.isEmpty) {
                            _msg("IP Address dan Password wajib diisi!");
                            return;
                          }
                          final p = await SharedPreferences.getInstance();
                          if (!isIn) {
                            await p.setString(
                              'u_$cleanIp',
                              jsonEncode({
                                'port': port.text.trim().isEmpty
                                    ? "22"
                                    : port.text.trim(),
                                'usn': usn.text.trim().isEmpty
                                    ? "root"
                                    : usn.text.trim(),
                                'pw': cleanPw,
                              }),
                            );
                            await _loadData();
                            _msg(
                              "VPS berhasil disimpan! Silakan Sign In.",
                              error: false,
                            );
                            setState(() {
                              isIn = true;
                              pw.clear();
                            });
                            return;
                          }
                          final raw = p.getString('u_$cleanIp');
                          if (raw == null) {
                            _msg("IP belum terdaftar! Silakan Sign Up dulu.");
                            return;
                          }
                          final d = jsonDecode(raw);
                          if (d['pw'] != cleanPw) {
                            _msg("Password salah!");
                            return;
                          }
                          if (mounted) {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SplashGraffiti({
                                  'ip': cleanIp,
                                  'port': d['port'],
                                  'usn': d['usn'],
                                  'pw': d['pw'],
                                }),
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
                if (savedServers.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: bgCard,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: borderSoft),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "⚡ 𝙇𝙊𝙂𝙄𝙉 𝘾𝙀𝙋𝘼𝙏 (𝙑𝙋𝙎 𝙏𝙀𝙍𝙎𝙄𝙈𝙋𝘼𝙉)",
                          style: biStyle(size: 12, color: blueDeep),
                        ),
                        const SizedBox(height: 10),
                        ...savedServers.map(
                          (srv) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Btn3D(
                                    "🖥 ${srv['usn']}@${srv['ip']}:${srv['port']}",
                                    blueLight,
                                    blueDeep,
                                    () => Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => SplashGraffiti(srv),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Btn3D(
                                  "🗑",
                                  redLight,
                                  redPrimary,
                                  () => _deleteServer(srv['ip']),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Btn3D(
                      "ℹ Info Aplikasi",
                      amberSoft,
                      textDark,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SettingsPage(),
                        ),
                      ),
                    ),
                    Btn3D(
                      "TG Owner",
                      bluePrimary,
                      Colors.white,
                      () => launchUrl(
                        Uri.https("t.me", ownerTG),
                        mode: LaunchMode.externalApplication,
                      ),
                    ),
                    Btn3D(
                      "WA Owner",
                      greenWa,
                      Colors.white,
                      () => launchUrl(
                        Uri.https("wa.me", ownerWA),
                        mode: LaunchMode.externalApplication,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
}
                if (savedServers.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: bgCard,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: borderSoft),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "⚡ 𝙇𝙊𝙂𝙄𝙉 𝘾𝙀𝙋𝘼𝙏 (𝙑𝙋𝙎 𝙏𝙀𝙍𝙎𝙄𝙈𝙋𝘼𝙉)",
                          style: biStyle(size: 12, color: blueDeep),
                        ),
                        const SizedBox(height: 10),
                        ...savedServers.map(
                          (srv) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Btn3D(
                                    "🖥 ${srv['usn']}@${srv['ip']}:${srv['port']}",
                                    blueLight,
                                    blueDeep,
                                    () => Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => SplashGraffiti(srv),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Btn3D(
                                  "🗑",
                                  redLight,
                                  redPrimary,
                                  () => _deleteServer(srv['ip']),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Btn3D(
                      "ℹ Info Aplikasi",
                      amberSoft,
                      textDark,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SettingsPage(),
                        ),
                      ),
                    ),
                    Btn3D(
                      "TG Owner",
                      bluePrimary,
                      Colors.white,
                      () => launchUrl(
                        Uri.https("t.me", ownerTG),
                        mode: LaunchMode.externalApplication,
                      ),
                    ),
                    Btn3D(
                      "WA Owner",
                      greenWa,
                      Colors.white,
                      () => launchUrl(
                        Uri.https("wa.me", ownerWA),
                        mode: LaunchMode.externalApplication,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
}
class SplashGraffiti extends StatefulWidget {
  final Map<String, dynamic> s;
  const SplashGraffiti(this.s, {super.key});
  @override
  State<SplashGraffiti> createState() => _SplashGraffitiState();
}

class _SplashGraffitiState extends State<SplashGraffiti> {
  double val = 0;

  @override
  void initState() {
    super.initState();
    Timer.periodic(const Duration(milliseconds: 25), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => val += 0.04);
      if (val >= 1.0) {
        t.cancel();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => HomePanel(widget.s)),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFEFF6FF), Color(0xFFF8FAFC), Color(0xFFFEF3C7)],
            ),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(30),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const LiveClockBadge(),
                  const SizedBox(height: 22),
                  Text(
                    "𝙑𝙋𝙎 & 𝙈𝙐𝙇𝙏𝙄-𝘽𝙊𝙏",
                    style: biStyle(size: 30, color: blueDeep),
                  ),
                  Text(
                    "𝙇𝘼𝙐𝙉𝘾𝙃𝙀𝙍 𝙋𝙍𝙊",
                    style: biStyle(size: 30, color: redPrimary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "𝙏𝙮𝙥𝙚 𝙨𝙤𝙢𝙚𝙩𝙝𝙞𝙣𝙜 𝙩𝙤 𝙨𝙩𝙖𝙧𝙩",
                    style: biStyle(size: 13, color: textMuted),
                  ),
                  const SizedBox(height: 24),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: val,
                      minHeight: 12,
                      backgroundColor: Colors.white,
                      color: val > 0.5 ? greenWa : bluePrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "${(val * 100).clamp(0, 100).round()}% Menghubungkan ke VPS...",
                    style: biStyle(size: 12, color: textDark),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
class BotMonitorPage extends StatelessWidget {
  final Map<int, bool> slotStatus;
  final String vpsIp;

  const BotMonitorPage({
    super.key,
    required this.slotStatus,
    required this.vpsIp,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [bgApp, bgAppBottom],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Row(
                children: [
                  Btn3D(
                    "⬅ Kembali",
                    blueLight,
                    blueDeep,
                    () => Navigator.pop(context),
                  ),
                  const Spacer(),
                  const LiveClockBadge(),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                "📊 𝙈𝙊𝙉𝙄𝙏𝙊𝙍 𝙎𝙀𝙈𝙐𝘼 𝙎𝙇𝙊𝙏 𝘽𝙊𝙏",
                style: biStyle(size: 18, color: textDark),
              ),
              const SizedBox(height: 4),
              Text(
                "Server IP: $vpsIp",
                style: biStyle(size: 12, color: bluePrimary),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: bgCard,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: borderSoft),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [1, 2, 3, 4, 5].map((i) {
                    final on = slotStatus[i] ?? false;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Text(
                            "Slot Bot $i (/root/bot-$i)",
                            style: biStyle(size: 13, color: textDark),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: on ? greenLight : redLight,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              on ? "🟢 AKTIF" : "🔴 MATI",
                              style: biStyle(
                                size: 11.5,
                                color: on ? greenWa : redPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String devId = "-", licCode = "-";

  @override
  void initState() {
    super.initState();
    _loadInfo();
  }

  Future<void> _loadInfo() async {
    final p = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        devId = p.getString('dev_id') ?? "-";
        licCode = p.getString('lic_code') ?? "-";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [bgApp, bgAppBottom],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Row(
                children: [
                  Btn3D(
                    "⬅ Kembali",
                    blueLight,
                    blueDeep,
                    () => Navigator.pop(context),
                  ),
                  const Spacer(),
                  const LiveClockBadge(),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                "ℹ 𝙄𝙉𝙁𝙊 𝙇𝙄𝙎𝙀𝙉𝙎𝙄 & 𝙋𝙀𝙍𝘼𝙉𝙂𝙆𝘼𝙏",
                style: biStyle(size: 18, color: textDark),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: bgCard,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: borderSoft),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      "ID Perangkat:",
                      style: biStyle(size: 12, color: textMuted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      devId,
                      style: biStyle(size: 13.5, color: textDark),
                    ),
                    const Divider(height: 22, color: borderSoft),
                    Text(
                      "Kode Lisensi:",
                      style: biStyle(size: 12, color: textMuted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      licCode,
                      style: biStyle(size: 13.5, color: redPrimary),
                    ),
                    const SizedBox(height: 16),
                    Btn3D(
                      "📋 Salin Lisensi",
                      bluePrimary,
                      Colors.white,
                      () {
                        Clipboard.setData(ClipboardData(text: licCode));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Kode lisensi disalin!"),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
class HomePanel extends StatefulWidget {
  final Map<String, dynamic> s;
  const HomePanel(this.s, {super.key});
  @override
  State<HomePanel> createState() => _HomePanelState();
}

class _HomePanelState extends State<HomePanel> {
  String out = "";
  int online = 1;
  bool isBusy = false;

  int activeSlot = 1;
  Map<int, bool> slotStatus = {1: false, 2: false, 3: false, 4: false, 5: false};
  Map<String, dynamic>? vpsSpecs;

  String baseDir = "/root/bot-1";
  String currentDir = "/root/bot-1";
  bool showFiles = false;
  bool showSlashMenu = true;
  List<Map<String, String>> dirItems = [];
  String? editingFilePath;
  String? editingFileName;
  final TextEditingController fileEditorCtrl = TextEditingController();

  final cmd = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();

  final List<Map<String, String>> slashCommands = [
    {'cmd': '/start', 'desc': 'Jalankan bot slot ini'},
    {'cmd': '/stop', 'desc': 'Hentikan bot slot ini'},
    {'cmd': '/restart', 'desc': 'Restart bot slot ini'},
    {'cmd': '/install', 'desc': 'Install npm module'},
    {'cmd': '/setup', 'desc': 'Install Node.js di VPS'},
    {'cmd': '/files', 'desc': 'Buka isi folder bot'},
    {'cmd': '/newfile', 'desc': 'Buat file baru'},
    {'cmd': '/unzip', 'desc': 'Bongkar file ZIP'},
    {'cmd': '/log', 'desc': 'Lihat 35 baris log'},
    {'cmd': '/spek', 'desc': 'Cek spesifikasi VPS'},
    {'cmd': '/clean', 'desc': 'Bersihkan log slot ini'},
    {'cmd': '/help', 'desc': 'Daftar perintah /'},
  ];

  static const String _nodeEnv =
      'export PATH="\$PATH:/usr/local/bin:/usr/bin:/bin:\$HOME/.nvm/versions/node/\$(ls \$HOME/.nvm/versions/node 2>/dev/null | tail -n 1)/bin"; ';

  String get _screenName => "bot$activeSlot";
  String get _logPath => "/root/bot$activeSlot.log";
  String get _defaultSlotDir => "/root/bot-$activeSlot";

  @override
  void initState() {
    super.initState();
    out =
        "Terhubung ke VPS (${widget.s['ip']}).\nSlot aktif: Bot $activeSlot ($_defaultSlotDir).\nKetik /help atau klik pintasan / di bawah.\n";
    _switchSlot(1, initial: true);
  }
  Future<void> _switchSlot(int slot, {bool initial = false}) async {
    final p = await SharedPreferences.getInstance();
    final key = 'dir_${widget.s['ip']}_slot$slot';
    final savedDir = p.getString(key) ?? "/root/bot-$slot";
    if (mounted) {
      setState(() {
        activeSlot = slot;
        baseDir = savedDir;
        currentDir = savedDir;
        showFiles = false;
        editingFilePath = null;
      });
    }
    if (!initial) _appendLog("\n🔄 Beralih ke Slot Bot $slot ($savedDir)\n");
    await _pingAndStatus();
  }

  void _appendLog(String text) {
    if (!mounted) return;
    setState(() => out += text);
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<SSHClient?> _ssh() async {
    try {
      final sock = await SSHSocket.connect(
        widget.s['ip'],
        int.parse(widget.s['port']),
        timeout: const Duration(seconds: 10),
      );
      return SSHClient(
        sock,
        username: widget.s['usn'],
        onPasswordRequest: () => widget.s['pw'],
      );
    } catch (e) {
      _appendLog("❌ Gagal koneksi SSH: $e\n");
      return null;
    }
  }

  Future<void> _pingAndStatus() async {
    final c = await _ssh();
    if (c != null) {
      try {
        const checkCmd = '''
mkdir -p /tmp/lo && touch /tmp/lo/apk
echo "ONLINE:\$(ls -1 /tmp/lo | wc -l)"
SCREENS=\$(screen -list 2>/dev/null)
for i in 1 2 3 4 5; do
  if echo "\$SCREENS" | grep -q "\\.bot\$i[[:space:]]"; then echo "SLOT\$i:ON"; else echo "SLOT\$i:OFF"; fi
done
''';
        final r = await c.run(checkCmd);
        final lines = utf8.decode(r).trim().split('\n');
        for (final line in lines) {
          if (line.startsWith('ONLINE:')) {
            final n = int.tryParse(line.substring(7).trim());
            if (n != null && mounted) setState(() => online = n);
          } else if (line.startsWith('SLOT')) {
            final idx = int.tryParse(line.substring(4, 5));
            if (idx != null && mounted) {
              setState(() => slotStatus[idx] = line.endsWith(':ON'));
            }
          }
        }
      } finally {
        c.close();
      }
    }
  }

  Future<void> _setPinnedDir(String dirPath) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('dir_${widget.s['ip']}_slot$activeSlot', dirPath);
    if (mounted) {
      setState(() {
        baseDir = dirPath;
        currentDir = dirPath;
      });
    }
    _appendLog("📌 Folder utama Bot $activeSlot dikunci ke: $dirPath\n");
  }
  Future<void> _setupNodeEnv() async {
    if (isBusy) return;
    setState(() => isBusy = true);
    _appendLog("\n⚙️ Memulai instalasi Node.js v20 LTS, Screen & Unzip...\n");
    final c = await _ssh();
    if (c != null) {
      try {
        const setupCmd = '''
export DEBIAN_FRONTEND=noninteractive
apt-get update -y >/dev/null 2>&1
apt-get install -y curl screen unzip ca-certificates gnupg >/dev/null 2>&1
if ! command -v node >/dev/null 2>&1; then
  curl -fsSL https://nodesource.com | bash - >/dev/null 2>&1
  apt-get install -y nodejs >/dev/null 2>&1
fi
echo "✅ Node.js: \$(node -v 2>/dev/null || echo 'Gagal')"
echo "✅ NPM    : \$(npm -v 2>/dev/null || echo 'Gagal')"
''';
        final r = await c.run(setupCmd);
        _appendLog("${utf8.decode(r, allowMalformed: true).trim()}\n");
      } catch (e) {
        _appendLog("❌ Gagal setup environment: $e\n");
      } finally {
        c.close();
      }
    }
    if (mounted) setState(() => isBusy = false);
  }

  Future<void> _startNodeBot() async {
    if (isBusy) return;
    setState(() => isBusy = true);
    _appendLog(
      "\n▶ [Bot $activeSlot] Memeriksa Node.js & file utama di $currentDir...\n",
    );
    final c = await _ssh();
    if (c != null) {
      try {
        final findScript = '''
$_nodeEnv
NODE_BIN=\$(command -v node)
if [ -z "\$NODE_BIN" ]; then echo "ERR_NO_NODE"; exit 0; fi
mkdir -p "$currentDir"
PKG=\$(find "$currentDir" -maxdepth 3 -not -path '*/node_modules/*' -name "package.json" | head -n 1)
if [ -n "\$PKG" ]; then
  PKG_DIR=\$(dirname "\$PKG")
  MAIN_FILE=\$("\$NODE_BIN" -e "try{console.log(require('\$PKG').main||'')}catch(e){}" 2>/dev/null)
  if [ -n "\$MAIN_FILE" ] && [ -f "\$PKG_DIR/\$MAIN_FILE" ]; then echo "OK|\$NODE_BIN|\$PKG_DIR|\$MAIN_FILE"; exit 0; fi
fi
TARGET=\$(find "$currentDir" -maxdepth 3 -not -path '*/node_modules/*' \\( -name "index.js" -o -name "main.js" -o -name "bot.js" -o -name "app.js" -o -name "server.js" \\) | head -n 1)
if [ -z "\$TARGET" ]; then echo "ERR_NO_FILE"; else echo "OK|\$NODE_BIN|\$(dirname "\$TARGET")|\$(basename "\$TARGET")"; fi
''';
        final resFind = await c.run(findScript);
        final info = utf8.decode(resFind, allowMalformed: true).trim();
        if (info == "ERR_NO_NODE") {
          _appendLog(
            "❌ Node.js belum terpasang! Klik /setup untuk menginstal otomatis.\n",
          );
        } else if (!info.startsWith("OK|")) {
          _appendLog(
            "⚠️ File utama Node.js (index.js) tidak ditemukan di $currentDir.\n",
          );
        } else {
          final parts = info.split('|');
          final nodeBin = parts[1];
          final workDir = parts[2];
          final fileName = parts[3];
          if (mounted) setState(() => currentDir = workDir);
          final runCmd = '''
screen -S $_screenName -X quit >/dev/null 2>&1 || true
cd "$workDir" || exit 1
rm -f "$_logPath"
screen -dmS $_screenName bash -c '"$nodeBin" "$fileName" > "$_logPath" 2>&1'
sleep 2
if screen -list 2>/dev/null | grep -q "\\.$_screenName[[:space:]]"; then
  echo "STATUS_ON"
  echo "✅ Bot $activeSlot ($fileName) AKTIF & BERJALAN!"
else
  echo "STATUS_OFF"
  echo "⚠️ Bot $activeSlot berhenti. Isi $_logPath:"
  tail -n 15 "$_logPath" 2>/dev/null
fi
''';
          final runRes = await c.run(runCmd);
          final outStr = utf8.decode(runRes, allowMalformed: true).trim();
          if (mounted) {
            setState(() => slotStatus[activeSlot] = outStr.contains("STATUS_ON"));
          }
          _appendLog(
            "${outStr.replaceAll("STATUS_ON\n", "").replaceAll("STATUS_OFF\n", "")}\n",
          );
        }
      } finally {
        c.close();
      }
    }
    if (mounted) setState(() => isBusy = false);
  }
  Future<void> _showCreateFileDialog() async {
    final nameCtrl = TextEditingController();
    final fileName = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          "Buat File Baru (Bot $activeSlot)",
          style: biStyle(size: 15, color: textDark),
        ),
        content: TextField(
          controller: nameCtrl,
          autofocus: true,
          style: biStyle(size: 13),
          decoration: InputDecoration(
            hintText: "Contoh: .env atau config.js",
            hintStyle: biStyle(size: 12, color: textMuted),
            filled: true,
            fillColor: bgApp,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text("Batal", style: biStyle(size: 12, color: redPrimary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: bluePrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, nameCtrl.text.trim()),
            child: Text("Buat", style: biStyle(size: 12, color: Colors.white)),
          ),
        ],
      ),
    );
    if (fileName != null && fileName.isNotEmpty) {
      if (mounted) {
        setState(() {
          showFiles = true;
          editingFilePath = "$currentDir/$fileName";
          editingFileName = fileName;
          fileEditorCtrl.text = "";
        });
      }
      _appendLog("📝 Siap menulis file baru: $fileName\n");
    }
  }

  Future<void> _deleteRemoteItem(String targetPath, String labelName) async {
    if (isBusy) return;
    setState(() => isBusy = true);
    _appendLog("\n🗑 Menghapus $labelName...\n");
    final c = await _ssh();
    if (c != null) {
      try {
        await c.run('rm -rf "$targetPath"');
        _appendLog("✅ $labelName berhasil dihapus.\n");
      } finally {
        c.close();
      }
    }
    if (mounted) {
      setState(() {
        isBusy = false;
        editingFilePath = null;
      });
    }
    await _listBotFiles(currentDir);
  }
  Future<void> _handleCommandInput(String rawInput) async {
    final text = rawInput.trim();
    if (text.isEmpty || isBusy) return;
    final lower = text.toLowerCase();

    if (lower == '/help' || lower == 'help') {
      _appendLog(
        "\n📌 PERINTAH PRO (BOT $activeSlot): /start, /stop, /restart, /install, /setup, /files, /newfile, /unzip, /log, /spek, /clean\n",
      );
      return;
    }
    if (lower == '/spek' || lower == 'spek') {
      await _checkSpecs();
      return;
    }
    if (lower == '/setup') {
      await _setupNodeEnv();
      return;
    }
    if (lower == '/newfile') {
      await _showCreateFileDialog();
      return;
    }
    if (lower == '/files' || lower == 'files' || lower == '/ls') {
      await _listBotFiles(currentDir);
      return;
    }
    if (lower.startsWith('/edit ')) {
      final targetFile = text.substring(6).trim();
      if (targetFile.isNotEmpty) await _openFileToEdit(targetFile);
      return;
    }
    if (lower == '/start' || lower == '/restart') {
      await _startNodeBot();
      return;
    }
    if (lower == '/stop') {
      await _exec(
        "screen -S $_screenName -X quit >/dev/null 2>&1 && echo '🛑 Bot $activeSlot dihentikan.'",
        label: "/stop",
      );
      if (mounted) setState(() => slotStatus[activeSlot] = false);
      return;
    }
    if (lower == '/install') {
      await _exec(
        '$_nodeEnv mkdir -p "$currentDir" && PKG=\$(find "$currentDir" -maxdepth 3 -not -path "*/node_modules/*" -name "package.json" | head -n 1); if [ -n "\$PKG" ]; then cd "\$(dirname "\$PKG")" && npm install --no-audit --no-fund 2>&1 && echo "✅ npm install selesai!"; else echo "⚠️ package.json tidak ditemukan"; fi',
        label: "/install",
      );
      return;
    }
    if (lower == '/unzip') {
      await _exec(
        'mkdir -p "$currentDir" && cd "$currentDir" && unzip -o "*.zip" 2>&1 && rm -f *.zip && echo "📦 ZIP dibongkar!"',
        label: "/unzip",
      );
      await _listBotFiles(currentDir);
      return;
    }
    if (lower == '/log') {
      await _exec(
        "if [ -f $_logPath ]; then tail -n 35 $_logPath; else echo '⚠️ Log kosong.'; fi",
        label: "/log",
      );
      return;
    }
    if (lower == '/clean') {
      await _exec(
        "rm -f $_logPath && echo '🧹 Log Bot $activeSlot dibersihkan!'",
        label: "/clean",
      );
      return;
    }
    await _exec(
      '$_nodeEnv mkdir -p "$currentDir" && cd "$currentDir" && $text 2>&1',
      label: text,
    );
  }

  Future<void> _exec(String q, {String? label}) async {
    if (isBusy) return;
    setState(() => isBusy = true);
    _appendLog("\n\$ ${label ?? q}\n");
    final c = await _ssh();
    if (c != null) {
      try {
        final r = await c.run(q);
        final res = utf8.decode(r, allowMalformed: true).trim();
        _appendLog("${res.isEmpty ? '(Selesai tanpa output)' : res}\n");
      } catch (e) {
        _appendLog("❌ Error: $e\n");
      } finally {
        c.close();
      }
    }
    if (mounted) setState(() => isBusy = false);
  }
  Future<void> _listBotFiles([String? targetDir]) async {
    if (isBusy) return;
    final dirToOpen = targetDir ?? currentDir;
    setState(() => isBusy = true);
    final c = await _ssh();
    if (c != null) {
      try {
        await c.run('mkdir -p "$dirToOpen"');
        final r = await c.run(
          'cd "$dirToOpen" && for f in * .*; do [ "\$f" = "*" ] || [ "\$f" = ".*" ] || [ "\$f" = "." ] || [ "\$f" = ".." ] && continue; [ "\$f" = "node_modules" ] && echo "D:node_modules" && continue; [ -d "\$f" ] && echo "D:\$f" || echo "F:\$f"; done',
        );
        final raw = utf8.decode(r, allowMalformed: true).trim();
        final List<Map<String, String>> items = [];
        if (raw.isNotEmpty) {
          for (final line in raw.split('\n')) {
            if (line.startsWith('D:')) {
              items.add({'type': 'dir', 'name': line.substring(2).trim()});
            } else if (line.startsWith('F:')) {
              items.add({'type': 'file', 'name': line.substring(2).trim()});
            }
          }
        }
        if (mounted) {
          setState(() {
            currentDir = dirToOpen;
            dirItems = items;
            showFiles = true;
            editingFilePath = null;
          });
        }
      } finally {
        c.close();
      }
    }
    if (mounted) setState(() => isBusy = false);
  }

  Future<void> _openFileToEdit(String fileName) async {
    if (isBusy) return;
    final fullPath = "$currentDir/$fileName";
    setState(() => isBusy = true);
    final c = await _ssh();
    if (c != null) {
      try {
        final r = await c.run('head -c 153600 "$fullPath" 2>&1');
        if (mounted) {
          setState(() {
            showFiles = true;
            editingFilePath = fullPath;
            editingFileName = fileName;
            fileEditorCtrl.text = utf8.decode(r, allowMalformed: true);
          });
        }
      } finally {
        c.close();
      }
    }
    if (mounted) setState(() => isBusy = false);
  }

  Future<void> _saveEditedFile() async {
    if (isBusy || editingFilePath == null) return;
    setState(() => isBusy = true);
    final c = await _ssh();
    if (c != null) {
      try {
        final b64 = base64Encode(utf8.encode(fileEditorCtrl.text));
        await c.run('echo "$b64" | base64 -d > "$editingFilePath"');
        _appendLog("✅ File $editingFileName berhasil disimpan!\n");
      } finally {
        c.close();
      }
    }
    if (mounted) setState(() => isBusy = false);
    await _listBotFiles(currentDir);
  }
  Future<void> _checkSpecs() async {
    if (isBusy) return;
    setState(() => isBusy = true);
    final c = await _ssh();
    if (c != null) {
      try {
        const specCmd = '''
echo "OS:\$(grep -E '^PRETTY_NAME=' /etc/os-release | cut -d= -f2 | tr -d '"')"
echo "KERNEL:\$(uname -r)"
echo "CPU:\$(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | xargs) (\$(nproc) Core)"
echo "RAM:\$(free -m | awk '/Mem:/ {printf "%d MB / %d MB (%.0f%%)", \$3, \$2, \$3/\$2*100}')"
echo "RAMPCT:\$(free -m | awk '/Mem:/ {printf "%.2f", \$3/\$2}')"
echo "DISK:\$(df -h / | awk 'NR==2 {printf "%s / %s (%s)", \$3, \$2, \$5}')"
echo "DISKPCT:\$(df / | awk 'NR==2 {gsub("%","",\$5); printf "%.2f", \$5/100}')"
echo "UPTIME:\$(uptime -p | sed 's/up //')"
echo "HOST:\$(hostname)"
''';
        final r = await c.run(specCmd);
        final Map<String, dynamic> parsed = {};
        for (final line in utf8.decode(r, allowMalformed: true).trim().split('\n')) {
          final idx = line.indexOf(':');
          if (idx != -1) {
            final key = line.substring(0, idx).trim();
            final val = line.substring(idx + 1).trim();
            parsed[key] = (key == 'RAMPCT' || key == 'DISKPCT')
                ? (double.tryParse(val) ?? 0.0).clamp(0.0, 1.0)
                : (val.isEmpty ? "-" : val);
          }
        }
        if (mounted) setState(() => vpsSpecs = parsed);
      } finally {
        c.close();
      }
    }
    if (mounted) setState(() => isBusy = false);
  }

  /// Tetap mempertahankan FilePicker.pickFiles() sesuai konfigurasi GitHub Anda
  Future<void> _upload() async {
    if (isBusy) return;
    final p = await FilePicker.pickFiles();
    if (p.isEmpty || p.single.path == null) return;

    setState(() => isBusy = true);
    final f = File(p.single.path!);
    final name = p.single.name;
    _appendLog("\n⏳ [Bot $activeSlot] Mengunggah $name ke $currentDir...\n");

    final c = await _ssh();
    if (c != null) {
      try {
        await c.run('mkdir -p "$currentDir"');
        final sftp = await c.sftp();
        final rf = await sftp.open(
          "$currentDir/$name",
          mode: SftpFileOpenMode.create |
              SftpFileOpenMode.write |
              SftpFileOpenMode.truncate,
        );
        await rf.write(f.openRead().cast());
        await rf.close();
        if (name.endsWith(".zip")) {
          await c.run(
            'cd "$currentDir" && unzip -o "$name" 2>&1 && rm -f "$name"',
          );
          _appendLog("📦 Ekstrak ZIP selesai! Membuka daftar file...\n");
        } else {
          _appendLog("✅ Upload $name selesai!\n");
        }
      } catch (e) {
        _appendLog("❌ Gagal upload: $e\n");
      } finally {
        c.close();
      }
    }
    if (mounted) setState(() => isBusy = false);
    await _listBotFiles(currentDir);
  }
  Widget _buildSpecRow(String label, String? value, {double? progress}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 88,
                child: Text(label, style: biStyle(size: 11.5, color: textMuted)),
              ),
              Text(": ", style: biStyle(size: 12, color: textDark)),
              Expanded(
                child: Text(
                  value ?? "-",
                  style: biStyle(size: 12, color: textDark),
                ),
              ),
            ],
          ),
          if (progress != null) ...[
            const SizedBox(height: 5),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 7,
                backgroundColor: blueLight,
                color: progress > 0.85 ? redPrimary : bluePrimary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSpecCard() {
    if (vpsSpecs == null) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: bluePrimary.withOpacity(0.35), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  "📊 𝙎𝙋𝙀𝙎𝙄𝙁𝙄𝙆𝘼𝙎𝙄 𝙎𝙀𝙍𝙑𝙀𝙍 𝙑𝙋𝙎",
                  style: biStyle(size: 13, color: blueDeep),
                ),
              ),
              GestureDetector(
                onTap: () => setState(() => vpsSpecs = null),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: redLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    "✕ Tutup",
                    style: biStyle(size: 11, color: redPrimary),
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 16, thickness: 1, color: borderSoft),
          _buildSpecRow(
            "IP / Host",
            "${widget.s['ip']} (${vpsSpecs!['HOST']})",
          ),
          _buildSpecRow("Sistem OS", vpsSpecs!['OS']),
          _buildSpecRow("Kernel", vpsSpecs!['KERNEL']),
          _buildSpecRow("Processor", vpsSpecs!['CPU']),
          _buildSpecRow(
            "Memori RAM",
            vpsSpecs!['RAM'],
            progress: vpsSpecs!['RAMPCT'] as double?,
          ),
          _buildSpecRow(
            "Penyimpanan",
            vpsSpecs!['DISK'],
            progress: vpsSpecs!['DISKPCT'] as double?,
          ),
          _buildSpecRow("Uptime", vpsSpecs!['UPTIME']),
        ],
      ),
    );
  }
  Widget _buildFileManagerCard() {
    if (!showFiles) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: greenWa.withOpacity(0.4), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  editingFilePath != null
                      ? "✏️ 𝙀𝘿𝙄𝙏: $editingFileName"
                      : "📂 𝘽𝙊𝙏 $activeSlot: $currentDir",
                  style: biStyle(size: 12.5, color: greenWa),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (editingFilePath != null)
                GestureDetector(
                  onTap: () => setState(() => editingFilePath = null),
                  child: Text(
                    "⬅ Kembali  ",
                    style: biStyle(size: 11, color: bluePrimary),
                  ),
                )
              else if (currentDir != "/root" && currentDir != "/")
                GestureDetector(
                  onTap: () => _listBotFiles(
                    currentDir.substring(0, currentDir.lastIndexOf('/')),
                  ),
                  child: Text(
                    "⬆ Naik  ",
                    style: biStyle(size: 11, color: bluePrimary),
                  ),
                ),
              GestureDetector(
                onTap: () => setState(() {
                  showFiles = false;
                  editingFilePath = null;
                }),
                child: Text(
                  "✕ Tutup",
                  style: biStyle(size: 11, color: redPrimary),
                ),
              ),
            ],
          ),
          const Divider(height: 16, thickness: 1, color: borderSoft),
          if (editingFilePath != null) ...[
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: fileEditorCtrl,
                maxLines: 12,
                style: const TextStyle(
                  color: Color(0xFFE2E8F0),
                  fontFamily: 'monospace',
                  fontSize: 11.5,
                ),
                decoration: const InputDecoration(
                  contentPadding: EdgeInsets.all(12),
                  border: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Btn3D(
                    "💾 𝙎𝙄𝙈𝙋𝘼𝙉 𝙆𝙀 𝙑𝙋𝙎",
                    greenWa,
                    Colors.white,
                    isBusy ? null : _saveEditedFile,
                  ),
                ),
                const SizedBox(width: 6),
                Btn3D(
                  "🗑 Hapus",
                  redPrimary,
                  Colors.white,
                  isBusy
                      ? null
                      : () => _deleteRemoteItem(
                            editingFilePath!,
                            editingFileName ?? "file",
                          ),
                ),
                const SizedBox(width: 6),
                Btn3D(
                  "Batal",
                  redLight,
                  redPrimary,
                  () => setState(() => editingFilePath = null),
                ),
              ],
            ),
          ] else ...[
            Row(
              children: [
                Btn3D(
                  "+ File Baru",
                  blueLight,
                  blueDeep,
                  isBusy ? null : _showCreateFileDialog,
                ),
                const SizedBox(width: 8),
                if (currentDir != baseDir)
                  Btn3D(
                    "📌 Kunci Folder Ini",
                    amberSoft,
                    textDark,
                    isBusy ? null : () => _setPinnedDir(currentDir),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            if (dirItems.isEmpty)
              Text(
                "Folder kosong. Upload file/ZIP bot atau klik '+ File Baru'.",
                style: biStyle(size: 12, color: textMuted),
              )
            else
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: dirItems.map((item) {
                  final isDir = item['type'] == 'dir';
                  final name = item['name']!;
                  return Btn3D(
                    "${isDir ? '📁' : '📄'} $name",
                    isDir ? amberSoft : blueLight,
                    isDir ? textDark : blueDeep,
                    isBusy
                        ? null
                        : () => isDir
                            ? _listBotFiles("$currentDir/$name")
                            : _openFileToEdit(name),
                  );
                }).toList(),
              ),
          ],
        ],
      ),
    );
  }
  Widget _buildSlashShortcuts() {
    if (!showSlashMenu) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(top: 10, bottom: 8),
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: slashCommands.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (context, i) {
          final item = slashCommands[i];
          return GestureDetector(
            onTap: isBusy ? null : () => _handleCommandInput(item['cmd']!),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFEF3C7), Color(0xFFFDE68A)],
                ),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: accentAmber.withOpacity(0.4)),
              ),
              child: Text(
                item['cmd']!,
                style: biStyle(size: 11.5, color: textDark),
              ),
            ),
          );
        },
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    final isCurrentOn = slotStatus[activeSlot] ?? false;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [bgApp, bgAppBottom],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(14),
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: LiveClockBadge(),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: greenLight,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: greenWa.withOpacity(0.3)),
                    ),
                    child: Text(
                      "👥 $online ONLINE",
                      style: biStyle(size: 10.5, color: greenWa),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "𝙑𝙋𝙎 & 𝙈𝙐𝙇𝙏𝙄-𝘽𝙊𝙏 𝙇𝘼𝙐𝙉𝘾𝙃𝙀𝙍",
                          style: biStyle(size: 15.5, color: textDark),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          isCurrentOn
                              ? "🟢 𝘽𝙊𝙏 $activeSlot 𝘼𝙆𝙏𝙄𝙁 • ${widget.s['ip']}"
                              : "🔴 𝘽𝙊𝙏 $activeSlot 𝙈𝘼𝙏𝙄 • ${widget.s['ip']}",
                          style: biStyle(
                            size: 11,
                            color: isCurrentOn ? greenWa : redPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Btn3D(
                    "ℹ",
                    blueLight,
                    blueDeep,
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SettingsPage()),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Btn3D(
                    "Logout",
                    redLight,
                    redPrimary,
                    () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const AuthScreen()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [1, 2, 3, 4, 5].map((slot) {
                    final selected = activeSlot == slot;
                    final running = slotStatus[slot] ?? false;
                    return Padding(
                      padding: const EdgeInsets.only(right: 7),
                      child: Btn3D(
                        "${running ? '🟢' : '⚪'} Bot $slot",
                        selected ? bluePrimary : bgCard,
                        selected ? Colors.white : textDark,
                        isBusy ? null : () => _switchSlot(slot),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: bgCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderSoft),
                ),
                child: Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    Btn3D(
                      "▶ Start Bot $activeSlot",
                      bluePrimary,
                      Colors.white,
                      isBusy ? null : _startNodeBot,
                    ),
                    Btn3D(
                      "⏹ Stop Bot $activeSlot",
                      redPrimary,
                      Colors.white,
                      isBusy ? null : () => _handleCommandInput('/stop'),
                    ),
                    Btn3D(
                      "📦 Install",
                      amberSoft,
                      textDark,
                      isBusy ? null : () => _handleCommandInput('/install'),
                    ),
                    Btn3D(
                      "🖥 Cek Spek",
                      amberSoft,
                      textDark,
                      isBusy ? null : _checkSpecs,
                    ),
                    Btn3D(
                      "📂 File Bot",
                      greenLight,
                      greenWa,
                      isBusy ? null : () => _listBotFiles(currentDir),
                    ),
                    Btn3D(
                      "📜 Log",
                      blueLight,
                      blueDeep,
                      isBusy ? null : () => _handleCommandInput('/log'),
                    ),
                    Btn3D(
                      "📁 Upload",
                      bluePrimary,
                      Colors.white,
                      isBusy ? null : _upload,
                    ),
                    Btn3D(
                      "📊 Monitor Slot",
                      amberSoft,
                      textDark,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BotMonitorPage(
                            slotStatus: slotStatus,
                            vpsIp: widget.s['ip'],
                          ),
                        ),
                      ),
                    ),
                    Btn3D(
                      "📋 Salin",
                      blueLight,
                      blueDeep,
                      () {
                        Clipboard.setData(ClipboardData(text: out));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              "Output terminal disalin!",
                              style: biStyle(size: 12, color: Colors.white),
                            ),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    ),
                    Btn3D(
                      "🧹 Clear",
                      redLight,
                      redPrimary,
                      () => setState(() {
                        out = "";
                        vpsSpecs = null;
                      }),
                    ),
                  ],
                ),
              ),
              if (isBusy) ...[
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: const LinearProgressIndicator(
                    minHeight: 5,
                    backgroundColor: blueLight,
                    color: bluePrimary,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              _buildSpecCard(),
              _buildFileManagerCard(),
              Container(
                height: 205,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(16),
                  border:
                      Border.all(color: const Color(0xFF1E293B), width: 1.5),
                ),
                child: SingleChildScrollView(
                  controller: _scrollCtrl,
                  child: SelectableText(
                    out,
                    style: const TextStyle(
                      color: Color(0xFF34D399),
                      fontFamily: 'monospace',
                      fontSize: 11.5,
                      height: 1.4,
                    ),
                  ),
                ),
              ),
              _buildSlashShortcuts(),
              Row(
                children: [
                  Btn3D(
                    "/",
                    amberSoft,
                    textDark,
                    () {
                      setState(() => showSlashMenu = !showSlashMenu);
                      if (cmd.text.isEmpty) {
                        cmd.text = "/";
                        cmd.selection = TextSelection.fromPosition(
                          TextPosition(offset: cmd.text.length),
                        );
                      }
                    },
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: bgCard,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: borderSoft),
                      ),
                      child: TextField(
                        controller: cmd,
                        style: biStyle(size: 12.5, color: textDark),
                        onSubmitted: (v) {
                          if (v.trim().isNotEmpty && !isBusy) {
                            _handleCommandInput(v);
                            cmd.clear();
                          }
                        },
                        decoration: InputDecoration(
                          hintText: "𝙏𝙮𝙥𝙚 𝙨𝙤𝙢𝙚𝙩𝙝𝙞𝙣𝙜 𝙩𝙤 𝙨𝙩𝙖𝙧𝙩...",
                          hintStyle: biStyle(size: 12, color: textMuted),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Btn3D(
                    "Kirim",
                    bluePrimary,
                    Colors.white,
                    isBusy
                        ? null
                        : () {
                            if (cmd.text.trim().isNotEmpty) {
                              _handleCommandInput(cmd.text);
                              cmd.clear();
                            }
                          },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
