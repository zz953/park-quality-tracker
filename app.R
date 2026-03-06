library(shiny)
library(DBI)
library(RPostgres)
library(dotenv)
library(DT)

# Load .env (local project file)
dotenv::load_dot_env(file = "/cloud/project/.env")

db_connect <- function() {
  DBI::dbConnect(
    RPostgres::Postgres(),
    host = Sys.getenv("SUPABASE_HOST"),
    port = as.integer(Sys.getenv("SUPABASE_PORT")),
    dbname = Sys.getenv("SUPABASE_DB"),
    user = Sys.getenv("SUPABASE_USER"),
    password = Sys.getenv("SUPABASE_PASSWORD"),
    sslmode = "require"
  )
}

ui <- fluidPage(
  titlePanel("Park Facility Issue Tracker"),
  
  sidebarLayout(
    sidebarPanel(
      selectInput("park_name", "Park", choices = c(
        "Riverside Park", "Flushing Meadows", "Van Cortlandt Park",
        "Central Park", "Prospect Park"
      )),
      selectInput("issue_type", "Issue Type", choices = c(
        "Restroom", "Trash", "Lighting", "Trail", "Signage"
      )),
      numericInput("severity", "Severity (1–5)", value = 3, min = 1, max = 5),
      textInput("notes", "Notes (optional)", value = ""),
      actionButton("submit", "Submit Report"),
      br(), br(),
      verbatimTextOutput("msg")
    ),
    
    mainPanel(
      h4("Counts by Park"),
      tableOutput("by_park"),
      br(),
      h4("Counts by Issue Type"),
      tableOutput("by_issue"),
      br(),
      h4("Most Recent Reports"),
      DTOutput("recent")
    )
  )
)

server <- function(input, output, session) {
  
  # helper: read dashboard data
  read_dashboard <- function() {
    con <- db_connect()
    on.exit(DBI::dbDisconnect(con), add = TRUE)
    
    recent <- DBI::dbGetQuery(con, "
    SELECT id, created_at, park_name, issue_type, severity, status, notes
    FROM facility_issues
    ORDER BY created_at DESC
    LIMIT 20;
    ")
    
    by_park <- DBI::dbGetQuery(con, "
    SELECT park_name, COUNT(*)::int AS n
    FROM facility_issues
    GROUP BY park_name
    ORDER BY n DESC;
    ")
    
    by_issue <- DBI::dbGetQuery(con, "
    SELECT issue_type, COUNT(*)::int AS n
    FROM facility_issues
    GROUP BY issue_type
    ORDER BY n DESC;
    ")
    
    list(recent = recent, by_park = by_park, by_issue = by_issue)
  }
  
  data <- reactiveVal(read_dashboard())
  msg  <- reactiveVal("")
  
  observeEvent(input$submit, {
    con <- db_connect()
    on.exit(DBI::dbDisconnect(con), add = TRUE)
    
    DBI::dbExecute(
      con,
      "INSERT INTO facility_issues (park_name, issue_type, severity, notes)
       VALUES ($1, $2, $3, $4);",
      params = list(
        input$park_name,
        input$issue_type,
        as.integer(input$severity),
        ifelse(nchar(input$notes) == 0, NA, input$notes)
      )
    )
    
    msg(paste("Saved at", format(Sys.time(), "%Y-%m-%d %H:%M:%S")))
    data(read_dashboard())
  })
  
  output$msg <- renderText(msg())
  
  output$by_park <- renderTable({
    data()$by_park
  })
  
  output$by_issue <- renderTable({
    data()$by_issue
  })
  
  output$recent <- renderDT({
    DT::datatable(data()$recent, options = list(pageLength = 10))
  })
}

shinyApp(ui, server)