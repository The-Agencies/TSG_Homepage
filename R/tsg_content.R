# ===========================================================================
# tsg_content.R - Bausteine für die TSG-Homepage
#
# Idee: Wiederkehrende Inhalte (Mannschaften, Trainingszeiten,
# Ansprechpartner, Sponsoren, Termine) stehen als YAML in _data/.
# Die Funktionen hier rendern daraus HTML-Bausteine - vergleichbar mit den
# PHP-includes des Vorbilds, nur datengetrieben.
#
# Verwendung in einer .qmd-Seite:
#   ```{r}
#   source("R/tsg_content.R")
#   tsg_mannschaft_steckbrief("erste-mannschaft")
#   ```
# ===========================================================================

suppressPackageStartupMessages({
  library(yaml)
  library(knitr)
})

# --- Basis -----------------------------------------------------------------

#' Liest eine YAML-Datei aus _data/
#' @param name Dateiname ohne Endung, z.B. "mannschaften"
tsg_data <- function(name) {
  pfad <- file.path("_data", paste0(name, ".yml"))
  if (!file.exists(pfad)) {
    stop("Datendatei nicht gefunden: ", pfad, call. = FALSE)
  }
  yaml::read_yaml(pfad)
}

# Interner Helfer: leere Felder abfangen
`%||%` <- function(x, y) if (is.null(x) || length(x) == 0 || identical(x, "")) y else x

# Interner Helfer: HTML direkt ausgeben
tsg_html <- function(...) {
  knitr::asis_output(paste0(..., collapse = "\n"))
}

tsg_escape <- function(x) {
  x <- as.character(x %||% "")
  x <- gsub("&", "&amp;", x, fixed = TRUE)
  x <- gsub("<", "&lt;", x, fixed = TRUE)
  x <- gsub(">", "&gt;", x, fixed = TRUE)
  x
}

# --- Tabellen --------------------------------------------------------------

#' Beliebige Liste von Datensätzen als TSG-Tabelle ausgeben
#' @param eintraege Liste von Listen (aus YAML)
#' @param spalten benannter Vektor: c("Spaltenüberschrift" = "yaml_feld")
tsg_tabelle <- function(eintraege, spalten) {
  if (length(eintraege) == 0) {
    return(tsg_html('<p class="tsg-hinweis">Noch keine Einträge hinterlegt.</p>'))
  }
  kopf <- paste0("<th>", tsg_escape(names(spalten)), "</th>", collapse = "")
  zeilen <- vapply(eintraege, function(e) {
    zellen <- vapply(spalten, function(feld) {
      wert <- e[[feld]] %||% "&ndash;"
      if (length(wert) > 1) wert <- paste(wert, collapse = ", ")
      if (grepl("^mail:", feld) || grepl("@", wert, fixed = TRUE)) {
        # E-Mail leicht verschleiert ausgeben (Spam-Schutz)
        wert <- gsub("@", "&#64;", wert, fixed = TRUE)
      }
      paste0("<td>", wert, "</td>")
    }, character(1))
    paste0("<tr>", paste(zellen, collapse = ""), "</tr>")
  }, character(1))

  tsg_html(
    '<table class="tsg-table">',
    paste0("<thead><tr>", kopf, "</tr></thead>"),
    "<tbody>", paste(zeilen, collapse = "\n"), "</tbody>",
    "</table>"
  )
}

#' Ansprechpartner einer Abteilung
tsg_ansprechpartner <- function(abteilung = NULL) {
  leute <- tsg_data("ansprechpartner")$personen
  if (!is.null(abteilung)) {
    leute <- Filter(function(p) abteilung %in% (p$abteilung %||% character()), leute)
  }
  tsg_tabelle(leute, c(
    "Funktion" = "funktion",
    "Name" = "name",
    "E-Mail" = "mail",
    "Telefon" = "telefon"
  ))
}

#' Vorstand
tsg_vorstand <- function(gremium = "vorstand") {
  leute <- tsg_data("vorstand")[[gremium]]
  tsg_tabelle(leute, c("Amt" = "amt", "Name" = "name", "E-Mail" = "mail"))
}

