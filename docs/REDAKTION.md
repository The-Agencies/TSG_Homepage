# Redaktionshandbuch

Für alle, die Inhalte auf der TSG-Homepage pflegen. Programmierkenntnisse
sind nicht nötig.

---

## In einem Satz

Jede Seite der Homepage ist eine Textdatei. Wer die Textdatei ändert, ändert
die Seite - nach wenigen Minuten ist sie öffentlich sichtbar.

---

## Weg 1: Ändern über den Browser (empfohlen)

1. Die Seite aufrufen, die geändert werden soll.
2. Rechts neben dem Text auf **"Edit this page"** (Stift) klicken.
3. GitHub öffnet den Text im Browser. Ändern.
4. Unten einen kurzen Satz eintragen, was geändert wurde
   (z.B. "Trainingszeit F-Jugend korrigiert").
5. **Commit changes** klicken.

Die Änderung landet im Redaktionsstand (`develop`), nicht sofort auf der
öffentlichen Seite. Die Veröffentlichung gibt der Vorstand frei.

---

## Weg 2: Melden statt selbst schreiben

Wer nichts bearbeiten möchte, nutzt im Repository unter **Issues ->
New Issue** eines der Formulare:

- **Meldung einreichen** - für Spielberichte und Ankündigungen
- **Daten ändern** - für Trainingszeiten, Ansprechpartner, Termine

Die Webredaktion setzt es um.

---

## Weg 3: Lokal am eigenen Rechner

Für größere Arbeiten. Einmalig Quarto und R installieren, dann:

```bash
git clone <repo-url>
cd TSG_Homepage
quarto preview
```

Der Browser zeigt die Seite und aktualisiert sich bei jeder Speicherung.

---

## Die wichtigsten Aufgaben

### Eine Meldung schreiben

Am Rechner:

```bash
Rscript R/neuer_beitrag.R "Derbysieg der Ersten" Fußball
```

Das legt `beitraege/2026-11-04-derbysieg-der-ersten.qmd` an. Datei öffnen,
Text schreiben, dann die Zeile `draft: true` löschen - erst dann erscheint
der Beitrag.

Im Browser: Datei `_vorlagen/beitrag-vorlage.qmd` öffnen, Inhalt kopieren,
unter `beitraege/` eine neue Datei anlegen. Der Dateiname lautet immer
`JJJJ-MM-TT-kurzer-titel.qmd`, also z.B.
`2026-11-04-derbysieg-der-ersten.qmd`.

Der Kopf jeder Meldung:

```yaml
---
title: "Derbysieg der Ersten"
description: "Mit 3:1 gewinnt die TSG das Nachbarschaftsdüll."
author: "Abteilung Fußball"
date: 2026-11-04
categories: [Fußball]
image: ../images/beitraege/derby.jpg
image-alt: "Mannschaftsfoto nach dem Spiel"
---
```

Mögliche Kategorien: `Fußball`, `Tischtennis`, `Turnen`, `Skyline Run`,
`Verein`. Die Kategorie sorgt dafür, dass die Meldung automatisch auch auf
der Seite der Abteilung erscheint.

### Eine Trainingszeit ändern

Datei `_data/trainingszeiten.yml` öffnen und den Eintrag ändern:

```yaml
  - abteilung: fussball
    gruppe: "F- / F2-Jugend"
    tag: "Montag"
    uhrzeit: "17:00 - 18:00"
    ort: "Sportplatz"
    leitung: "N.N."
```

Die Zeit erscheint danach überall automatisch: auf der Abteilungsseite, der
Mannschaftsseite und in der Gesamtübersicht.

**Wichtig bei YAML-Dateien:** Die Einrückung mit Leerzeichen muss stimmen -
niemals Tabulatoren verwenden. Der Bindestrich beginnt einen neuen Eintrag.

### Einen Ansprechpartner ändern

Datei `_data/ansprechpartner.yml`. Eine Person kann mehreren Abteilungen
zugeordnet sein:

```yaml
  - funktion: "Jugendleitung Fußball"
    name: "Vorname Nachname"
    mail: "jugend@tsg-niederdorfelden.de"
    telefon: ""
    abteilung: [fußball]
```

Bitte Funktionsadressen des Vereins verwenden, keine privaten
E-Mail-Adressen oder Rufnummern.

### Eine Mannschaft nach dem Saisonwechsel aktualisieren

Datei `_data/mannschaften.yml`: Liga, Trainer, Trainingszeiten und
Widget-Schlüssel anpassen. Die zugehörige Seite muss nicht angefasst werden.

### Einen Spielplan einbinden

1. Auf fussball.de die Mannschaft suchen, unter *Widget* den Schlüssel
   kopieren.
2. In `_data/mannschaften.yml` beim passenden Team eintragen:
   `widget: "02ABCDEF..."`.

Solange nichts eingetragen ist, zeigt die Seite einen neutralen Platzhalter.

### Einen Termin eintragen

Datei `_data/termine.yml`:

