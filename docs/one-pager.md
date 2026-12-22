# One-pager: Klankie

## Probleem
Kleuters (5-6 jaar) leren letters schrijven op papier. Thuis is er geen directe feedback: een kind weet niet of de letter goed is, en haakt snel af zonder beloning.

## Oplossing
Een mobiele app voor kleuters. Vanuit het startscherm kiest het kind een spelletje. Het belangrijkste spelletje is **Letters**: de letter staat groot in het midden van het scherm en het kind schrijft er met de vinger overheen. De app controleert of de letter juist is en geeft sterren.

## Doelgroep
- **Kinderen van 5-6 jaar** die letters leren schrijven.
- **Ouders en leerkrachten** die willen dat het kind zelfstandig oefent.

## Hoe de app werkt
1. **Welkom:** de eerste keer typt het kind zijn voornaam. Die blijft op het toestel bewaard.
2. **Startscherm:** een knop per onderdeel (Letters, Woorden schrijven, Lezen, Meer of minder, Waar is dat, Mijn sterren).
3. **Letters:** het kind kiest een letter of klank uit het overzicht (a-z en de klanken van school).
4. **Schrijfscherm:** de letter staat groot in het midden. Het kind schrijft met de vinger over de letter.
5. **Controle:** de app kijkt of de letter juist is geschreven (zie "Hoe controleert de app").
6. **Resultaat:** juist geeft een ster en een positieve boodschap, fout geeft de kans om opnieuw te proberen.

## User stories

### A. Navigatie
- **US1** Als kind wil ik op het startscherm een knop per spelletje zien, zodat ik zelf kies wat ik doe.
- **US2** Als kind wil ik met een pijl terug naar het vorige scherm, zodat ik niet vast zit.

### B. Letters schrijven (kernfunctie)
- **US3** Als kind wil ik alle letters A-Z in een overzicht zien, zodat ik een letter kan kiezen.
- **US4** Als kind wil ik de gekozen letter groot in het midden zien, zodat ik weet wat ik moet schrijven.
- **US5** Als kind wil ik met mijn vinger over de letter schrijven, zodat ik de letter leer maken.
- **US6** Als kind wil ik opnieuw kunnen beginnen (wissen), zodat ik een fout kan herstellen.
- **US7** Als kind wil ik weten of mijn letter juist of fout is, zodat ik weet of ik het goed deed.
- **US8** Als kind wil ik de letter kunnen laten voorlezen, zodat ik hem ook hoor.

### C. Andere spelletjes
- **US9** Als kind wil ik bij "Meer of minder" het juiste getal kiezen, zodat ik leer tellen en vergelijken.
- **US10** Als kind wil ik bij "Waar is dat" op het juiste plaatje tikken, zodat ik woorden leer herkennen.

### D. Sterren en voortgang
- **US11** Als kind wil ik een ster krijgen bij een juist antwoord, zodat ik gemotiveerd blijf.
- **US12** Als kind wil ik mijn sterren per spelletje zien, zodat ik zie hoe ver ik ben.
- **US13** Als ouder wil ik dat de sterren bewaard blijven na het afsluiten van de app, zodat mijn kind verder kan.

### E. Technisch
- **US14** Als gebruiker wil ik de app ook in landscape gebruiken, zodat ze op een gedraaid toestel of tablet werkt.
- **US15** Als gebruiker wil ik een melding als de inhoud niet kan laden, zodat de app niet vastloopt.

**Prioriteit:** eerst US1-US8 en US11-US13 (Letters + sterren). US9 en US10 daarna, en schrappen als er tijd tekort is. Je hebt voor de minimale vereisten maar 3 schermen nodig.

## Hoe controleert de app of de letter juist is? (simpel)
De app vergelijkt de tekening van het kind met de letter zelf, zonder AI en zonder internet:
1. De letter wordt als grijze vorm getekend in het schrijfvlak (de "sjabloon").
2. Het kind tekent zijn lijn. De app legt over het vlak een raster (bv. 20x20 vakjes).
3. **Dekking:** hoeveel procent van de letter-vakjes heeft het kind geraakt?
4. **Buiten de lijnen:** hoeveel procent van de getekende vakjes ligt buiten de letter?
5. **Juist** als de dekking minstens 60% is én buiten de lijnen hoogstens 30% (`minCoverage` en `maxOutside` in `letter_checker.dart`). Deze grenzen stel je bij na het testen met een kind.

Dit controleert de vorm, niet de volgorde van de lijnen. Dat is bewust simpel gehouden.

## Techniek
- **Framework:** Flutter.
- **Resources:** woordenlijst en quizvragen in JSON, afbeeldingen als assets, UI-teksten in één bestand.
- **Lokale opslag:** sterren per spelletje, geleerde letters en de voornaam met `shared_preferences`.
- **Webservice:** de vragen voor "Waar is dat" worden als JSON van een publieke GitHub Gist geladen met het `http`-package (alleen HTTPS, timeout 5 seconden, hoogstens 100 KB, SHA-256 controle). Bij een fout toont de app een melding en gebruikt ze de lokale lijst.
- **Asynchroon:** `async/await` en `FutureProvider` (Riverpod) met laadstatus en foutmelding.
- **Extra technologie:** (1) tekenen met de vinger en de letter controleren (`CustomPainter` en 20x20 raster), (2) voorlezen met `flutter_tts`, (3) animaties (Rive-hamstertje en vliegende ster), (4) ingesproken klanken met `audioplayers`.
- **Architectuur:** mappen per feature met drie lagen (presentation, domain, data), Riverpod voor state en dependency injection, go_router voor navigatie.
- **Landscape:** in landscape staan het letteroverzicht en het schrijfvlak naast elkaar, in portrait opent een letter een nieuw scherm (`MediaQuery.orientation`). Elk scherm heeft een eigen layout per modus.

## Schermen (zie `/Wireframes And Mockups`)
Welkom, Start, Letteroverzicht, Letter schrijven, Woorden schrijven, Lezen, Meer of minder, Waar is dat, Mijn sterren, Beloning.

## Privacy en security
Geen accounts. Enkel de voornaam van het kind wordt bewaard, alleen op het toestel; ze wordt nooit verstuurd. Geen API-keys in de repo of in AI-prompts. Securitychecklist staat in de README.

## Buiten scope
Eigen backend, accounts, ouderdashboard, controle van de schrijfvolgorde.
