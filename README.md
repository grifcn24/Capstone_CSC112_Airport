1. TESTING INSTRUCTIONS
All of the source code is in the R script, main.R. In RStudio, highlight the entire program and 
run it to test it. The program only accepts 1, 2, 3 as options for choices to execute, and then only
valid IATA codes (not case sensitive). 

Due to its size, bts_2025.parquet is provided under the Releases section of the github repository.

Download the Parquet file from the v1.0 release, place it in the same project directory as main.R, 
open the RStudio project, and source the script to launch the application.

2. DESCRIPTION
This program pulls and calculates summary statistics for 352 airports across the United States,
utilizing nycflights13 airport metadata and the BTS (Bureau of Transportation Statistics) dataset of
flight records from 2025, which exceeds 7 million entries. Additionally, when comparing two airports, 
the program implements formulas to calculate elevation distance and great-circle distance using the 
haversine formula, which was also implemented as a function in the program. 

3. AI USAGE
I used AI to build on my previous introductory knowledge of SQL to teach myself how to generalize queries
so that I could connect R to the large dataset via the DuckDB engine and DBI interface. Additionally,
I used AI to help fix formatting errors and inconsistencies in the output functions to make them neater. 

4. WHAT I LEARNED/WHAT TO IMPROVE + ADD
I learned a lot about how R communicates with SQL engines and the importance of memory allocation, as 
well as how to locally analyze a very large dataset without encountering memory problems. I found the 
connection to be the most challenging aspect of the project, as I initially had a hard time understanding
how the engine and interface interacted with the dataset and with R as well. With more time, I see lots of
potential to refine the output of the functions to be much less intimidating, and to potentially integrate
an AI agent to help with this and developing a user interface rather than using a console-based program. 
Finally, adding an interactive map would be one of the most helpful and interesting features, as I could 
plot the airport locations and great circle distances as the user enters airport codes.# Capstone_CSC112_Airport