```yaml
  - datum: 2026-06-20
    uhrzeit: "10:00"
    titel: "4. Dorfelder Skyline Run"
    ort: "Sportgelände"
    abteilung: skyline-run
```

Vergangene Termine verschwinden von selbst - sie können stehen bleiben.

### Ein Bild einfügen

1. Bild verkleinern: Beitragsbilder 1200 x 675 Pixel, möglichst unter 300 KB.
2. Nach `images/beitraege/` legen, Dateiname klein und ohne Umlaute.
3. Im Text einbinden:

```markdown
![Die Mannschaft nach dem Spiel](../images/beitraege/derby.jpg)
```

Die Bildunterschrift in den eckigen Klammern dient auch blinden Nutzern als
Beschreibung - bitte nicht leer lassen.

**Vor dem Hochladen:** Liegt für alle erkennbaren Personen eine Einwilligung
vor? Bei Kindern von den Erziehungsberechtigten? Ohne Einwilligung kein Foto.

### Eine neue Seite anlegen

1. `.qmd`-Datei im passenden Ordner anlegen, z.B.
   `turnen/sportabzeichen.qmd`.
2. Kopf einfügen:

```yaml
---
title: "Sportabzeichen"
description: "Abnahme des Deutschen Sportabzeichens bei der TSG."
---
```

3. In `_quarto.yml` die Seite an zwei Stellen eintragen: im `navbar`-Menü der
   Abteilung und in der passenden `sidebar`.

---

## Formatierung (Markdown)

```markdown
## Überschrift der zweiten Ebene
### Überschrift der dritten Ebene

**fett**, *kursiv*

- Aufzählung
- zweiter Punkt

1. Nummerierte Liste
2. zweiter Punkt

[Linktext](https://www.example.de)
[Link auf eigene Seite](../fussball/index.qmd)

> Zitat

| Spalte A | Spalte B |
|----------|----------|
| Wert     | Wert     |

: Tabellenüberschrift {.tsg-table}
```

Hinweiskasten in Vereinsfarben:

```markdown
::: {.tsg-infobox}
**Achtung:** Das Training fällt in den Ferien aus.
:::
```

Schaltfläche:

```markdown
[Mitglied werden](../verein/mitgliedschaft.qmd){.btn .btn-primary}
```

---

## Vor der Veröffentlichung prüfen

```bash
Rscript R/pruefe_inhalte.R
```

Das Skript meldet fehlerhafte YAML-Dateien, fehlende Seiten, fehlende Bilder,
Beiträge ohne Datum sowie alle noch offenen Platzhalter (`TODO`, `N.N.`).
Dieselbe Prüfung läuft automatisch bei jedem Push.

---

## Häufige Fehler

| Problem | Ursache | Lösung |
|---|---|---|
| Beitrag erscheint nicht | `draft: true` steht noch im Kopf | Zeile löschen |
| Beitrag steht an falscher Stelle | Datum im Dateinamen oder im Kopf falsch | beides angleichen |
| Beitrag fehlt auf der Abteilungsseite | Kategorie fehlt oder ist falsch geschrieben | `categories: [Fußball]` prüfen |
| Bild wird nicht angezeigt | Pfad oder Groß-/Kleinschreibung falsch | Pfad beginnt mit `../images/` |
| Seite baut nicht mehr | Einrückung in einer YAML-Datei | Leerzeichen statt Tabulator, Doppelpunkte prüfen |
| Änderung nicht sichtbar | noch nicht nach `main` freigegeben | Pull Request stellen |

---

## Umlaute

Im gesamten sichtbaren Text - Überschriften, Fließtext, Navigation,
Tabellen und allen Werten in `_data/` - werden **echte Umlaute** geschrieben:
ä, ö, ü, ß.

Umschrieben (`ae`, `oe`, `ue`, `ss`) bleiben nur die technischen Namen, die
nie auf der Seite erscheinen:

- **Dateinamen und Ordner**, z.B. `beitraege/`, `verein/aeltestenrat.qmd` -
  Umlaute in Pfaden führen in Browsern und Servern zu Problemen.
- **Schlüssel und IDs in `_data/`**, z.B. `id: f-jugend`,
  `spielstaette:`, `abteilung: fussball`. Darauf greift der R-Code zu.

Merksatz: links vom Doppelpunkt technisch, rechts vom Doppelpunkt deutsch.

```yaml
  - id: erste-mannschaft              # technisch, ohne Umlaut
    name: "1. Mannschaft"
    spielstaette: "Sportanlage Berger Straße"   # Schlüssel technisch, Wert mit Umlaut
```

`R/neuer_beitrag.R` wandelt Umlaute im Titel automatisch in den Dateinamen
um - der Titel selbst behält seine Umlaute.

---

## Wenn etwas schiefgeht

Jede Änderung ist in GitHub gespeichert und lässt sich rückgängig machen:
Im Repository unter **Commits** die fehlerhafte Änderung öffnen und
**Revert** wählen. Es kann nichts dauerhaft kaputtgehen.
