# Load project configuration and functions ----

# Run from the project root with source("scripts/01_collect_data.R").
source("R/config.R")
source("R/data_collection.R")
source("R/data_validation.R")

if (LEAGUE != "NBA") {
  stop("This script currently supports NBA data only.")
}

# Prepare storage directories ----

dir.create(RAW_DIR, recursive = TRUE, showWarnings = FALSE)
dir.create(METADATA_DIR, recursive = TRUE, showWarnings = FALSE)

manifest_path <- file.path(METADATA_DIR, "source_manifest.csv")
pilot_manifest_path <- file.path(METADATA_DIR, "pilot_manifest.csv")

# Load and validate the source manifest ----

manifest <- data.frame()

if (file.exists(manifest_path)) {
  manifest <- read.csv(manifest_path)
} else if (file.exists(pilot_manifest_path)) {
  manifest <- read.csv(pilot_manifest_path)
}

if (nrow(manifest) > 0) {
  required_fields <- c(
    "season",
    "file_path",
    "retrieved_at_utc",
    "row_count",
    "column_count",
    "game_count"
  )
  missing_fields <- setdiff(required_fields, names(manifest))
  
  if (length(missing_fields) > 0) {
    stop(
      "Missing manifest columns: ",
      paste(missing_fields, collapse = ", ")
    )
  }
  if (anyNA(manifest[required_fields])) {
    stop("Missing values detected in the manifest.")
  }
  if (anyDuplicated(manifest$season) > 0) {
    stop("Duplicate seasons detected in the manifest.")
  }
  if (any(!manifest$season %in% SEASONS)) {
    stop("Unexpected seasons detected in the manifest.")
  }
}

# Collect and verify a single season ----

collect_one_season <- function(year, path) {
  
  original <- collect_nba_player_box(year)
  retrieved_at <- Sys.time()
  validate_nba_player_box(original, year)
  
  staged <- tempfile(tmpdir = RAW_DIR, fileext = ".parquet")
  on.exit(unlink(staged), add = TRUE)
  
  save_parquet(original, staged)
  restored <- read_parquet(staged)
  check_round_trip(original, restored)
  
  record <- create_nba_box_manifest(original, year, path, retrieved_at)
  if (file.exists(path) || !file.rename(staged, path)) {
    stop("Could not save the verified Parquet file at ", path)
  }
  record
}

# Collect historical NBA player box scores ----

for (year in SEASONS) {
  path <- file.path(RAW_DIR, paste0("player_box_", year, ".parquet"))
  
  message("Season ", year, " | ", path)
  
  if (file.exists(path)) {
    message("  Reusing and validating existing data.")
    
    if (nrow(manifest) == 0L) {
      stop("No manifest record available for ", path)
    }
    
    record <- manifest |>
      dplyr::filter(season == year)
    
    if (nrow(record) != 1L || record$file_path != path) {
      stop("Missing or mismatched manifest entry for ", path)
    }
    
    box <- read_parquet(path)
    validate_nba_player_box(box, year)
    
    if (nrow(box) != record$row_count ||
        ncol(box) != record$column_count ||
        length(unique(box$game_id)) != record$game_count) {
      stop("File counts disagree with the manifest for ", year)
    }
    
  } else {
    message("  Downloading and verifying a new season.")
    
    record <- collect_one_season(year, path)
    
    # A tracked manifest may exist without the corresponding raw files.
    if (nrow(manifest) > 0L) {
      manifest <- manifest |>
        dplyr::filter(season != year)
    }
    
    manifest <- dplyr::bind_rows(manifest, record) |>
      dplyr::arrange(season)
    
    write.csv(manifest, manifest_path, row.names = FALSE)
  }
}

# Verify collection completeness ----

stopifnot(
  nrow(manifest) == length(SEASONS),
  setequal(manifest$season, SEASONS),
  all(file.exists(manifest$file_path))
)

message("Verified ", nrow(manifest), " raw season files.")