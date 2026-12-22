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