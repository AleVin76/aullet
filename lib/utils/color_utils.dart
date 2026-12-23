import 'package:flutter/material.dart';

/// Converte una stringa esadecimale "AARRGGBB" o "RRGGBB" (con o senza '#')
/// in un [Color]. In caso di stringa non valida restituisce grigio.
Color parseHexColor(String hexString) {
  final clean = hexString.replaceFirst('#', '').replaceFirst('0x', '');
  final buffer = StringBuffer();
  if (clean.length == 6) buffer.write('FF');
  buffer.write(clean);
  final value = int.tryParse(buffer.toString(), radix: 16);
  return value == null ? Colors.grey : Color(value);
}

/// Converte un [Color] nella stringa "AARRGGBB" salvata nel database.
String colorToHex(Color color) =>
    color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase();
