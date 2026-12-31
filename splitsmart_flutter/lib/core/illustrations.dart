import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Custom Neo-Brutalist SVG illustrations matching the SplitSmart PDF.
class AppIllustrations {
  /// Exact SplitSmart split-ribbon receipt logo from PDF Pages 1, 2, 3.
  static Widget splitSmartLogo({double size = 120}) => SvgPicture.string(
        '''
<svg viewBox="0 0 120 140" fill="none" xmlns="http://www.w3.org/2000/svg">
  <path d="M22 14H98V122L81 107L64 122V86H56V122L39 107L22 122V14Z" fill="#FFFFFF" stroke="#0B302E" stroke-width="5" stroke-linejoin="round"/>
  <path d="M24.5 86H53.5V116L39 103.5L24.5 116V86Z" fill="#F85A4B"/>
  <path d="M66.5 86H95.5V116L81 103.5L66.5 116V86Z" fill="#E6C896"/>
  <rect x="38" y="34" width="44" height="6" fill="#0B302E"/>
  <rect x="38" y="52" width="44" height="6" fill="#0B302E"/>
</svg>
''',
        width: size,
        height: size * 1.15,
      );

  /// Exact Scan Receipt SVG from PDF Page 6 (receipt + dashed coral line + gold `+` badge).
  static Widget receiptScanner({double size = 110}) => SvgPicture.string(
        '''
<svg viewBox="0 0 120 120" fill="none" xmlns="http://www.w3.org/2000/svg">
  <path d="M30 18H82V96L73 88L64 96L56 88L47 96L38 88L30 96V18Z" fill="#FFFFFF" stroke="#0B302E" stroke-width="3.5" stroke-linejoin="round"/>
  <rect x="42" y="34" width="28" height="4.5" fill="#0B302E"/>
  <rect x="42" y="47" width="22" height="4.5" fill="#0B302E"/>
  <rect x="42" y="72" width="18" height="4.5" fill="#0B302E"/>
  <path d="M20 60H96" stroke="#F85A4B" stroke-width="3.5" stroke-dasharray="6 5"/>
  <rect x="70" y="10" width="26" height="26" fill="#E6C896" stroke="#0B302E" stroke-width="3"/>
  <path d="M83 17V29M77 23H89" stroke="#0B302E" stroke-width="3" stroke-linecap="square"/>
</svg>
''',
        width: size,
        height: size,
      );

  static Widget emptyGroups({double size = 100}) => SvgPicture.string(
        '''
<svg viewBox="0 0 120 120" fill="none" xmlns="http://www.w3.org/2000/svg">
  <rect x="18" y="24" width="84" height="72" fill="#F2E8D5" stroke="#0B302E" stroke-width="3.5"/>
  <rect x="34" y="42" width="20" height="20" fill="#E6C896" stroke="#0B302E" stroke-width="3"/>
  <rect x="66" y="42" width="20" height="20" fill="#F85A4B" stroke="#0B302E" stroke-width="3"/>
  <rect x="34" y="72" width="52" height="8" fill="#0B302E"/>
</svg>
''',
        width: size,
        height: size,
      );

  static Widget allSettled({double size = 80}) => SvgPicture.string(
        '''
<svg viewBox="0 0 100 100" fill="none" xmlns="http://www.w3.org/2000/svg">
  <rect x="16" y="16" width="68" height="68" fill="#E6C896" stroke="#0B302E" stroke-width="4"/>
  <path d="M32 50L44 62L68 38" stroke="#0B302E" stroke-width="6" stroke-linecap="square" stroke-linejoin="miter"/>
</svg>
''',
        width: size,
        height: size,
      );

  /// Relatable Voice AI Agent microphone SVG.
  static Widget voiceAgent({double size = 76}) => SvgPicture.string(
        '''
<svg viewBox="0 0 100 100" fill="none" xmlns="http://www.w3.org/2000/svg">
  <rect x="12" y="12" width="76" height="76" fill="#E6C896" stroke="#0B302E" stroke-width="3.5"/>
  <rect x="40" y="24" width="20" height="32" rx="10" fill="#F85A4B" stroke="#0B302E" stroke-width="3.2"/>
  <path d="M30 48C30 59.0457 38.9543 68 50 68C61.0457 68 70 59.0457 70 48" stroke="#0B302E" stroke-width="3.5" stroke-linecap="square"/>
  <path d="M50 68V78M38 78H62" stroke="#0B302E" stroke-width="3.5" stroke-linecap="square"/>
</svg>
''',
        width: size,
        height: size,
      );

  /// Relatable Group Wallet/Trip badge SVG.
  static Widget groupWallet({double size = 44}) => SvgPicture.string(
        '''
<svg viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg">
  <rect x="8" y="14" width="48" height="38" fill="#E6C896" stroke="#0B302E" stroke-width="3"/>
  <rect x="34" y="26" width="22" height="14" fill="#F85A4B" stroke="#0B302E" stroke-width="2.6"/>
  <circle cx="42" cy="33" r="2.8" fill="#0B302E"/>
</svg>
''',
        width: size,
        height: size,
      );

  /// Relatable Activity Ledger SVG.
  static Widget activityLedger({double size = 42}) => SvgPicture.string(
        '''
<svg viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg">
  <rect x="12" y="10" width="40" height="44" fill="#FFFFFF" stroke="#0B302E" stroke-width="3"/>
  <rect x="20" y="20" width="24" height="4" fill="#0B302E"/>
  <rect x="20" y="30" width="18" height="4" fill="#F85A4B"/>
  <rect x="20" y="40" width="20" height="4" fill="#E6C896"/>
</svg>
''',
        width: size,
        height: size,
      );
}
