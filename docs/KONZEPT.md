# Konzept: Wie diese Homepage betrieben und gepflegt wird

Dieses Dokument beschreibt, **warum** die Seite so gebaut ist und **wer**
welche Aufgabe hat. Das Handbuch fuer die taegliche Arbeit steht in
[REDAKTION.md](REDAKTION.md).

---

## 1. Ausgangslage

Vereinsseiten scheitern selten an der Technik, sondern daran, dass nach zwei
Jahren niemand mehr weiss, wie man sie aendert, und die eine Person mit dem
Passwort nicht mehr im Verein ist. Das Konzept zielt deshalb auf drei Dinge:

1. **Keine Abhaengigkeit von einer Person.** Alles liegt im Git-Repository,
   jedes Vorstandsmitglied kann Zugriff bekommen.
2. **Kein Wartungsaufwand.** Statische Dateien - kein CMS-Update, keine
   Datenbank, keine Sicherheitsluecken durch veraltete Plugins.
3. **Aenderungen an einer Stelle.** Trainingszeiten, Ansprechpartner und
   Mannschaften stehen genau einmal im Projekt.

---

## 2. Technischer Aufbau

```
 Quelle (Git)                     Bauen                   Ergebnis
 ------------                     -----                   --------
 *.qmd        Texte          ┐
 _data/*.yml  Daten          ├──>  Quarto + R  ──>  _site/  ──>  Webserver
 images/      Bilder         │     (GitHub Action)        (GitHub Pages
 scss/        Gestaltung     ┘                             oder FTP)
```

**Vergleich zum Vorbild SV Rot-Weiss Walldorf:** Dort erzeugt PHP die Seiten
bei jedem Aufruf neu und bindet wiederkehrende Bausteine per `include` ein.
Hier passiert dasselbe - nur einmalig beim Bauen statt bei jedem Besuch:

| Rot-Weiss Walldorf | TSG_Homepage |
|---|---|
| Subdomains je Sparte (`fussball.`, `jugendfussball.`) | Ordner je Abteilung mit eigener Sidebar |
| `pages/teams/team-hessenliga.php` | `fussball/senioren/erste-mannschaft.qmd` |
| `pages/posts/titel-15.php` | `beitraege/2026-09-14-titel.qmd` |
| PHP-`include` fuer Header/Footer | `_quarto.yml` + `_includes/` |
| `style.css` mit Vereinsfarben | `scss/tsg.scss` mit denselben Farben |
| Bootstrap-Raster, Hamburger-Menue | Bootstrap 5 (in Quarto enthalten) |
| iFrames zu fussball.de / FuPa | `tsg_widget()` in `R/tsg_content.R` |

Der entscheidende Unterschied: Beitraege und Mannschaften sind hier **Daten**,
keine handgeschriebenen Seiten. Eine neue Mannschaft heisst: sechs Zeilen in
`_data/mannschaften.yml` und eine zehnzeilige `.qmd`-Datei.

---

## 3. Die Datenschicht

Alles, was auf mehreren Seiten auftaucht oder sich regelmaessig aendert, liegt
in `_data/`:

| Datei | Inhalt | Wirkt sich aus auf |
|-------|--------|--------------------|
| `verein.yml` | Name, Anschrift, Register, Bank | Kontakt, Impressum, Datenschutz, Fusszeile |
| `abteilungen.yml` | Abteilungen und Kurzbeschreibungen | Startseite, Vereinsseite |
| `vorstand.yml` | Vorstand, Aeltestenrat, Kassenpruefung | Vorstandsseite, Aeltestenrat |
| `ansprechpartner.yml` | Funktionen je Abteilung | fast jede Abteilungsseite |
| `mannschaften.yml` | Liga, Trainer, Training, Widget-ID, Kader | alle Mannschaftsseiten |
| `trainingszeiten.yml` | alle Trainingseinheiten | Abteilungs- und Gruppenseiten |
| `termine.yml` | Vereinstermine | Startseite, Skyline Run |
| `sponsoren.yml` | Partner mit Logo und Link | Startseite, Sponsoringseite |
| `slider.yml` | Startseiten-Karussell | Startseite |

Gerendert werden diese Daten von den Funktionen in `R/tsg_content.R`.
Sie sind die Entsprechung der PHP-`include`-Bausteine des Vorbilds:

```r
tsg_trainingszeiten("fussball")        # Tabelle aller Fussball-Einheiten
tsg_mannschaft_steckbrief("f-jugend")  # Liga, Trainer, Training, Kontakt
tsg_widget("fussball.de", id = "...")  # Spielplan-iFrame oder Platzhalter
tsg_termine(anzahl = 5)                # naechste Termine, alte fallen weg
tsg_ansprechpartner("turnen")          # Kontakttabelle der Abteilung
```

Ist ein Widget-Schluessel noch nicht hinterlegt, erscheint ein neutraler
Platzhalter statt einer Fehlermeldung. Die Seite bleibt damit immer
veroeffentlichungsfaehig.

---

## 4. Rollen

