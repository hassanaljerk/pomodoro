import 'package:flutter/material.dart';

/// ألوان FocusFlow (داكن / فاتح)
class FF {
  final bool dark;
  const FF(this.dark);

  Color get bg => dark ? const Color(0xFF0A0920) : const Color(0xFFF3F0FF);
  Color get card => dark ? const Color(0xFF14123A) : Colors.white;
  Color get card2 => dark ? const Color(0xFF1D1A4A) : const Color(0xFFEBE6FF);
  Color get primary => const Color(0xFF6D3CF2);
  Color get primaryLight => const Color(0xFF9B7BFF);
  Color get text => dark ? Colors.white : const Color(0xFF1A1740);
  Color get sub => dark ? const Color(0xFF9A98C4) : const Color(0xFF6B6896);
  Color get border => dark ? const Color(0xFF2B2866) : const Color(0xFFDDD5FF);
  Color get green => const Color(0xFF34D399);
  Color get red => const Color(0xFFEF4A6A);
  Color get gold => const Color(0xFFF5B83D);
  Color get teal => const Color(0xFF2DD4BF);

  LinearGradient get bgGradient => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: dark
            ? const [Color(0xFF1B1050), Color(0xFF0A0920), Color(0xFF090818)]
            : const [Color(0xFFE6DEFF), Color(0xFFF3F0FF), Color(0xFFF8F6FF)],
      );

  LinearGradient get primaryGradient => const LinearGradient(
        colors: [Color(0xFF6D3CF2), Color(0xFF8A5CFF)],
      );
}

/// يتحكم بالوضع الفاتح/الداكن
final ValueNotifier<bool> ffDarkMode = ValueNotifier<bool>(true);
