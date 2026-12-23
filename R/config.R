# League used for Version 1
LEAGUE <- "NBA"

# Seasons used for analysis (represented by their ending year)
SEASONS <- 2020:2026
DEVELOPMENT_SEASONS <- 2020:2024
VALIDATION_SEASONS <- 2022:2024
TEST_SEASONS <- 2025:2026

# Data directories
RAW_DIR <- file.path("data", "raw", tolower(LEAGUE))
PROCESSED_DIR <- file.path("data", "processed")
METADATA_DIR <- file.path("data", "metadata")