#' Trainingszeiten, optional nach Abteilung oder Gruppe gefiltert
tsg_trainingszeiten <- function(abteilung = NULL, gruppe = NULL) {
  zeiten <- tsg_data("trainingszeiten")$einheiten
  if (!is.null(abteilung)) {
    zeiten <- Filter(function(z) identical(z$abteilung, abteilung), zeiten)
  }
  if (!is.null(gruppe)) {
    zeiten <- Filter(function(z) identical(z$gruppe, gruppe), zeiten)
  }
  tsg_tabelle(zeiten, c(
    "Gruppe" = "gruppe",
    "Tag" = "tag",
    "Uhrzeit" = "uhrzeit",
    "Ort" = "ort",
    "Leitung" = "leitung"
  ))
}

# --- Mannschaften ----------------------------------------------------------

#' Steckbrief einer Mannschaft: Liga, Trainer, Training, Kontakt
#' @param id Schlüssel aus _data/mannschaften.yml
tsg_mannschaft_steckbrief <- function(id) {
  teams <- tsg_data("mannschaften")$teams
  team <- Filter(function(t) identical(t$id, id), teams)
  if (length(team) == 0) {
    return(tsg_html(sprintf(
      '<div class="tsg-infobox">Mannschaft <code>%s</code> ist in <code>_data/mannschaften.yml</code> noch nicht angelegt.</div>',
      tsg_escape(id)
    )))
  }
  t <- team[[1]]
  zeilen <- list(
    c("Liga", t$liga %||% NA),
    c("Spielklasse / Staffel", t$staffel %||% NA),
    c("Trainer", paste(t$trainer %||% character(), collapse = ", ")),
    c("Betreuer", paste(t$betreuer %||% character(), collapse = ", ")),
    c("Training", paste(t$training %||% character(), collapse = "<br>")),
    c("Spielstätte", t$spielstaette %||% NA),
    c("Kontakt", gsub("@", "&#64;", t$kontakt %||% NA, fixed = TRUE))
  )
  zeilen <- Filter(function(z) !is.na(z[2]) && nzchar(z[2]), zeilen)
  html <- vapply(zeilen, function(z) {
    sprintf("<tr><th scope=\"row\" style=\"width:12rem\">%s</th><td>%s</td></tr>", z[1], z[2])
  }, character(1))
  tsg_html(
    '<table class="tsg-table"><tbody>',
    paste(html, collapse = "\n"),
    "</tbody></table>"
  )
}

#' Kader einer Mannschaft
tsg_kader <- function(id) {
  teams <- tsg_data("mannschaften")$teams
  team <- Filter(function(t) identical(t$id, id), teams)
  if (length(team) == 0 || length(team[[1]]$kader %||% list()) == 0) {
    return(tsg_html('<p class="tsg-hinweis">Der Kader wird derzeit aktualisiert.</p>'))
  }
  tsg_tabelle(team[[1]]$kader, c(
    "Nr." = "nr", "Name" = "name", "Position" = "position"
  ))
}

# --- Externe Widgets (fussball.de / FuPa / click-TT) -----------------------

