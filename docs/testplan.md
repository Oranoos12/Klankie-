# Testplan Klankie

Elke user story heeft minstens één geautomatiseerde test (Flutter `test` of `flutter_test`) en een handmatige test. Alle automatische tests moeten groen zijn bij het indienen.

Uitvoeren (in de map `klankie`): `flutter test`

De map `test/` volgt dezelfde structuur als `lib/`:
- `test/features/<feature>/...` en `test/shared/...`: unit-tests (logica, opslag, webservice, Notifiers; met `mocktail` voor nep-onderdelen)
- `test/core/router/app_router_test.dart`: navigatie en de naam-regel
- `test/widget/screens_test.dart`: widget-tests (schermen, navigatie, portrait en landscape)
- `test/widget/accessibility_test.dart`: toegankelijkheid (knopgrootte, labels voor de schermlezer, contrast)

Bij elke push draait GitHub Actions dezelfde tests (`.github/workflows/flutter-ci.yml`).

## Resultaat automatische tests

| Datum | Flutter-versie | Aantal tests | Resultaat |
|---|---|---|---|
| 2026-12-07 | 3.47.9 | 46 | Alle tests groen |
| 2026-12-14 | 3.50.3 | 102 | Alle tests groen |

## Koppeling user stories en tests

| User story | Automatische test | Handmatige test |
|---|---|---|
| US1 Startscherm met knoppen | `screens_test`: "US1 startscherm toont een knop per spelletje"; `app_router_test` | Elke knop opent het juiste scherm |
| US2 Terug naar vorig scherm | `screens_test`: "US2 met de terugpijl naar het vorige scherm" | Terugpijl werkt op elk scherm |
| US3 Overzicht letters en klanken | `letters_data_test`: "de lijst heeft a tot z en de klanken van school"; `screens_test`: "US3 overzicht toont letters en klanken" | Scrollen en alle letters zichtbaar |
| US4 Letter groot in midden | `screens_test`: "US4 oefenscherm toont de gekozen letter", "US4 een klank heeft de titel De klank" | Letter staat in het midden, ook in landscape |
| US5 Schrijven met vinger | `screens_test`: "US5 en US6 schrijven met de vinger en wissen" | Met de vinger schrijven voelt vlot |
| US6 Wissen | `screens_test`: "US5 en US6 schrijven met de vinger en wissen" | Wissen en opnieuw schrijven |
| US7 Juist of fout | `letter_checker_test`: groep "US7 lettercontrole" (niets getekend, letter nagetekend, krabbelen, klein stukje); `screens_test`: "US7 klaar zonder schrijven geeft een melding" | Letter echt schrijven: juist en fout testen |
| US8 Voorlezen | `letters_data_test`: groep "US8 voorlezen"; `screens_test`: "US8 de luidspreker leest de letter voor" | Geluid hoorbaar op toestel |
| US9 Meer of minder | `meer_of_minder_question_test`: groep "US9 meer of minder"; `meer_of_minder_controller_test` | Quiz spelen |
| US10 Waar is dat | `waar_is_dat_repository_test`: groep "US10 waar is dat"; `waar_is_dat_controller_test`; `screens_test`: "US10 en US11 juist plaatje geeft een ster" | Quiz spelen met de vragen van de webservice |
| US11 Ster bij juist antwoord | `progress_repository_test`: "een ster erbij verhoogt het aantal met 1"; `screens_test`: "US10 en US11 juist plaatje geeft een ster" | Ster zichtbaar na juist antwoord |
| US12 Sterren per spelletje | `progress_repository_test`: "het totaal telt alle spelletjes samen"; `screens_test`: "US12 sterren per spelletje" | Aantallen kloppen |
| US13 Sterren bewaard | `progress_repository_test`: "opgeslagen sterren worden terug gelezen", "een geleerde letter staat maar één keer in de lijst"; `screens_test`: "US13 naam typen en bewaren op het welkomstscherm"; `progress_notifier_test` | App sluiten en heropenen, sterren er nog |
| US14 Landscape | `screens_test`: "US14 landscape: knoppen links, schrijfvlak rechts", "US14 portrait: schrijfvlak onder de knoppen", "master-detail landscape/portrait", "landscape startscherm: menu in twee kolommen", "draaien behoudt de vraag van het spelletje" | Toestel of emulator draaien |
| US15 Foutmelding laden | `waar_is_dat_repository_test`: "als het internet faalt, komen de lokale vragen", groep "WaarIsDatRepository met mocks"; `waar_is_dat_remote_source_test`: "een link zonder https wordt niet gebruikt"; `screens_test`: "US15 melding als het internet niet lukt" | Internet uit, melding zichtbaar, app crasht niet |

Extra tests zonder eigen user story: woorden van het eerste leerjaar (`words_data_test`), het spelletje Lezen (`screens_test`, `words_controllers_test`), de voornaam (`name_validator_test`), de router (`app_router_test`) en toegankelijkheid (`accessibility_test`).

## Handmatig testplan (in te vullen tijdens het testen)

| Datum | Toestel / emulator | Wat getest | Resultaat | Bug gevonden? |
|---|---|---|---|---|
| | | | | |

## Bugs

| Nr | Beschrijving | Stappen om te reproduceren | Status |
|---|---|---|---|
| 1 | | | open |

## Aandachtspunten
- Test op minstens één echt toestel of emulator, in portrait én landscape.
- Test de lettercontrole met meerdere letters (rond zoals O, recht zoals I, schuin zoals A) en pas de grenzen aan.
- Test met een kind als dat kan, en noteer wat verwarrend is.
