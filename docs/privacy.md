# Privacy: Klankie

Klankie is een app voor kleuters en kinderen van het eerste leerjaar.
Daarom verzamelen we zo weinig mogelijk.

## Welke gegevens bewaart de app?

| Gegeven | Waarom | Waar |
|---|---|---|
| Voornaam van het kind | Om het kind aan te spreken ("Goed zo, Zoë!") | Alleen op dit toestel |
| Aantal sterren per spelletje | Om de vooruitgang te tonen | Alleen op dit toestel |
| Welke letters al geleerd zijn | Groen vinkje in het letteroverzicht | Alleen op dit toestel |

- Geen achternaam, leeftijd, e-mail, foto, locatie of toestel-ID.
- Geen account, geen login, geen reclame, geen analytics of tracking.
- De voornaam mag alleen letters, een spatie, `-` en `'` bevatten en is maximaal 20 tekens lang.

## Wat gaat er over het internet?

De app vraagt alleen de vragen van het spelletje "Waar is dat?" op bij GitHub (via HTTPS).
Daarbij wordt **niets** over het kind meegestuurd.
Het bestand wordt gecontroleerd (grootte en SHA-256) voor het gebruikt wordt.
Lukt dat niet, dan gebruikt de app de vragen die al in de app zitten.

## Back-up

De gegevens gaan niet mee in een back-up naar de cloud en niet mee naar een nieuw toestel
(`allowBackup="false"` en `data_extraction_rules.xml`).

## Gegevens wissen

- In de app: **Mijn sterren → Alles wissen**. Daarna zijn de naam, de sterren en de letters weg.
- Of: de app verwijderen. Dan worden alle gegevens van het toestel gewist.
