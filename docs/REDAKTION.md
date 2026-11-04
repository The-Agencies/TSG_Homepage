# Redaktionshandbuch

Fuer alle, die Inhalte auf der TSG-Homepage pflegen. Programmierkenntnisse
sind nicht noetig.

---

## In einem Satz

Jede Seite der Homepage ist eine Textdatei. Wer die Textdatei aendert, aendert
die Seite - nach wenigen Minuten ist sie oeffentlich sichtbar.

---

## Weg 1: Aendern ueber den Browser (empfohlen)

1. Die Seite aufrufen, die geaendert werden soll.
2. Rechts neben dem Text auf **"Edit this page"** (Stift) klicken.
3. GitHub oeffnet den Text im Browser. Aendern.
4. Unten einen kurzen Satz eintragen, was geaendert wurde
   (z.B. "Trainingszeit F-Jugend korrigiert").
5. **Commit changes** klicken.

Die Aenderung landet im Redaktionsstand (`develop`), nicht sofort auf der
oeffentlichen Seite. Die Veroeffentlichung gibt der Vorstand frei.

---

## Weg 2: Melden statt selbst schreiben

Wer nichts bearbeiten moechte, nutzt im Repository unter **Issues ->
New Issue** eines der Formulare:

- **Meldung einreichen** - fuer Spielberichte und Ankuendigungen
- **Daten aendern** - fuer Trainingszeiten, Ansprechpartner, Termine

Die Webredaktion setzt es um.

---

## Weg 3: Lokal am eigenen Rechner

Fuer groessere Arbeiten. Einmalig Quarto und R installieren, dann:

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
Rscript R/neuer_beitrag.R "Derbysieg der Ersten" Fussball
```

Das legt `beitraege/2026-11-04-derbysieg-der-ersten.qmd` an. Datei oeffnen,
Text schreiben, dann die Zeile `draft: true` loeschen - erst dann erscheint
der Beitrag.

Im Browser: Datei `_vorlagen/beitrag-vorlage.qmd` oeffnen, Inhalt kopieren,
unter `beitraege/` eine neue Datei anlegen. Der Dateiname lautet immer
`JJJJ-MM-TT-kurzer-titel.qmd`, also z.B.
`2026-11-04-derbysieg-der-ersten.qmd`.

Der Kopf jeder Meldung:

```yaml
---
title: "Derbysieg der Ersten"
description: "Mit 3:1 gewinnt die TSG das Nachbarschaftsduell."
author: "Abteilung Fussball"
date: 2026-11-04
categories: [Fussball]
image: ../images/beitraege/derby.jpg
image-alt: "Mannschaftsfoto nach dem Spiel"
---
```

Moegliche Kategorien: `Fussball`, `Tischtennis`, `Turnen`, `Skyline Run`,
`Verein`. Die Kategorie sorgt dafuer, dass die Meldung automatisch auch auf
der Seite der Abteilung erscheint.

### Eine Trainingszeit aendern

Datei `_data/trainingszeiten.yml` oeffnen und den Eintrag aendern:

```yaml
  - abteilung: fussball
    gruppe: "F- / F2-Jugend"
    tag: "Montag"
    uhrzeit: "17:00 - 18:00"
    ort: "Sportplatz"
    leitung: "N.N."
```

Die Zeit erscheint danach ueberall automatisch: auf der Abteilungsseite, der
Mannschaftsseite und in der Gesamtuebersicht.

**Wichtig bei YAML-Dateien:** Die Einrueckung mit Leerzeichen muss stimmen -
niemals Tabulatoren verwenden. Der Bindestrich beginnt einen neuen Eintrag.

### Einen Ansprechpartner aendern

Datei `_data/ansprechpartner.yml`. Eine Person kann mehreren Abteilungen
zugeordnet sein:

```yaml
  - funktion: "Jugendleitung Fussball"
    name: "Vorname Nachname"
    mail: "jugend@tsg-niederdorfelden.de"
    telefon: ""
    abteilung: [fussball]
