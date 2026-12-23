# Run from the project root with source("scripts/01_collect_data.R").
source("R/config.R")
source("R/data_collection.R")
source("R/data_validation.R")

# Official totals of regular season games by season ending year (Basketball Reference)
# https://www.basketball-reference.com/leagues/NBA_stats_totals.html
expected <- c(
  "2020" = 1059L,
  "2021" = 1080L,
  "2022" = 1230L,
  "2023" = 1230L,
  "2024" = 1230L,
  "2025" = 1230L,
  "2026" = 1230L
)

if (LEAGUE != "NBA" || !identical(sort(as.integer(SEASONS)), 2020:2026)) {
  stop("Check LEAGUE and SEASONS in R/config.R. This script expects NBA 2020-2026.")
}

dir.create(RAW_DIR, recursive = TRUE, showWarnings = FALSE)
dir.create(METADATA_DIR, recursive = TRUE, showWarnings = FALSE)
manifest_path <- file.path(METADATA_DIR, "source_manifest.csv")
pilot_manifest_path <- file.path(METADATA_DIR, "pilot_manifest.csv")

check_round_trip <- function(original, restored) {
  if (!identical(dim(original), dim(restored)) ||
      !identical(names(original), names(restored))) {
    stop("Dataset dimensions or column names changed.")
  }
  
  a <- dplyr::arrange(original, game_id, athlete_id)
  b <- dplyr::arrange(restored, game_id, athlete_id)
  
  for (column in names(a)) {
    comparison <- all.equal(
      a[[column]],
      b[[column]],
      tolerance = 0,
      check.attributes = FALSE,
      check.tzone = FALSE
    )
    
    if(!isTRUE(comparison)) {
      stop("Parquet values changed in ", column)
    }
  }
  
  if (!identical(as.character(a$game_date), as.character(b$game_date))) {
    stop("Game dates changed during storage.")
  }
  
  invisible(TRUE)
}

# Reuse the prior manifest, or start with the one-season pilot if present.
manifest <- data.frame()
if (file.exists(manifest_path)) {
  manifest <- read.csv(manifest_path, stringsAsFactors = FALSE)
} else if (file.exists(pilot_manifest_path)) {
  manifest <- read.csv(pilot_manifest_path, stringsAsFactors = FALSE)
}

if (nrow(manifest) > 0) {
  fields <- c("league", "dataset", "season", "file_path", "retrieved_at_utc",
              "row_count", "column_count", "game_count")
  if (!all(fields %in% names(manifest)) || anyNA(manifest[fields]) ||
      any(!nzchar(manifest$retrieved_at_utc)) ||
      any(manifest$league != "NBA" | manifest$dataset != "player_box") ||
      any(!manifest$season %in% SEASONS) || anyDuplicated(manifest$season) > 0) {
    stop("Review the manifest. Expected one valid NBA player_box row per recorded season.")
  }
}

# Save a new season only after the staged Parquet file passes validation.
# Staging prevents an incorrect save from looking like a finalized season.
collect_one_season <- function(year, path) {
  original <- collect_nba_player_box(year)
  retrieved_at <- Sys.time()
  validate_nba_player_box(original, year)
  
  staged <- tempfile(tmpdir = RAW_DIR, fileext = ".parquet")
  on.exit(unlink(staged), add = TRUE)
  save_parquet(original, staged)
  restored <- read_parquet(staged)
  validate_nba_player_box(restored, year)
  check_round_trip(original, restored)
  
  record <- create_nba_box_manifest(original, year, path, retrieved_at)
  if (file.exists(path) || !file.rename(staged, path)) {
    stop("Could not install the verified file at ", path)
  }
  record
}