# Collect NBA player box scores for a single season
collect_nba_player_box <- function(season) {
  player_box <- hoopR::load_nba_player_box(
    seasons = season
  )
  if (is.null(player_box) || nrow(player_box) == 0) {
    stop("No NBA player box scores returned for season ", season)
  }
  player_box
}


# Save a data frame as a Parquet file
save_parquet <- function(data, path, overwrite = FALSE) {
  
  if (!is.data.frame(data) || nrow(data) == 0) {
    stop("Data must be a non-empty data frame.")
  }
  
  if (file.exists(path) && !overwrite) {
    stop("File already exists: ", path)
  }
  
  directory <- dirname(path)
  
  if (!dir.exists(directory)) {
    dir.create(directory, recursive = TRUE)
  }
  
  con <- DBI::dbConnect(duckdb::duckdb())
  
  on.exit(DBI::dbDisconnect(con), add = TRUE)
  
  duckdb::duckdb_register(
    con,
    "data_to_save",
    data
  )
  
  query <- paste(
    "COPY data_to_save TO",
    DBI::dbQuoteString(con, path),
    "(FORMAT PARQUET)"
  )
  
  DBI::dbExecute(con, query)
  
  invisible(path)
}


# Read a Parquet file into an R data frame
read_parquet <- function(path) {
  
  if (!file.exists(path)) {
    stop("File does not exist: ", path)
  }
  
  con <- DBI::dbConnect(duckdb::duckdb())
  
  on.exit(DBI::dbDisconnect(con), add = TRUE)
  
  query <- paste0(
    "SELECT * FROM read_parquet(",
    DBI::dbQuoteString(con, path),
    ")"
  )
  
  DBI::dbGetQuery(con, query)
}


# Create a metadata record for collected NBA box score data
create_nba_box_manifest <- function(
    player_box,
    season,
    path,
    retrieved_at
) {
  
  source_url <- paste0(
    "https://github.com/sportsdataverse/",
    "sportsdataverse-data/releases/download/",
    "espn_nba_player_boxscores/player_box_",
    season,
    ".rds"
  )
  
  data.frame(
    league = "NBA",
    dataset = "player_box",
    season = season,
    source_provider = "ESPN",
    distribution_source = "SportsDataverse",
    source_function = "hoopR::load_nba_player_box",
    source_url = source_url,
    retrieved_at_utc = format(
      retrieved_at,
      format = "%Y-%m-%dT%H:%M:%SZ",
      tz = "UTC"
    ),
    package_version = as.character(
      utils::packageVersion("hoopR")
    ),
    file_path = path,
    row_count = nrow(player_box),
    column_count = ncol(player_box),
    game_count = length(unique(player_box$game_id))
  )
}