```

Bitte Funktionsadressen des Vereins verwenden, keine privaten
E-Mail-Adressen oder Rufnummern.

### Eine Mannschaft nach dem Saisonwechsel aktualisieren

Datei `_data/mannschaften.yml`: Liga, Trainer, Trainingszeiten und
Widget-Schluessel anpassen. Die zugehoerige Seite muss nicht angefasst werden.

### Einen Spielplan einbinden

1. Auf fussball.de die Mannschaft suchen, unter *Widget* den Schluessel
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
    ort: "Sportgelaende"
    abteilung: skyline-run
```

Vergangene Termine verschwinden von selbst - sie koennen stehen bleiben.

### Ein Bild einfuegen

1. Bild verkleinern: Beitragsbilder 1200 x 675 Pixel, moeglichst unter 300 KB.
2. Nach `images/beitraege/` legen, Dateiname klein und ohne Umlaute.
3. Im Text einbinden:

```markdown
![Die Mannschaft nach dem Spiel](../images/beitraege/derby.jpg)
```

Die Bildunterschrift in den eckigen Klammern dient auch blinden Nutzern als
Beschreibung - bitte nicht leer lassen.

**Vor dem Hochladen:** Liegt fuer alle erkennbaren Personen eine Einwilligung
vor? Bei Kindern von den Erziehungsberechtigten? Ohne Einwilligung kein Foto.

### Eine neue Seite anlegen

1. `.qmd`-Datei im passenden Ordner anlegen, z.B.
   `turnen/sportabzeichen.qmd`.
2. Kopf einfuegen:

```yaml
---
title: "Sportabzeichen"
description: "Abnahme des Deutschen Sportabzeichens bei der TSG."
---
```

3. In `_quarto.yml` die Seite an zwei Stellen eintragen: im `navbar`-Menue der
   Abteilung und in der passenden `sidebar`.

---

## Formatierung (Markdown)

```markdown
## Ueberschrift der zweiten Ebene
### Ueberschrift der dritten Ebene

**fett**, *kursiv*

- Aufzaehlung
- zweiter Punkt

1. Nummerierte Liste
2. zweiter Punkt

[Linktext](https://www.example.de)
[Link auf eigene Seite](../fussball/index.qmd)

> Zitat

| Spalte A | Spalte B |
|----------|----------|
| Wert     | Wert     |

: Tabellenueberschrift {.tsg-table}
```

Hinweiskasten in Vereinsfarben:

```markdown
::: {.tsg-infobox}
**Achtung:** Das Training faellt in den Ferien aus.
:::
```

Schaltflaeche:

```markdown
[Mitglied werden](../verein/mitgliedschaft.qmd){.btn .btn-primary}
```

---

## Vor der Veroeffentlichung pruefen

```bash
Rscript R/pruefe_inhalte.R
```

Das Skript meldet fehlerhafte YAML-Dateien, fehlende Seiten, fehlende Bilder,
Beitraege ohne Datum sowie alle noch offenen Platzhalter (`TODO`, `N.N.`).
Dieselbe Pruefung laeuft automatisch bei jedem Push.

---

## Haeufige Fehler

| Problem | Ursache | Loesung |
|---|---|---|
| Beitrag erscheint nicht | `draft: true` steht noch im Kopf | Zeile loeschen |
| Beitrag steht an falscher Stelle | Datum im Dateinamen oder im Kopf falsch | beides angleichen |
| Beitrag fehlt auf der Abteilungsseite | Kategorie fehlt oder ist falsch geschrieben | `categories: [Fussball]` pruefen |
| Bild wird nicht angezeigt | Pfad oder Gross-/Kleinschreibung falsch | Pfad beginnt mit `../images/` |
| Seite baut nicht mehr | Einrueckung in einer YAML-Datei | Leerzeichen statt Tabulator, Doppelpunkte pruefen |
| Aenderung nicht sichtbar | noch nicht nach `main` freigegeben | Pull Request stellen |

---

## Umlaute

In Dateinamen und in `_data/`-Dateien werden Umlaute umschrieben
(`ae`, `oe`, `ue`, `ss`). Im Fliesstext der Beitraege koennen Umlaute normal
geschrieben werden.

---

## Wenn etwas schiefgeht

Jede Aenderung ist in GitHub gespeichert und laesst sich rueckgaengig machen:
Im Repository unter **Commits** die fehlerhafte Aenderung oeffnen und
**Revert** waehlen. Es kann nichts dauerhaft kaputtgehen.
