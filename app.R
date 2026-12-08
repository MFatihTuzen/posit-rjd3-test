
library(shiny)

ui <- fluidPage(
  
  titlePanel("Revision Quality Monitor - rjd3 Probe"),
  
  p("Diagnostic deployment only. No production data."),
  
  actionButton("test", "Run compatibility tests"),
  
  h3("1. Environment"),
  verbatimTextOutput("environment"),
  
  h3("2. Java"),
  verbatimTextOutput("java"),
  
  h3("3. rjd3toolkit"),
  verbatimTextOutput("toolkit"),
  
  h3("4. rjd3revisions"),
  verbatimTextOutput("revisions")
)

server <- function(input, output, session) {
  
  observeEvent(input$test, {
    
    output$environment <- renderPrint({
      cat("R version:", R.version.string, "\n")
      cat("JAVA_HOME:", Sys.getenv("JAVA_HOME"), "\n")
      cat("Platform:", R.version$platform, "\n")
    })
    
    output$java <- renderPrint({
      tryCatch({
        
        library(rJava)
        .jinit()
        
        cat("PASS\n")
        cat("rJava version:",
            as.character(packageVersion("rJava")), "\n")
        
        cat("Java version:",
            .jcall("java/lang/System", "S",
                   "getProperty", "java.version"), "\n")
        
        cat("Java home:",
            .jcall("java/lang/System", "S",
                   "getProperty", "java.home"), "\n")
        
      }, error = function(e) {
        cat("FAIL:", conditionMessage(e))
      })
    })
    
    output$toolkit <- renderPrint({
      tryCatch({
        
        library(rjd3toolkit)
        
        cat("PASS\n")
        cat("Version:",
            as.character(packageVersion("rjd3toolkit")))
        
      }, error = function(e) {
        cat("FAIL:", conditionMessage(e))
      })
    })
    
    output$revisions <- renderPrint({
      tryCatch({
        
        library(rjd3revisions)
        
        cat("PASS\n")
        cat("Version:",
            as.character(packageVersion("rjd3revisions")), "\n")
        
        cat("\nExported functions:\n")
        print(getNamespaceExports("rjd3revisions"))
        
      }, error = function(e) {
        cat("FAIL:", conditionMessage(e))
      })
    })
    
  })
}

shinyApp(ui, server)
