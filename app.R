
library(shiny)

ui <- fluidPage(
  titlePanel("Minimal rJava Probe"),
  
  h4("Environment"),
  verbatimTextOutput("env"),
  
  actionButton("test", "Test JVM"),
  
  h4("JVM result"),
  verbatimTextOutput("result")
)

server <- function(input, output, session) {
  
  output$env <- renderPrint({
    
    cat("R:", R.version.string, "\n")
    cat("JAVA_HOME:", Sys.getenv("JAVA_HOME"), "\n")
    cat("rJava:", 
        as.character(packageVersion("rJava")), "\n")
    
  })
  
  output$result <- renderPrint({
    
    req(input$test > 0)
    
    message("STEP 1: Loading rJava")
    library(rJava)
    
    message("STEP 2: Initializing JVM")
    .jinit()
    
    message("STEP 3: Reading Java version")
    print(
      .jcall(
        "java/lang/System",
        "S",
        "getProperty",
        "java.version"
      )
    )
    
    message("STEP 4: Reading Java home")
    print(
      .jcall(
        "java/lang/System",
        "S",
        "getProperty",
        "java.home"
      )
    )
    
    message("STEP 5: Completed")
    
    cat("PASS\n")
    
  })
}

shinyApp(ui, server)
