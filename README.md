# TSG_Homepage

Vereinshomepage der **TSG 1905 Niederdorfelden e.V.** als Quarto-Website.

Die Seite ist statisch: Quarto erzeugt aus Markdown-Dateien und YAML-Daten
fertiges HTML. Es gibt keine Datenbank, kein PHP und keinen Login - und damit
nichts, was gehackt, vergessen oder teuer gewartet werden muss.

- Struktur und Navigation orientieren sich am Aufbau von
  `rot-weiss-walldorf.de` (Trennung nach Sparten, Teaser-Slider auf der
  Startseite, Beitragsarchiv, Verbands-Widgets).
- Abteilungsgliederung und Seitenbaum folgen `tsg-niederdorfelden.de`.
- Als Vereinsrot wird ausschliesslich **CMYK 0 / 86 / 97 / 0** verwendet
  (`#e31b22`); Abstufungen entstehen nur ueber Transparenz desselben Tons.
  Ergaenzende Nichtfarben: Anthrazit `#1f2429`, Grau `#4b5563`.

---

## Schnellstart

```bash
git clone <repo-url>
cd TSG_Homepage
quarto preview          # lokale Vorschau unter http://localhost:4200
```

Voraussetzungen: [Quarto](https://quarto.org) ab 1.4 und R mit den Paketen
`yaml`, `knitr`, `rmarkdown`.

Weitere Befehle:

```bash
quarto render                       # komplette Seite nach _site/ bauen
Rscript R/pruefe_inhalte.R          # Inhalte und Links pruefen
Rscript R/neuer_beitrag.R "Titel" Fussball   # neue Meldung anlegen
```

---

## Verzeichnisstruktur

```
TSG_Homepage/
├── _quarto.yml              # Navigation, Theme, Fuss- und Kopfzeile
├── index.qmd                # Startseite (Slider, News-Teaser, Kacheln)
├── aktuelles.qmd            # Beitragsarchiv mit Filter und RSS-Feed
├── beitraege/               # eine .qmd-Datei je Meldung
├── verein/                  # "Die TSG": Vorstand, Satzung, Chronik, ...
├── fussball/                # Abteilung mit Unterordnern senioren/ und junioren/
├── tischtennis/
├── turnen/
├── skyline-run/
├── _data/                   # YAML-Daten: Mannschaften, Zeiten, Kontakte, Termine
├── _vorlagen/               # Vorlagen (wird nicht veroeffentlicht)
├── _includes/               # gemeinsame HTML-Schnipsel (wie PHP-include)
├── R/                       # Bausteine und Redaktionswerkzeuge
├── scss/tsg.scss            # Vereins-Stylesheet (Farben, Komponenten)
├── images/                  # Logo, Slider, Beitrags- und Sponsorenbilder
├── dateien/                 # PDFs: Satzung, Antraege, Ergebnislisten
└── docs/                    # Konzept und Redaktionshandbuch
```

Die URL-Struktur spiegelt diese Ordner eins zu eins wider:
`fussball/senioren/erste-mannschaft.qmd` wird zu
`/fussball/senioren/erste-mannschaft.html`.

---

## Inhalte pflegen

Es gibt drei Wege - je nach technischer Erfahrung:

| Wer | Wie | Was |
|-----|-----|-----|
| Abteilung ohne GitHub-Kenntnisse | Issue-Formular "Meldung einreichen" | Text liefern, Redaktion setzt um |
| Redaktion | "Bearbeiten"-Stift auf jeder Seite (GitHub-Web-Editor) | Text, Zeiten, Kontakte |
| Technische Betreuung | lokal mit `quarto preview` | neue Seiten, Layout, Konfiguration |

**Wichtigster Grundsatz:** Wiederkehrende Angaben stehen **einmal** in
`_data/*.yml` und werden auf allen Seiten automatisch eingesetzt. Eine
geaenderte Trainingszeit wird an einer Stelle gepflegt, nicht an fuenf.

Ausfuehrlich beschrieben in:

- [docs/REDAKTION.md](docs/REDAKTION.md) - Handbuch fuer die Webredaktion
- [docs/KONZEPT.md](docs/KONZEPT.md) - Architektur, Rollen, Veroeffentlichung

---

## Branches

| Branch | Zweck |
|--------|-------|
| `main` | Produktivstand. Jeder Push loest die Veroeffentlichung aus. |
| `develop` | Redaktionsstand. Hier sammeln sich Aenderungen bis zur Freigabe. |
| `feature` | Ausgangspunkt fuer groessere Umbauten; einzelne Arbeiten in `feature/<thema>`. |

Arbeitsweise:

```
feature/<thema>  ->  develop  ->  main  ->  live
```

Der "Bearbeiten"-Stift auf der Website schreibt bewusst nach `develop`
(eingestellt in `_quarto.yml` unter `repo-branch`) - so kann niemand
versehentlich direkt die oeffentliche Seite aendern.

---

## Veroeffentlichung

GitHub Actions uebernimmt beides automatisch:

- `.github/workflows/pruefung.yml` - prueft jeden Push auf `develop` und jeden
  Pull Request (Inhaltspruefung + Testrendern, Vorschau als Artefakt).
- `.github/workflows/veroeffentlichen.yml` - baut `main` und liefert nach
  GitHub Pages aus. Eine Variante fuer FTP-Webspace ist in der Datei als
  Kommentar hinterlegt.

Fuer eine eigene Domain die Datei `CNAME` mit dem Domainnamen im Projektstamm
anlegen; sie wird beim Rendern mit ausgeliefert.

---

## Offene Punkte

Das Repository liegt unter
<https://github.com/The-Agencies/TSG_Homepage> und ist derzeit **privat**.
Fuer die Veroeffentlichung ueber GitHub Pages muss es entweder oeffentlich
geschaltet werden oder der Account einen Plan mit Pages fuer private
Repositories haben. Alternativ die FTP-Variante in
`.github/workflows/veroeffentlichen.yml` verwenden.

Das Projekt enthaelt bewusst Platzhalter (`TODO`, `N.N.`), wo echte
Vereinsdaten gebraucht werden - Namen, Beitragssaetze, Registernummer,
Widget-Schluessel. `Rscript R/pruefe_inhalte.R` listet sie auf.

Vor dem oeffentlichen Start muessen **Impressum und Datenschutzerklaerung**
vom Vorstand geprueft und vervollstaendigt werden.