#' Einbindung eines externen Verbands-Angebots.
#'
#' Drei Stufen, damit die Seite nie leer aussieht:
#'   1. Widget-Schlüssel hinterlegt -> echtes fussball.de-Widget als iFrame.
#'      Den Schlüssel erzeugt der Verein im Widgetcenter von fussball.de;
#'      er ist fest an die dort eingetragene Domain gebunden.
#'   2. Nur Team-Kennung hinterlegt -> Direktlinks zu Spielplan und Tabelle
#'      der Mannschaft bei fussball.de. Funktioniert ohne Schlüssel.
#'   3. Nichts hinterlegt -> neutraler Platzhalter.
#' @param typ "fussball.de", "fupa" oder "click-tt"
#' @param id Widget-Schlüssel (fussball.de) bzw. Team-/Widget-Kennung
#' @param team_id Team-Kennung bei fussball.de (für den Direktlink)
#' @param link Vollständige Verbands-URL (z.B. click-TT-Tabelle)
#' @param hoehe Höhe in Pixeln
#' @param titel Beschriftung
tsg_widget <- function(typ = c("fussball.de", "fupa", "click-tt"),
                       id = NULL, team_id = NULL, link = NULL, hoehe = 600,
                       titel = "Spielplan & Tabelle") {
  typ <- match.arg(typ)

  # Stufe 1: echter Widget-Schlüssel -> iFrame des Verbands
  if (!is.null(id) && nzchar(id)) {
    url <- switch(typ,
      "fussball.de" = sprintf("https://www.fussball.de/widget2/-/schluessel/%s", id),
      "fupa"        = sprintf("https://widget.fupa.net/team/%s", id),
      "click-tt"    = id
    )
    return(tsg_html(sprintf(
      '<div class="tsg-widget"><iframe src="%s" height="%s" loading="lazy" title="%s"></iframe></div>',
      url, hoehe, tsg_escape(titel)
    )))
  }

  # Stufe 2: Direktlink auf die amtliche Verbandsseite
  if (identical(typ, "fussball.de") && !is.null(team_id) && nzchar(team_id)) {
    link <- sprintf("https://www.fussball.de/mannschaft/-/-/-/team-id/%s", team_id)
  }
  if (!is.null(link) && nzchar(link)) {
    quelle <- switch(typ,
      "fussball.de" = c("fussball.de", "Spielplan, Ergebnisse und Tabelle führt der Hessische Fußball-Verband bei fussball.de."),
      "click-tt"    = c("click-TT", "Spielplan, Ergebnisse und Tabelle führt der Hessische Tischtennis-Verband in click-TT."),
      "fupa"        = c("FuPa", "Spielplan, Ergebnisse und Tabelle stehen bei FuPa.")
    )
    return(tsg_html(sprintf(
      '<div class="tsg-widget"><div class="tsg-widget-links">
         <strong>%s</strong>
         <p>%s Dort stehen immer die amtlichen Daten.</p>
         <p class="tsg-widget-buttons">
           <a class="btn btn-primary btn-sm" href="%s" target="_blank" rel="noopener">Bei %s ansehen</a>
         </p>
       </div></div>',
      tsg_escape(titel), tsg_escape(quelle[2]), link, tsg_escape(quelle[1])
    )))
  }

  # Stufe 3: neutraler Platzhalter
  tsg_html(sprintf(
    '<div class="tsg-widget"><div class="tsg-widget-placeholder"><strong>%s</strong><br>
     Hier wird das %s-Widget eingebunden, sobald der Widget-Schlüssel in
     <code>_data/mannschaften.yml</code> hinterlegt ist.</div></div>',
    tsg_escape(titel), tsg_escape(typ)
  ))
}

#' Widget einer Mannschaft direkt aus _data/mannschaften.yml aufrufen.
#' Nimmt Typ, Schlüssel und Team-Kennung aus dem Datensatz.
#' @param id Schlüssel aus _data/mannschaften.yml
tsg_mannschaft_widget <- function(id, titel = "Spielplan & Tabelle", hoehe = 600) {
  teams <- tsg_data("mannschaften")$teams
  team <- Filter(function(t) identical(t$id, id), teams)
  if (length(team) == 0) return(tsg_widget("fussball.de", titel = titel))
  t <- team[[1]]
  tsg_widget(
    typ     = t$widget_typ %||% "fussball.de",
    id      = t$widget %||% "",
    team_id = t$fussball_de_team_id %||% "",
    link    = t$verbandslink %||% "",
    hoehe   = hoehe,
    titel   = titel
  )
}

# --- Jugendspielgemeinschaft ----------------------------------------------

