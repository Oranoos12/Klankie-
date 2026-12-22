# Extra R8-regels voor de release-build.
# Flutter voegt zelf al regels toe voor de engine en de plugins.
# Komt er na `flutter build apk --release` een crash door een ontbrekende
# klasse, voeg dan hier een -keep-regel toe voor die klasse.

# Play Core (deferred components) wordt niet gebruikt: geen waarschuwing geven.
-dontwarn com.google.android.play.core.**
