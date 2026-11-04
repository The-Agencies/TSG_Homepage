#!/usr/bin/env Rscript
# ===========================================================================
# Neuen Beitrag anlegen
#
#   Rscript R/neuer_beitrag.R "Titel der Meldung" [Kategorie] [Autor]
#
# Beispiel:
#   Rscript R/neuer_beitrag.R "Derbysieg der Ersten" Fussball "Abteilung Fussball"
#
# Erzeugt beitraege/JJJJ-MM-TT-titel-der-meldung.qmd mit draft: true.
# Nach dem Schreiben: draft auf false setzen (oder Zeile loeschen).
# ===========================================================================

args <- commandArgs(trailingOnly = TRUE)

if (length(args) < 1) {
  cat("Verwendung: Rscript R/neuer_beitrag.R \"Titel\" [Kategorie] [Autor]\n")
  cat("Kategorien: Fussball | Tischtennis | Turnen | Skyline Run | Verein\n")
  quit(status = 1)
}

titel     <- args[1]
kategorie <- if (length(args) >= 2) args[2] else "Verein"
autor     <- if (length(args) >= 3) args[3] else "TSG Niederdorfelden"

# --- Dateinamen aus dem Titel ableiten -------------------------------------
slug <- tolower(titel)
slug <- gsub("ä", "ae", slug); slug <- gsub("ö", "oe", slug)
slug <- gsub("ü", "ue", slug); slug <- gsub("ß", "ss", slug)
slug <- gsub("[^a-z0-9]+", "-", slug)
slug <- gsub("(^-|-$)", "", slug)
slug <- substr(slug, 1, 60)

datum <- format(Sys.Date(), "%Y-%m-%d")
pfad  <- file.path("beitraege", sprintf("%s-%s.qmd", datum, slug))

if (file.exists(pfad)) {
  stop("Es gibt bereits eine Datei mit diesem Namen: ", pfad, call. = FALSE)
}

inhalt <- sprintf('---
title: "%s"
description: "TODO: Ein bis zwei Saetze Anreisser fuer die Teaser-Kachel."
author: "%s"
date: %s
categories: [%s]
# image: ../images/beitraege/DATEINAME.jpg
# image-alt: "Kurze Bildbeschreibung"
draft: true
---

TODO: Der erste Absatz beantwortet Wer, Was, Wann und Wo.

## Zwischenueberschrift

TODO: Fliesstext.

::: {.tsg-infobox}
TODO: Optionaler Hinweiskasten - oder diesen Block loeschen.
:::
', titel, autor, datum, kategorie)

writeLines(inhalt, pfad, useBytes = TRUE)

cat("Beitrag angelegt:", pfad, "\n")
cat("1. Datei bearbeiten\n")
cat("2. 'draft: true' entfernen, sobald der Beitrag erscheinen soll\n")
cat("3. Vorschau:  quarto preview\n")
