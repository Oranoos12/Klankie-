# Release-build maken

## 1. Eén keer: een eigen sleutel maken

Een app in de Play Store moet ondertekend zijn met een eigen sleutel (keystore).
Wie die sleutel heeft, kan updates van de app uitbrengen. Hij mag dus **nooit** in git.
`*.jks`, `*.keystore` en `key.properties` staan daarom in `.gitignore`.

Maak de sleutel buiten de repo, bv. in je gebruikersmap:

```powershell
keytool -genkey -v -keystore $HOME\klankie-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

`keytool` vraagt een wachtwoord. Kies een sterk wachtwoord en bewaar het in een wachtwoordmanager.

Maak daarna `android/key.properties` met dit:

```properties
storePassword=<jouw wachtwoord>
keyPassword=<jouw wachtwoord>
keyAlias=upload
storeFile=C:/Users/<jij>/klankie-upload.jks
```

Zonder `key.properties` gebruikt de build de debug-sleutel (zie `android/app/build.gradle.kts`).
Dat is goed om te testen, maar niet om te publiceren.

## 2. De build

```powershell
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
```

- `--obfuscate`: de namen van klassen en functies in de Dart-code worden onleesbaar.
  Iemand die de app uit elkaar haalt, ziet niet meer `LetterChecker.check` maar iets als `a.b`.
- `--split-debug-info`: de "vertaling" van die namen komt in `build/symbols`.
  Bewaar die map bij elke release: zonder deze map is een crashrapport niet te lezen.
- R8 (`isMinifyEnabled` en `isShrinkResources` in `build.gradle.kts`) doet hetzelfde voor de Android-code
  en haalt ongebruikte code weg.

Voor een APK om zelf te installeren: vervang `appbundle` door `apk`.
