#!/usr/bin/env Rscript
# ===========================================================================
# Inhaltspruefung vor der Veroeffentlichung
#
#   Rscript R/pruefe_inhalte.R
#
# Prueft:
#   1. Sind alle _data/*.yml syntaktisch gueltig?
#   2. Verweisen alle Navigationseintraege aus _quarto.yml auf vorhandene
#      Dateien?
#   3. Haben alle Mannschaftsseiten einen Datensatz in mannschaften.yml?
#   4. Wo stehen noch TODO-Platzhalter?
#   5. Haben alle Beitraege Titel, Datum und Kategorie?
#
# Rueckgabewert 1 = Fehler gefunden (bricht die GitHub-Action ab).
# ===========================================================================

suppressPackageStartupMessages(library(yaml))

fehler  <- character()
warnung <- character()

`%||%` <- function(x, y) if (is.null(x) || length(x) == 0) y else x

melde_fehler  <- function(...) fehler  <<- c(fehler,  paste0(...))
melde_warnung <- function(...) warnung <<- c(warnung, paste0(...))

# --- 1. YAML-Dateien -------------------------------------------------------
daten <- list.files("_data", pattern = "\\.ya?ml$", full.names = TRUE)
for (d in daten) {
  ergebnis <- try(yaml::read_yaml(d), silent = TRUE)
  if (inherits(ergebnis, "try-error")) {
    melde_fehler("YAML-Fehler in ", d, ": ", attr(ergebnis, "condition")$message)
  }
}

# --- 2. Navigation ---------------------------------------------------------
konfig <- yaml::read_yaml("_quarto.yml")

hrefs <- unlist(lapply(konfig$website$navbar$left, function(e) {
  c(e$href, vapply(e$menu %||% list(), function(m) m$href %||% NA_character_, character(1)))
}), use.names = FALSE)
hrefs <- hrefs[!is.na(hrefs) & grepl("\\.qmd$", hrefs)]

for (h in unique(hrefs)) {
  if (!file.exists(h)) melde_fehler("Navigationsziel fehlt: ", h, " (in _quarto.yml)")
}

# --- 3. Mannschaften -------------------------------------------------------
teams <- yaml::read_yaml("_data/mannschaften.yml")$teams
ids   <- vapply(teams, function(t) t$id, character(1))
if (anyDuplicated(ids)) {
  melde_fehler("Doppelte Mannschafts-ID in _data/mannschaften.yml: ",
               paste(ids[duplicated(ids)], collapse = ", "))
}
for (t in teams) {
  if (is.null(t$widget) || !nzchar(t$widget)) {
    melde_warnung("Mannschaft '", t$id, "': kein Widget-Schluessel hinterlegt ",
                  "(Spielplan zeigt Platzhalter).")
  }
}

# --- 4. Platzhalter --------------------------------------------------------
quellen <- c(list.files(".", pattern = "\\.qmd$", recursive = TRUE),
             list.files("_data", pattern = "\\.ya?ml$", full.names = TRUE))
quellen <- quellen[!grepl("^_site/|^\\.quarto/", quellen)]
offen <- 0L
for (q in quellen) {
  zeilen <- readLines(q, warn = FALSE)
  treffer <- grep("TODO|N\\.N\\.", zeilen)
  if (length(treffer)) {
    offen <- offen + length(treffer)
    melde_warnung(sprintf("%-55s %d offene Platzhalter", q, length(treffer)))
  }
}

# --- 5. Beitraege ----------------------------------------------------------
beitraege <- list.files("beitraege", pattern = "\\.qmd$", full.names = TRUE)
beitraege <- beitraege[!grepl("/_", beitraege)]
for (b in beitraege) {
  zeilen <- readLines(b, warn = FALSE)
  ende <- which(zeilen == "---")
  if (length(ende) < 2) {
    melde_fehler("Beitrag ohne YAML-Kopf: ", b)
    next
  }
  kopf <- try(yaml::yaml.load(paste(zeilen[(ende[1] + 1):(ende[2] - 1)], collapse = "\n")),
              silent = TRUE)
  if (inherits(kopf, "try-error")) {
    melde_fehler("Fehlerhafter YAML-Kopf in ", b)
    next
  }
  if (is.null(kopf$title))      melde_fehler("Beitrag ohne Titel: ", b)
  if (is.null(kopf$date))       melde_fehler("Beitrag ohne Datum: ", b)
  if (is.null(kopf$categories)) melde_warnung("Beitrag ohne Kategorie: ", b)
  if (!is.null(kopf$image)) {
    bild <- file.path("beitraege", kopf$image)
    bild <- normalizePath(bild, mustWork = FALSE)
    if (!file.exists(bild)) melde_fehler("Bild nicht gefunden: ", kopf$image, " (in ", b, ")")
  }
  if (isTRUE(kopf$draft)) melde_warnung("Entwurf (nicht veroeffentlicht): ", b)
}

# --- Ausgabe ---------------------------------------------------------------
cat("\n=== Inhaltspruefung TSG-Homepage ===\n\n")
if (length(warnung)) {
  cat("Hinweise (", length(warnung), "):\n", sep = "")
  cat(paste0("  - ", warnung, collapse = "\n"), "\n\n")
}
if (length(fehler)) {
  cat("FEHLER (", length(fehler), "):\n", sep = "")
  cat(paste0("  ! ", fehler, collapse = "\n"), "\n\n")
  cat("Bitte beheben, bevor die Seite veroeffentlicht wird.\n")
  quit(status = 1)
}
cat("Keine Fehler gefunden.", offen, "offene Platzhalter (TODO / N.N.).\n")
