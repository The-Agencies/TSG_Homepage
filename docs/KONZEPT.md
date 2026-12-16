# Konzept: Wie diese Homepage betrieben und gepflegt wird

Dieses Dokument beschreibt, **warum** die Seite so gebaut ist und **wer**
welche Aufgabe hat. Das Handbuch für die tägliche Arbeit steht in
[REDAKTION.md](REDAKTION.md).

---

## 1. Ausgangslage

Vereinsseiten scheitern selten an der Technik, sondern daran, dass nach zwei
Jahren niemand mehr weiß, wie man sie ändert, und die eine Person mit dem
Passwort nicht mehr im Verein ist. Das Konzept zielt deshalb auf drei Dinge:

1. **Keine Abhängigkeit von einer Person.** Alles liegt im Git-Repository,
   jedes Vorstandsmitglied kann Zugriff bekommen.
2. **Kein Wartungsaufwand.** Statische Dateien - kein CMS-Update, keine
   Datenbank, keine Sicherheitslücken durch veraltete Plugins.
3. **Änderungen an einer Stelle.** Trainingszeiten, Ansprechpartner und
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

**Vergleich zum Vorbild SV Rot-Weiß Walldorf:** Dort erzeugt PHP die Seiten
bei jedem Aufruf neu und bindet wiederkehrende Bausteine per `include` ein.
Hier passiert dasselbe - nur einmalig beim Bauen statt bei jedem Besuch:

| Rot-Weiß Walldorf | TSG_Homepage |
|---|---|
| Subdomains je Sparte (`fussball.`, `jugendfussball.`) | Ordner je Abteilung mit eigener Sidebar |
| `pages/teams/team-hessenliga.php` | `fussball/senioren/erste-mannschaft.qmd` |
| `pages/posts/titel-15.php` | `beitraege/2026-09-14-titel.qmd` |
| PHP-`include` für Header/Footer | `_quarto.yml` + `_includes/` |
| `style.css` mit Vereinsfarben | `scss/tsg.scss` mit denselben Farben |
| Bootstrap-Raster, Hamburger-Menü | Bootstrap 5 (in Quarto enthalten) |
| iFrames zu fussball.de / FuPa | `tsg_widget()` in `R/tsg_content.R` |

Der entscheidende Unterschied: Beiträge und Mannschaften sind hier **Daten**,
keine handgeschriebenen Seiten. Eine neue Mannschaft heißt: sechs Zeilen in
`_data/mannschaften.yml` und eine zehnzeilige `.qmd`-Datei.

---

## 3. Die Datenschicht

Alles, was auf mehreren Seiten auftaucht oder sich regelmäßig ändert, liegt
in `_data/`:

| Datei | Inhalt | Wirkt sich aus auf |
|-------|--------|--------------------|
| `verein.yml` | Name, Anschrift, Register, Bank | Kontakt, Impressum, Datenschutz, Fußzeile |
| `abteilungen.yml` | Abteilungen und Kurzbeschreibungen | Startseite, Vereinsseite |
| `vorstand.yml` | Vorstand, Ältestenrat, Kassenprüfung | Vorstandsseite, Ältestenrat |
| `ansprechpartner.yml` | Funktionen je Abteilung | fast jede Abteilungsseite |
| `mannschaften.yml` | Liga, Trainer, Training, Widget-ID, Kader | alle Mannschaftsseiten |
| `trainingszeiten.yml` | alle Trainingseinheiten | Abteilungs- und Gruppenseiten |
| `termine.yml` | Vereinstermine | Startseite, Skyline Run |
| `sponsoren.yml` | Partner mit Logo und Link | Startseite, Sponsoringseite |
| `slider.yml` | Startseiten-Karussell | Startseite |

Gerendert werden diese Daten von den Funktionen in `R/tsg_content.R`.
Sie sind die Entsprechung der PHP-`include`-Bausteine des Vorbilds:

```r
tsg_trainingszeiten("fussball")        # Tabelle aller Fußball-Einheiten
tsg_mannschaft_steckbrief("f-jugend")  # Liga, Trainer, Training, Kontakt
tsg_widget("fussball.de", id = "...")  # Spielplan-iFrame oder Platzhalter
tsg_termine(anzahl = 5)                # nächste Termine, alte fallen weg
tsg_ansprechpartner("turnen")          # Kontakttabelle der Abteilung
```

Ist ein Widget-Schlüssel noch nicht hinterlegt, erscheint ein neutraler
Platzhalter statt einer Fehlermeldung. Die Seite bleibt damit immer
veröffentlichungsfähig.

---

## 4. Rollen

