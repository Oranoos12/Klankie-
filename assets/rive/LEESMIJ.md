# Rive-mascotte

`klankie.riv` is "Hamster" van ersanakpinarr, uit de Rive Marketplace:
https://rive.app/marketplace/15474-29211-hamster/
Licentie: CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/).
Het bestand is niet aangepast, alleen hernoemd.

Het hamstertje heeft zelf een idle- en een spring-animatie.
Praten, blij en verdrietig doet de app met Flutter-animaties rond het
figuurtje (zie `lib/mascot.dart`).

Wil je later een eigen bestand maken in de Rive-editor, dan kan het ook
een view model hebben met deze eigenschappen; de app gebruikt ze dan:

- `isTalking` (boolean): true zolang de stem praat.
- `happy` (trigger): juist antwoord.
- `sad` (trigger): fout antwoord.

Zonder `klankie.riv` toont de app het gewone plaatje van het muisje.