| Rolle | Besetzung | Rechte | Aufgabe |
|---|---|---|---|
| **Webredaktion** | 1-2 Personen | Schreibrecht auf `develop` | Meldungen schreiben, Daten pflegen, Freigabe vorbereiten |
| **Abteilungsredaktion** | je Abteilung eine Person | Schreibrecht auf `develop` | Trainingszeiten, Mannschaften, Berichte der eigenen Abteilung |
| **Freigabe** | Vorstand | Merge nach `main` | Pruefung vor Veroffentlichung, Impressum und Datenschutz |
| **Technische Betreuung** | 1 Person + Vertretung | Administrator | Layout, Navigation, Domain, Actions |

Entscheidend ist die Vertretungsregel: **mindestens zwei Personen** haben
Administratorrechte am Repository und kennen die Domain-Zugangsdaten.

---

## 5. Ablauf einer Aenderung

```
 Abteilung                Redaktion                 Vorstand              Live
 ---------                ---------                 --------              ----
 Issue-Formular   ──>     Bearbeiten-Stift   ──>    Pull Request   ──>    main
 "Meldung                 oder lokal               develop -> main      GitHub
  einreichen"             quarto preview           pruefen & mergen     Action
                               │                                           │
                               └── Push auf develop ──> automatische ───────┘
                                                        Pruefung
```

1. **Melden:** Wer keine Dateien bearbeiten will, nutzt auf GitHub das
   Formular *Meldung einreichen* oder *Daten aendern*. Daraus entsteht eine
   Aufgabe fuer die Redaktion.
2. **Schreiben:** Die Redaktion aendert die Datei - entweder ueber den
   "Bearbeiten"-Stift auf der Website (fuehrt direkt in den GitHub-Editor) oder
   lokal mit `quarto preview`.
3. **Pruefen:** Jeder Push auf `develop` loest die Pruefung aus:
   YAML-Syntax, fehlende Navigationsziele, fehlende Bilder, Beitraege ohne
   Datum. Das Ergebnis haengt als Vorschau-Artefakt am Lauf.
4. **Freigeben:** Pull Request von `develop` nach `main`. Die Checkliste im
   Pull-Request-Formular erinnert an Bildrechte und Datenschutz.
5. **Veroeffentlichen:** Merge nach `main` - die Action baut und liefert aus.
   Von der Freigabe bis zur sichtbaren Aenderung vergehen wenige Minuten.

---

## 6. Rhythmus

| Wann | Was | Wer |
|------|-----|-----|
| laufend | Meldungen, Spielberichte | Abteilungsredaktion |
| zum Saisonwechsel | Ligen, Trainer, Trainingszeiten, Widget-IDs | Abteilungsredaktion |
| nach der Jahreshauptversammlung | `vorstand.yml` aktualisieren | Webredaktion |
| jaehrlich vor dem Lauf | Ausschreibung Skyline Run, alte Fassung ins Archiv | Organisationsteam |
| jaehrlich | Impressum, Datenschutz, Sponsorenliste pruefen | Vorstand |
| bei Bedarf | `Rscript R/pruefe_inhalte.R` fuer offene Platzhalter | Webredaktion |

---

## 7. Datenschutz und Bildrechte

Bewusste Entscheidungen im Projekt:

- **Keine Cookies, kein Tracking.** Die Seite setzt von sich aus nichts.
- **Kein Kontaktformular.** Eine statische Seite kann keine Daten
  entgegennehmen; es gibt E-Mail-Adressen statt eines Formulars.
- **Keine Karteneinbindung** ohne Einwilligung - stattdessen ein Link.
- **E-Mail-Adressen** werden beim Rendern leicht verschleiert.
- **Personenbezogene Daten** nur mit Einwilligung: keine privaten Rufnummern,
  Funktionspostfaecher statt privater Adressen.
- **Fotos** nur mit Einwilligung der abgebildeten Personen; bei Kindern der
  Erziehungsberechtigten. Die Checkliste im Pull Request fragt das ab.

Noch offen: Die Schriftarten werden derzeit von Google Fonts geladen. Fuer den
Produktivbetrieb sollten sie lokal eingebunden werden - dann entfaellt die
Uebertragung der IP-Adresse an Dritte und der entsprechende Abschnitt in der
Datenschutzerklaerung.

---

## 8. Warum Quarto und nicht WordPress?

| | Quarto (statisch) | WordPress |
|---|---|---|
| Laufende Kosten | Hosting ab 0 Euro (GitHub Pages) | Hosting + Wartung |
| Wartung | keine Updates noetig | regelmaessige Sicherheitsupdates |
| Angriffsflaeche | kein Login, keine Datenbank | haeufiges Angriffsziel |
| Versionsgeschichte | jede Aenderung nachvollziehbar, Ruecknahme jederzeit | nur eingeschraenkt |
| Einstieg fuer Redaktion | Markdown lernen (ca. 30 Minuten) | vertrauter Editor |
| Auswertungen und Grafiken | direkt aus R heraus moeglich | nur mit Zusatzmodulen |

Der eine Nachteil - Redakteure muessen Markdown und GitHub kennenlernen - wird
abgefedert durch den "Bearbeiten"-Stift, die Issue-Formulare und das
Redaktionshandbuch.
