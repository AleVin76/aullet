import 'package:aullet/utils/color_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parseHexColor converte AARRGGBB e RRGGBB', () {
    expect(parseHexColor('FFE57373'), const Color(0xFFE57373));
    expect(parseHexColor('#E57373'), const Color(0xFFE57373));
    expect(colorToHex(const Color(0xFF64B5F6)), 'FF64B5F6');
  });
}