#' Mannschaften der JSG Gronau-Dorfelden mit TSG-Beteiligung.
#' Je Mannschaft eine Karte mit Jahrgängen, Trainingszeiten, Trainerteam
#' und Link zur Mannschaftsseite der JSG - dort stehen auch die
#' Mannschaftsfotos. Das Feld "bild" ist für eigene Fotos der TSG
#' vorgesehen und bleibt leer, solange keine vorliegen.
#' @param basis Pfad-Praefix, wenn die Seite in einem Unterordner liegt
#' @param nur Namen der gewünschten Mannschaften (NULL = alle)
tsg_jsg_mannschaften <- function(basis = "", nur = NULL) {
  teams <- tsg_data("jsg_mannschaften")$mannschaften
  if (!is.null(nur)) {
    teams <- Filter(function(t) t$name %in% nur, teams)
  }
  if (length(teams) == 0) {
    return(tsg_html('<p class="tsg-hinweis">Keine Mannschaften hinterlegt.</p>'))
  }

  karten <- vapply(teams, function(t) {
    bild <- if (nzchar(t$bild %||% "")) {
      sprintf('<img src="%s%s" alt="Mannschaftsfoto %s" loading="lazy">',
              basis, t$bild, tsg_escape(t$name))
    } else {
      ""
    }
    zusatz <- if (nzchar(t$zusatz %||% "")) {
      sprintf('<span class="tsg-jsg-zusatz">%s</span>', tsg_escape(t$zusatz))
    } else {
      ""
    }
    zeilen <- character()
    if (nzchar(t$jahrgaenge %||% "")) {
      zeilen <- c(zeilen, sprintf("<dt>Jahrgänge</dt><dd>%s</dd>", tsg_escape(t$jahrgaenge)))
    }
    if (length(t$training %||% character()) > 0) {
      zeilen <- c(zeilen, sprintf("<dt>Training</dt><dd>%s</dd>",
                                  paste(tsg_escape(unlist(t$training)), collapse = "<br>")))
    }
    if (length(t$trainer %||% character()) > 0) {
      zeilen <- c(zeilen, sprintf("<dt>Trainerteam</dt><dd>%s</dd>",
                                  paste(tsg_escape(unlist(t$trainer)), collapse = ", ")))
    }
    if (nzchar(t$mail %||% "")) {
      zeilen <- c(zeilen, sprintf("<dt>Kontakt</dt><dd>%s</dd>",
                                  gsub("@", "&#64;", t$mail, fixed = TRUE)))
    }
    hinweis <- if (nzchar(t$hinweis %||% "")) {
      sprintf('<p class="tsg-jsg-hinweis">%s</p>', tsg_escape(t$hinweis))
    } else {
      ""
    }
    sprintf(
      '<article class="tsg-jsg-karte">%s<div class="tsg-jsg-inhalt">
         <h3>%s</h3>%s%s<dl>%s</dl>
         <p><a class="btn btn-primary btn-sm" href="%s" target="_blank" rel="noopener">Mannschaftsseite der JSG</a></p>
       </div></article>',
      bild, tsg_escape(t$name), zusatz, hinweis,
      paste(zeilen, collapse = ""), t$link
    )
  }, character(1))

  tsg_html('<div class="tsg-jsg-liste">', paste(karten, collapse = "\n"), "</div>")
}

# --- Startseite ------------------------------------------------------------

#' Freie Kachelnavigation (z.B. Mannschaften einer Abteilung)
#' @param kacheln Liste von list(titel=, text=, link=)
#' Beispiel:
#'   tsg_kacheln(list(
#'     list(titel = "1. Mannschaft", text = "Spielplan und Tabelle.",
#'          link = "senioren/erste-mannschaft.qmd")))
tsg_kacheln <- function(kacheln) {
  html <- vapply(kacheln, function(k) {
    sprintf(
      '<a class="tsg-tile" href="%s"><div class="tsg-tile-title">%s</div><p class="tsg-tile-text">%s</p></a>',
      k$link, tsg_escape(k$titel), tsg_escape(k$text %||% "")
    )
  }, character(1))
  tsg_html('<div class="tsg-abteilungen">', paste(html, collapse = "\n"), "</div>")
}

#' Kachelnavigation der Abteilungen
#' @param basis Pfad-Präfix, wenn die Seite in einem Unterordner liegt
#'   (z.B. "../" für verein/index.qmd)
tsg_abteilungskacheln <- function(basis = "") {
  abt <- tsg_data("abteilungen")$abteilungen
  kacheln <- vapply(abt, function(a) {
    sprintf(
      '<a class="tsg-tile" href="%s%s"><div class="tsg-tile-title">%s</div><p class="tsg-tile-text">%s</p></a>',
      basis, a$link, tsg_escape(a$name), tsg_escape(a$kurz %||% "")
    )
  }, character(1))
  tsg_html('<div class="tsg-abteilungen">', paste(kacheln, collapse = "\n"), "</div>")
}