| Rolle | Besetzung | Rechte | Aufgabe |
|---|---|---|---|
| **Webredaktion** | 1-2 Personen | Schreibrecht auf `develop` | Meldungen schreiben, Daten pflegen, Freigabe vorbereiten |
| **Abteilungsredaktion** | je Abteilung eine Person | Schreibrecht auf `develop` | Trainingszeiten, Mannschaften, Berichte der eigenen Abteilung |
| **Freigabe** | Vorstand | Merge nach `main` | Prüfung vor Veroffentlichung, Impressum und Datenschutz |
| **Technische Betreuung** | 1 Person + Vertretung | Administrator | Layout, Navigation, Domain, Actions |

Entscheidend ist die Vertretungsregel: **mindestens zwei Personen** haben
Administratorrechte am Repository und kennen die Domain-Zugangsdaten.

---

## 5. Ablauf einer Änderung

```
 Abteilung                Redaktion                 Vorstand              Live
 ---------                ---------                 --------              ----
 Issue-Formular   ──>     Bearbeiten-Stift   ──>    Pull Request   ──>    main
 "Meldung                 oder lokal               develop -> main      GitHub
  einreichen"             quarto preview           prüfen & mergen     Action
                               │                                           │
                               └── Push auf develop ──> automatische ───────┘
                                                        Prüfung
```

1. **Melden:** Wer keine Dateien bearbeiten will, nutzt auf GitHub das
   Formular *Meldung einreichen* oder *Daten ändern*. Daraus entsteht eine
   Aufgabe für die Redaktion.
2. **Schreiben:** Die Redaktion ändert die Datei - entweder über den
   "Bearbeiten"-Stift auf der Website (führt direkt in den GitHub-Editor) oder
   lokal mit `quarto preview`.
3. **Prüfen:** Jeder Push auf `develop` löst die Prüfung aus:
   YAML-Syntax, fehlende Navigationsziele, fehlende Bilder, Beiträge ohne
   Datum. Das Ergebnis hängt als Vorschau-Artefakt am Lauf.
4. **Freigeben:** Pull Request von `develop` nach `main`. Die Checkliste im
   Pull-Request-Formular erinnert an Bildrechte und Datenschutz.
5. **Veröffentlichen:** Merge nach `main` - die Action baut und liefert aus.
   Von der Freigabe bis zur sichtbaren Änderung vergehen wenige Minuten.

---

## 6. Rhythmus

| Wann | Was | Wer |
|------|-----|-----|
| laufend | Meldungen, Spielberichte | Abteilungsredaktion |
| zum Saisonwechsel | Ligen, Trainer, Trainingszeiten, Widget-IDs | Abteilungsredaktion |
| nach der Jahreshauptversammlung | `vorstand.yml` aktualisieren | Webredaktion |
| jährlich vor dem Lauf | Ausschreibung Skyline Run, alte Fassung ins Archiv | Organisationsteam |
| jährlich | Impressum, Datenschutz, Sponsorenliste prüfen | Vorstand |
| bei Bedarf | `Rscript R/pruefe_inhalte.R` für offene Platzhalter | Webredaktion |

---

## 7. Datenschutz und Bildrechte

Bewusste Entscheidungen im Projekt:

- **Keine Cookies, kein Tracking.** Die Seite setzt von sich aus nichts.
- **Kein Kontaktformular.** Eine statische Seite kann keine Daten
  entgegennehmen; es gibt E-Mail-Adressen statt eines Formulars.
- **Keine Karteneinbindung** ohne Einwilligung - stattdessen ein Link.
- **E-Mail-Adressen** werden beim Rendern leicht verschleiert.
- **Personenbezogene Daten** nur mit Einwilligung: keine privaten Rufnummern,
  Funktionspostfächer statt privater Adressen.
- **Fotos** nur mit Einwilligung der abgebildeten Personen; bei Kindern der
  Erziehungsberechtigten. Die Checkliste im Pull Request fragt das ab.

Noch offen: Die Schriftarten werden derzeit von Google Fonts geladen. Für den
Produktivbetrieb sollten sie lokal eingebunden werden - dann entfällt die
Übertragung der IP-Adresse an Dritte und der entsprechende Abschnitt in der
Datenschutzerklärung.

---

## 8. Warum Quarto und nicht WordPress?

| | Quarto (statisch) | WordPress |
|---|---|---|
| Laufende Kosten | Hosting ab 0 Euro (GitHub Pages) | Hosting + Wartung |
| Wartung | keine Updates nötig | regelmäßige Sicherheitsupdates |
| Angriffsfläche | kein Login, keine Datenbank | häufiges Angriffsziel |
| Versionsgeschichte | jede Änderung nachvollziehbar, Rücknahme jederzeit | nur eingeschränkt |
| Einstieg für Redaktion | Markdown lernen (ca. 30 Minuten) | vertrauter Editor |
| Auswertungen und Grafiken | direkt aus R heraus möglich | nur mit Zusatzmodulen |

Der eine Nachteil - Redakteure müssen Markdown und GitHub kennenlernen - wird
abgefedert durch den "Bearbeiten"-Stift, die Issue-Formulare und das
Redaktionshandbuch.
