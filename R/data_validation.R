# Validate that shooting counts are logical
validate_shooting_counts <- function(makes, attempts) {
  
  if (!is.numeric(makes) || !is.numeric(attempts)) {
    stop("Shooting counts must be numeric.")
  }
  
  if (length(makes) != length(attempts)) {
    stop("Makes and attempts must have equal lengths.")
  }
  
  if (any(!is.finite(makes)) || any(!is.finite(attempts))) {
    stop("Shooting counts contain missing or non-finite values.")
  }
  
  if (any(makes < 0) || any(attempts < 0)) {
    stop("Shooting counts cannot be negative.")
  }
  
  if (any(makes %% 1 != 0) || any(attempts %% 1 != 0)) {
    stop("Shooting counts must be whole numbers.")
  }
  
  if (any(makes > attempts)) {
    stop("Shooting makes cannot exceed attempts.")
  }
  
  invisible(TRUE)
}


# Validate a single season of NBA player box score data
validate_nba_player_box <- function(player_box, season) {
  
  required_columns <- c(
    "season",
    "season_type",
    "game_id",
    "game_date",
    "athlete_id",
    "athlete_display_name",
    "team_id",
    "minutes",
    "did_not_play",
    "three_point_field_goals_made",
    "three_point_field_goals_attempted",
    "free_throws_made",
    "free_throws_attempted"
  )
  
  if (!is.data.frame(player_box) || nrow(player_box) == 0) {
    stop("Player box scores must be a non-empty data frame.")
  }
  
  # Verify required columns
  missing_columns <- setdiff(
    required_columns,
    names(player_box)
  )
  
  if (length(missing_columns) > 0) {
    stop(
      "Missing required columns: ",
      paste(missing_columns, collapse = ", ")
    )
  }
  
  # Verify requested season
  if (anyNA(player_box$season) ||
      any(player_box$season != season)) {
    stop("Unexpected or missing season values.")
  }
  
  # Verify identifiers and game information
  key_columns <- c(
    "athlete_id",
    "game_id",
    "team_id",
    "game_date",
    "season_type"
  )
  
  if (anyNA(player_box[key_columns])) {
    stop("Missing identifiers or game information.")
  }
  
  # Verify unique player-game observations
  if (anyDuplicated(player_box[c("athlete_id", "game_id")]) > 0) {
    stop("Duplicate player-game records detected.")
  }
  
  # Verify participation information
  if (!is.logical(player_box$did_not_play) ||
      anyNA(player_box$did_not_play)) {
    stop("Invalid or missing participation indicators.")
  }
  
  # Isolate participating players for shooting validation
  played <- player_box[!player_box$did_not_play, ]
  
  if (nrow(played) == 0) {
    stop("No participating players found.")
  }
  
  # Validate three-point shooting
  validate_shooting_counts(
    makes = played$three_point_field_goals_made,
    attempts = played$three_point_field_goals_attempted
  )
  
  # Validate free-throw shooting
  validate_shooting_counts(
    makes = played$free_throws_made,
    attempts = played$free_throws_attempted
  )
  
  invisible(TRUE)
}


# Check if data remains the same after saving to Parquet file
check_round_trip <- function(original, restored) {
  if (!identical(dim(original), dim(restored)) ||
      !identical(names(original), names(restored))) {
    stop("Dataset dimensions or column names changed.")
  }
  
  original <- dplyr::arrange(original, game_id, athlete_id)
  restored <- dplyr::arrange(restored, game_id, athlete_id)
  
  for (column in names(original)) {
    comparison <- all.equal(
      original[[column]],
      restored[[column]],
      tolerance = 0,
      check.attributes = FALSE,
      check.tzone = FALSE
    )
    
    if (!isTRUE(comparison)) {
      stop("Parquet values changed in ", column)
    }
  }
  invisible(TRUE)
}