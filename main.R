# CSC 112 Capstone Project
# U.S. Airport and Flight Route Explorer
# November 2026

# Package imports
library(DBI)
library(duckdb)
library(dplyr)
library(nycflights13)

# Database connection
  ##Establish Connection
con <- dbConnect(duckdb())

  ##Create SQL View
dbExecute(con, "CREATE OR REPLACE VIEW flights AS 
          SELECT * 
          FROM read_parquet('bts_2025.parquet')")

# Airport lookup function
airport_lookup <- function(code){
  airports |>
    filter(faa == toupper(code))
}

# Airport summary function
airport_summary <- function(code){
  code <- toupper(code)
  
  stats <- dbGetQuery(con, "SELECT COUNT (*) AS total_flights,
                      AVG(dep_delay) AS avg_dep_delay, 
                      AVG(arr_delay) AS avg_arr_delay, 
                      AVG(cancelled) * 100 AS cancellation_rate,
                      COUNT(DISTINCT dest) AS unique_destinations
                      FROM flights
                      WHERE origin = ?", params = list(code))
  return(stats)
}

# Formatted summary function

display_summary <- function(code){
  code <- toupper(code)
  info <- airport_lookup(code)
  if(nrow(info) == 0){
    cat("Airport not found. \n")
    return(NULL)
  }
  stats <- airport_summary(code)
  cat("===============================\n")
  cat("       Airport Summary\n")
  cat("===============================\n")
  cat("Geographic Information\n")
  cat("_____________________________________\n")
  cat("Airport: ", info$name, "\n")
  cat("IATA Code: ", info$faa, "\n")
  cat("Longitude: ", info$lon, "\n")
  cat("Latitude: ", info$lat, "\n")
  cat("Time Zone: ", info$tzone, "\n")
  cat("Elevation: ", info$alt, "ft","\n")
  cat("\n2025 Flight Statistics\n")
  cat("_____________________________________\n")
  cat("Scheduled Departures: ", stats$total_flights, "\n")
  cat("Average Daily Departures: ", round(stats$total_flights/365, 2), "\n")
  cat("Average Departure Delay: ", round(stats$avg_dep_delay, 2), "mins","\n")
  cat("Average Arrival Delay: ", round(stats$avg_arr_delay, 2), "mins","\n")
  cat("Cancellation Rate: ", round(stats$cancellation_rate, 2), "%", "\n")
  cat("Total Unique Destinations Serviced: ", stats$unique_destinations, "\n")
  cat("===============================\n")
  
}

# Airport comparison function
airport_comparison <- function(code1, code2){
  info1 <- airport_lookup(code1)
  info2 <- airport_lookup(code2)
  
  if(nrow(info1) == 0 || nrow(info2) == 0){
    cat("One or both airports entered cannot be found.\n")
    return(NULL)
  }
  
  stats1 <- airport_summary(code1)
  stats2 <- airport_summary(code2)
  
  cat("==================================\n")
  cat("       Airport Comparison\n")
  cat("==================================\n")
  cat("\nAirport 1: ", info1$name, "\n")
  cat("\nAirport 2: ", info2$name, "\n")
  cat("__________________________________\n")
  comparison <- data.frame(
    Metric = c("Elevation (ft)", "Scheduled Departures", "Avg Daily Departures", "Avg Departure Delay (min)",
               "Avg Arrival Delay (min)", "Cancellation Rate (%)", "Unique Destinations"),
    Airport1 = c(info1$alt, stats1$total_flights, round(stats1$total_flights/365, 2), 
                 round(stats1$avg_dep_delay, 2), round(stats1$avg_arr_delay, 2), 
                 round(stats1$cancellation_rate, 2),
                 stats1$unique_destinations),
    Airport2 = c(info2$alt, stats2$total_flights, round(stats2$total_flights/365, 2), 
                 round(stats2$avg_dep_delay, 2), round(stats2$avg_arr_delay, 2), 
                 round(stats2$cancellation_rate, 2),
                 stats2$unique_destinations)
  )
  colnames(comparison) <- c("Metric", info1$faa, info2$faa)
  print(comparison, row.names = FALSE)
  
  elevation_diff <- abs(info1$alt - info2$alt)
  cat("\nGeographic Comparison\n")
  cat("__________________________________\n")
  cat("Elevation Difference: ", elevation_diff, "ft\n")
  dist <- haversine(info1$lat, info1$lon, info2$lat, info2$lon)
  cat("Great Circle Distance: ", round(dist, 2), "mi\n")
}

# Haversine distance function
haversine <- function(lat1, lon1, lat2, lon2){
  r = 3959
  #convert to radians
  lat1 <- lat1*(pi/180)
  lon1 <- lon1*(pi/180)
  lat2 <- lat2*(pi/180)
  lon2 <- lon2*(pi/180)
  
  #differences
  dlat <- lat2-lat1
  dlon <- lon2-lon1
  
  #haversine formula
  a <- sin(dlat/2)^2 + cos(lat1)*cos(lat2)*sin(dlon/2)^2
  c <- 2* asin(sqrt(min(1, a)))
  dist <- r*c
  return(dist)
}


# Main program
while(TRUE){
  cat("\n\n")
  cat("======================================\n")
  cat("        U.S. Airport Explorer\n")
  cat(".       By: Charlie Griffiths\n")
  cat("                v1.0.\n")
  cat("======================================\n")
  cat("Choose an option below:\n")
  cat("1. Airport Summary\n")
  cat("2. Airport Comparison\n")
  cat("3. Exit\n")
  choice <- readline("Select an Option: 1, 2, or 3.: ")
  
  while(choice != 1 && choice != 2 && choice != 3){
    choice <- readline("Please choose a valid option: 1, 2, or 3.")
  }
  if(choice == "1"){
    code <- readline("Enter your desired IATA code:")
    display_summary(code)
  } else if (choice == "2"){
    code1 <- readline("Enter your first IATA code to compare:")
    code2 <- readline("Enter your second IATA code to compare:")
    airport_comparison(code1, code2)
    cat("================================")
  } else if (choice == "3"){
    cat("\nShutting down U.S. Airport Explorer...")
    cat("\n================================")
    cat("\nThank you for using U.S. Airport Explorer!\n")
    break
  }
}



