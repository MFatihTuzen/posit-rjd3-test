
library(shiny)

ui <- fluidPage(
  titlePanel("rjd3toolkit - Java Compatibility Probe"),
  
  actionButton("test", "Run test"),
  
  verbatimTextOutput("result")
)

server <- function(input, output, session) {
  
  output$result <- renderPrint({
    
    req(input$test)
    
    cat("R version:", R.version.string, "\n")
    cat("JAVA_HOME:", Sys.getenv("JAVA_HOME"), "\n")
    
    library(rJava)
    .jinit()
    
    cat("rJava:", 
        as.character(packageVersion("rJava")), "\n")
    
    cat("JVM version:",
        .jcall("java/lang/System", "S",
               "getProperty", "java.version"), "\n")
    
    cat("JVM home:",
        .jcall("java/lang/System", "S",
               "getProperty", "java.home"), "\n")
    
    library(rjd3toolkit)
    
    cat("rjd3toolkit:",
        as.character(packageVersion("rjd3toolkit")), "\n")
    
    cat("\nJava class test:\n")
    
    tryCatch({
      
      cls <- .jfindClass(
        "jdplus/toolkit/base/api/information/InformationExtractors"
      )
      
      print(cls)
      
      cat("\nPASS\n")
      
    }, error = function(e) {
      
      cat("FAIL:", conditionMessage(e))
      
    })
  })
}

shinyApp(ui, server)
