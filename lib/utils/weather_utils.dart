import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class WeatherUtils {
  WeatherUtils._();

  static String getEmoji(String icon) {
    final code = icon.replaceAll('d', '').replaceAll('n', '');
    switch (code) {
      case '01': return icon.endsWith('n') ? '🌙' : '☀️';
      case '02': return '⛅';
      case '03': return '🌤';
      case '04': return '☁️';
      case '09': return '🌧';
      case '10': return '🌦';
      case '11': return '⛈';
      case '13': return '❄️';
      case '50': return '🌫';
      default:   return '🌡';
    }
  }

  static List<Color> getGradient(String icon) {
    if (icon.endsWith('n')) {
      return [const Color(0xFF0D1B2A), const Color(0xFF1B2A4A), const Color(0xFF0D1B2A)];
    }
    if (icon.startsWith('01')) {
      return [const Color(0xFF1a1a2e), const Color(0xFF0f3460), const Color(0xFF16213e)];
    }
    if (icon.startsWith('10') || icon.startsWith('09')) {
      return [const Color(0xFF1B2838), const Color(0xFF1A237E), const Color(0xFF0D1B2A)];
    }
    if (icon.startsWith('11')) {
      return [const Color(0xFF212121), const Color(0xFF311B92), const Color(0xFF1A237E)];
    }
    return [const Color(0xFF0f0c29), const Color(0xFF302b63), const Color(0xFF24243e)];
  }

  static Color getBlobColor1(String icon) {
    if (icon.startsWith('01')) return const Color(0xFFF59E0B).withOpacity(0.3);
    if (icon.startsWith('10') || icon.startsWith('09')) return const Color(0xFF06B6D4).withOpacity(0.3);
    return const Color(0xFF6C63FF).withOpacity(0.35);
  }

  static Color getBlobColor2(String icon) {
    if (icon.startsWith('01')) return const Color(0xFFEF4444).withOpacity(0.2);
    return const Color(0xFF06B6D4).withOpacity(0.25);
  }

  static String formatDate(DateTime dt) =>
      DateFormat('EEE d MMM · HH:mm', 'fr_FR').format(dt);

  static String capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}