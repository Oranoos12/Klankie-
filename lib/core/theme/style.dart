import 'package:material_ui/material_ui.dart';

// Alle kleuren van de mockup op één plek.
class AppColors {
  static const Color background = Color(0xFFFFF6E5);
  static const Color dark = Color(0xFF40262A);
  // Iets donkerder dan in de mockup: zo haalt grijze tekst op de
  // achtergrond het WCAG-contrast van 4.5 (was 4.0).
  static const Color grey = Color(0xFF7F6A66);
  // Knopkleuren iets donkerder dan in de mockup (F58F3B en 4CAF50):
  // zo haalt witte tekst op een knop het WCAG-contrast van 3.0.
  static const Color orange = Color(0xFFD9731F);
  // Nog donkerder oranje voor gewone tekst op de achtergrond:
  // daar is een contrast van 4.5 nodig.
  static const Color orangeText = Color(0xFFA9520F);
  static const Color orangeLight = Color(0xFFFFE3D3);
  static const Color yellow = Color(0xFFFFF0C4);
  static const Color gold = Color(0xFFFFC933);
  static const Color shadow = Color(0xFFE9E1D3);
  static const Color green = Color(0xFF388E3C);
  static const Color greenLight = Color(0xFFE6F4E7);
  static const Color red = Color(0xFFE57373);
  static const Color redLight = Color(0xFFFFE0E0);
  static const Color disabled = Color(0xFFF0EBE5);
}

// De tekststijlen van de app.
// De fonts zijn "variable fonts": de dikte zetten we met FontVariation.
class AppText {
  // Dikke titels (font Baloo 2).
  static TextStyle title(double size) {
    return TextStyle(
      fontFamily: 'Baloo2',
      fontSize: size,
      fontVariations: const [FontVariation('wght', 800)],
      color: AppColors.dark,
      height: 1.2,
    );
  }

  // Titel in een andere kleur, bv. wit op een oranje knop.
  static TextStyle titleColor(double size, Color color) {
    return TextStyle(
      fontFamily: 'Baloo2',
      fontSize: size,
      fontVariations: const [FontVariation('wght', 800)],
      color: color,
      height: 1.2,
    );
  }

  // Gewone tekst (font Nunito).
  static TextStyle normal(double size) {
    return TextStyle(
      fontFamily: 'Nunito',
      fontSize: size,
      fontVariations: const [FontVariation('wght', 700)],
      color: AppColors.grey,
    );
  }

  // Gewone tekst in een andere kleur.
  static TextStyle normalColor(double size, Color color) {
    return TextStyle(
      fontFamily: 'Nunito',
      fontSize: size,
      fontVariations: const [FontVariation('wght', 700)],
      color: color,
    );
  }

  // Het schoolschrift (Vlaams schoolschrift uit de map Fonts).
  static TextStyle school(double size, Color color) {
    return TextStyle(fontFamily: 'Schoolschrift', fontSize: size, color: color);
  }
}
