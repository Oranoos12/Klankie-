# Klankie

Een Flutter-app waarmee kleuters en kinderen van het eerste leerjaar (5-6 jaar) letters en klanken leren schrijven en lezen.

▶️ **[Bekijk de demo-video](https://1drv.ms/v/c/8ef1ccd76eae0344/IQC5z0a6CRLjTJJbBJ9ZSv9sAbmC5XGCNi-akmT4rsApdJk?e=4qThmx)**

<p>
  <img src="docs/screenshots/home.png" width="200" alt="Startscherm">
  <img src="docs/screenshots/woorden.png" width="200" alt="Woorden leggen met klanktegels">
  <img src="docs/screenshots/waar.png" width="200" alt="Waar is dat?">
</p>
<p>
  <img src="docs/screenshots/letters-landscape.png" width="620" alt="Letters schrijven in landscape: overzicht en schrijfvlak naast elkaar">
</p>

Schoolproject voor het vak Mobile Development (Toegepaste Informatica, Hogeschool PXL), gemaakt in een team van 2 studenten.

## Wat kan de app?

- **Letters schrijven:** het kind schrijft met de vinger over een grote letter in schoolschrift. De app controleert zelf of de letter juist is, zonder AI en zonder internet.
- **Voorlezen:** letters, woorden en vragen worden in het Nederlands voorgelezen (text-to-speech), plus ingesproken klanken zoals "ui" en "eu".
- **Woorden schrijven:** woorden leggen met klanktegels.
- **Lezen:** een woord lezen en het juiste plaatje kiezen.
- **Meer of minder:** appels tellen en het juiste getal kiezen.
- **Waar is dat?:** het juiste plaatje kiezen (boven, onder, naast, ...). De vragen komen van een webservice, met een lokale fallback.
- **Sterren en beloning:** voor elk juist antwoord vliegt er een ster naar de teller, met een bewegend hamstertje als mascotte.
- **Portrait en landscape:** in landscape staan het letteroverzicht en het schrijfvlak naast elkaar (master-detail).
- **Lokaal bewaard:** naam, sterren en geleerde letters blijven bewaard op het toestel. Er gaat niets naar het internet.

## Technieken en libraries

| Library | Waarvoor |
|---|---|
| Flutter / Dart | Eén codebase voor Android en iOS |
| `flutter_riverpod` | State management en dependency injection |
| `go_router` | Navigatie met routes en een redirect naar het welkomstscherm |
| `shared_preferences` | Sterren, letters en naam lokaal bewaren |
| `http` + `crypto` | Vragen laden als JSON, met SHA-256 controle |
| `flutter_tts` | Voorlezen in het Nederlands |
| `audioplayers` | Ingesproken letters en klanken |
| `rive` | Geanimeerde mascotte |
| `CustomPainter` | Eigen schrijfvlak en lettercontrole op een raster |
| `flutter_test` + `mocktail` | 102 unit- en widgettests |

**Architectuur:** feature-first, met per feature de lagen `presentation`, `domain` en `data`. De logica van elk spelletje zit in een Riverpod `Notifier`, zodat ze zonder UI te testen is. GitHub Actions controleert bij elke push de opmaak, `flutter analyze` en alle tests.

## Starten

```
flutter pub get
flutter run
```

Nodig: Flutter 3.50 of nieuwer. Tests: `flutter test`.

## Meer info

- [One-pager met doelgroep en user stories](docs/one-pager.md)
- [Testplan](docs/testplan.md)
- [Privacy](docs/privacy.md)
- [Release-build](docs/release.md)
- [Wireframes en mockups](docs/design/)