#' Bootstrap-Karussell für die Startseite (Slider wie beim Vorbild)
tsg_karussell <- function() {
  slides <- tsg_data("slider")$slides
  if (length(slides) == 0) return(invisible(NULL))

  indikatoren <- vapply(seq_along(slides), function(i) {
    sprintf('<button type="button" data-bs-target="#tsgCarousel" data-bs-slide-to="%d"%s aria-label="Slide %d"></button>',
            i - 1L, if (i == 1L) ' class="active" aria-current="true"' else "", i)
  }, character(1))

  items <- vapply(seq_along(slides), function(i) {
    s <- slides[[i]]
    link <- s$link %||% ""
    titel <- tsg_escape(s$titel)
    if (nzchar(link)) titel <- sprintf('<a href="%s" class="text-white text-decoration-none">%s</a>', link, titel)
    sprintf(
      '<div class="carousel-item%s"><img src="%s" alt="%s"><div class="carousel-caption">%s<h3>%s</h3><p>%s</p></div></div>',
      if (i == 1L) " active" else "",
      s$bild, tsg_escape(s$titel),
      if (!is.null(s$kicker)) sprintf('<span class="tsg-kicker">%s</span>', tsg_escape(s$kicker)) else "",
      titel, tsg_escape(s$text %||% "")
    )
  }, character(1))

  tsg_html(
    '<div id="tsgCarousel" class="carousel slide tsg-carousel" data-bs-ride="carousel">',
    '<div class="carousel-indicators">', paste(indikatoren, collapse = ""), "</div>",
    '<div class="carousel-inner">', paste(items, collapse = "\n"), "</div>",
    '<button class="carousel-control-prev" type="button" data-bs-target="#tsgCarousel" data-bs-slide="prev">',
    '<span class="carousel-control-prev-icon" aria-hidden="true"></span><span class="visually-hidden">Zurück</span></button>',
    '<button class="carousel-control-next" type="button" data-bs-target="#tsgCarousel" data-bs-slide="next">',
    '<span class="carousel-control-next-icon" aria-hidden="true"></span><span class="visually-hidden">Weiter</span></button>',
    "</div>"
  )
}

#' Nächste Termine (vergangene werden automatisch ausgeblendet)
tsg_termine <- function(anzahl = 6, abteilung = NULL) {
  termine <- tsg_data("termine")$termine
  if (!is.null(abteilung)) {
    termine <- Filter(function(x) identical(x$abteilung, abteilung), termine)
  }
  heute <- Sys.Date()
  termine <- Filter(function(x) as.Date(x$datum) >= heute, termine)
  termine <- termine[order(vapply(termine, function(x) as.character(x$datum), character(1)))]
  termine <- utils::head(termine, anzahl)
  if (length(termine) == 0) {
    return(tsg_html('<p class="tsg-hinweis">Aktuell sind keine Termine eingetragen.</p>'))
  }
  for (i in seq_along(termine)) {
    termine[[i]]$datum_de <- format(as.Date(termine[[i]]$datum), "%d.%m.%Y")
  }
  tsg_tabelle(termine, c(
    "Datum" = "datum_de", "Uhrzeit" = "uhrzeit",
    "Veranstaltung" = "titel", "Ort" = "ort"
  ))
}

#' Sponsorenleiste
tsg_sponsoren <- function(stufe = NULL) {
  s <- tsg_data("sponsoren")$sponsoren
  if (!is.null(stufe)) s <- Filter(function(x) identical(x$stufe, stufe), s)
  if (length(s) == 0) {
    return(tsg_html('<p class="tsg-hinweis">Partnerliste wird gepflegt.</p>'))
  }
  logos <- vapply(s, function(x) {
    img <- if (!is.null(x$logo) && file.exists(x$logo)) {
      sprintf('<img src="/%s" alt="%s">', x$logo, tsg_escape(x$name))
    } else {
      sprintf('<span class="tsg-tile-title">%s</span>', tsg_escape(x$name))
    }
    if (nzchar(x$web %||% "")) {
      sprintf('<a href="%s" title="%s" target="_blank" rel="noopener">%s</a>',
              x$web, tsg_escape(x$name), img)
    } else {
      img
    }
  }, character(1))
  tsg_html('<div class="tsg-sponsoren">', paste(logos, collapse = "\n"), "</div>")
}

#' Vereins-Stammdaten als Kontaktblock
tsg_kontaktblock <- function() {
  v <- tsg_data("verein")
  tsg_html(sprintf(
    '<div class="tsg-infobox"><strong>%s</strong><br>%s<br>%s %s<br><br>
     E-Mail: %s<br>Telefon: %s</div>',
    tsg_escape(v$name), tsg_escape(v$strasse),
    tsg_escape(v$plz), tsg_escape(v$ort),
    gsub("@", "&#64;", v$mail %||% "", fixed = TRUE),
    tsg_escape(v$telefon %||% "")
  ))
}

#' Stand-Hinweis am Seitenende
tsg_stand <- function() {
  tsg_html(sprintf('<span class="tsg-stand">Stand: %s</span>', format(Sys.Date(), "%d.%m.%Y")))
}
