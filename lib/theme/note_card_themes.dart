import 'package:flutter/material.dart';
import '../models/note.dart';

class NoteCardThemes extends ThemeExtension<NoteCardThemes> {
  final Map<NoteStyle, NoteCardStyle> styles;

  const NoteCardThemes({
    required this.styles,
  });

  static const NoteCardThemes light = NoteCardThemes(
    styles: {
      NoteStyle.primary: NoteCardStyle(
        backgroundColor: Color(0xFFE91E63),
        textColor: Colors.white,
        shadowColor: Color(0xFFE91E63),
        borderRadius: 12.0,
        elevation: 2.0,
      ),
      NoteStyle.secondary: NoteCardStyle(
        backgroundColor: Color(0xFFF06292),
        textColor: Colors.white,
        shadowColor: Color(0xFFF06292),
        borderRadius: 12.0,
        elevation: 2.0,
      ),
      NoteStyle.accent: NoteCardStyle(
        backgroundColor: Color(0xFFEC407A),
        textColor: Colors.white,
        shadowColor: Color(0xFFEC407A),
        borderRadius: 12.0,
        elevation: 2.0,
      ),
      NoteStyle.warning: NoteCardStyle(
        backgroundColor: Color(0xFFAB47BC),
        textColor: Colors.white,
        shadowColor: Color(0xFFAB47BC),
        borderRadius: 12.0,
        elevation: 2.0,
      ),
      NoteStyle.success: NoteCardStyle(
        backgroundColor: Color(0xFF8E24AA),
        textColor: Colors.white,
        shadowColor: Color(0xFF8E24AA),
        borderRadius: 12.0,
        elevation: 2.0,
      ),
    },
  );

  static const NoteCardThemes dark = NoteCardThemes(
    styles: {
      NoteStyle.primary: NoteCardStyle(
        backgroundColor: Color(0xFFE91E63),
        textColor: Colors.white,
        shadowColor: Color(0xFFE91E63),
        borderRadius: 12.0,
        elevation: 2.0,
      ),
      NoteStyle.secondary: NoteCardStyle(
        backgroundColor: Color(0xFFF06292),
        textColor: Colors.white,
        shadowColor: Color(0xFFF06292),
        borderRadius: 12.0,
        elevation: 2.0,
      ),
      NoteStyle.accent: NoteCardStyle(
        backgroundColor: Color(0xFFEC407A),
        textColor: Colors.white,
        shadowColor: Color(0xFFEC407A),
        borderRadius: 12.0,
        elevation: 2.0,
      ),
      NoteStyle.warning: NoteCardStyle(
        backgroundColor: Color(0xFFAB47BC),
        textColor: Colors.white,
        shadowColor: Color(0xFFAB47BC),
        borderRadius: 12.0,
        elevation: 2.0,
      ),
      NoteStyle.success: NoteCardStyle(
        backgroundColor: Color(0xFF8E24AA),
        textColor: Colors.white,
        shadowColor: Color(0xFF8E24AA),
        borderRadius: 12.0,
        elevation: 2.0,
      ),
    },
  );

  @override
  NoteCardThemes copyWith({
    Map<NoteStyle, NoteCardStyle>? styles,
  }) {
    return NoteCardThemes(
      styles: styles ?? this.styles,
    );
  }

  @override
  NoteCardThemes lerp(ThemeExtension<NoteCardThemes>? other, double t) {
    if (other is! NoteCardThemes) {
      return this;
    }
    return NoteCardThemes(
      styles: Map.fromEntries(
        NoteStyle.values.map((style) {
          final thisStyle = styles[style]!;
          final otherStyle = other.styles[style]!;
          return MapEntry(
            style,
            NoteCardStyle(
              backgroundColor: Color.lerp(
                thisStyle.backgroundColor,
                otherStyle.backgroundColor,
                t,
              )!,
              textColor: Color.lerp(
                thisStyle.textColor,
                otherStyle.textColor,
                t,
              )!,
              shadowColor: Color.lerp(
                thisStyle.shadowColor,
                otherStyle.shadowColor,
                t,
              )!,
              borderRadius: thisStyle.borderRadius,
              elevation: thisStyle.elevation,
              styleContainerBorderRadius: thisStyle.styleContainerBorderRadius,
              styleContainerPadding: thisStyle.styleContainerPadding,
            ),
          );
        }),
      ),
    );
  }
}

class NoteCardStyle {
  final Color backgroundColor;
  final Color textColor;
  final Color shadowColor;
  final double borderRadius;
  final double elevation;
  final double styleContainerBorderRadius;
  final double styleContainerPadding;

  const NoteCardStyle({
    required this.backgroundColor,
    required this.textColor,
    required this.shadowColor,
    required this.borderRadius,
    required this.elevation,
    this.styleContainerBorderRadius = 12.0,
    this.styleContainerPadding = 8.0,
  });
}
