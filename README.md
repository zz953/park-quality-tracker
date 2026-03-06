# Park Facility Issue Tracker (Supabase + Shiny)

This Shiny app lets users submit park facility issue reports and view near-real-time database summaries from a Supabase PostgreSQL database.

## Features
- Submit a new report (writes to Supabase via DBI / RPostgres)
- View:
  - counts by park
  - counts by issue type
  - most recent reports table

## Requirements
Install required R packages:
```r
install.packages(c("shiny","DT","DBI","RPostgres","dotenv"))
```
# Setup
## Create a .env file in the project root (do NOT commit it to GitHub):
```text
SUPABASE_HOST=...
SUPABASE_PORT=...
SUPABASE_DB=postgres
SUPABASE_USER=...
SUPABASE_PASSWORD=...
```

## Get these values from Supabase:Connect Connection - String - Session pooler - View parameters.

#Run the app
##From the project folder:
```r
shiny::runApp()
```