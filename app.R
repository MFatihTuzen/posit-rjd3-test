
library(shiny)

run_test <- function(label, expr) {
  
  cat("\n================================\n")
  cat(label, "\n")
  cat("================================\n")
  
  tryCatch(
    withCallingHandlers({
      
      force(expr)
      cat("STATUS: PASS\n")
      
    }, warning = function(w) {
      
      cat("WARNING:", conditionMessage(w), "\n")
      invokeRestart("muffleWarning")
      
    }),
    error = function(e) {
      
      cat("STATUS: FAIL\n")
      cat("ERROR:", conditionMessage(e), "\n")
      
    }
  )
}

ui <- fluidPage(
  titlePanel("rjd3 - Detailed Compatibility Probe"),
  p("Diagnostic deployment only. No production data."),
  actionButton("test", "Run diagnostic tests"),
  verbatimTextOutput("result")
)

server <- function(input, output, session) {
  
  output$result <- renderPrint({
    
    req(input$test > 0)
    
    run_test("1. R Environment", {
      
      cat("R:", R.version.string, "\n")
      cat("Platform:", R.version$platform, "\n")
      cat("JAVA_HOME:", Sys.getenv("JAVA_HOME"), "\n")
      
    })
    
    run_test("2. System Java", {
      
      java_bin <- file.path(
        Sys.getenv("JAVA_HOME"), "bin", "java"
      )
      
      cat(
        system2(
          java_bin,
          "-version",
          stdout = TRUE,
          stderr = TRUE
        ),
        sep = "\n"
      )
      
    })
    
    run_test("3. rJava JVM", {
      
      library(rJava)
      .jinit()
      
      cat("rJava version:",
          as.character(packageVersion("rJava")), "\n")
      
      for (property in c(
        "java.version",
        "java.home",
        "java.vendor",
        "java.class.path"
      )) {
        
        cat(
          property, ":",
          .jcall(
            "java/lang/System", "S",
            "getProperty", property
          ),
          "\n"
        )
      }
      
    })
    
    run_test("4. rjd3jars files", {
      
      cat("Version:",
          as.character(packageVersion("rjd3jars")), "\n")
      
      pkg_path <- system.file(package = "rjd3jars")
      
      cat("Package path:", pkg_path, "\n")
      
      jars <- list.files(
        pkg_path,
        pattern = "\\.jar$",
        recursive = TRUE,
        full.names = TRUE
      )
      
      cat("Number of JAR files:", length(jars), "\n")
      
      print(data.frame(
        File = basename(jars),
        Size_MB = round(file.size(jars) / 1024^2, 2)
      ))
      
      stopifnot(length(jars) > 0)
      
    })
    
    run_test("5. rjd3jars loading", {
      
      library(rjd3jars)
      cat("Namespace loaded successfully\n")
      
    })
    
    run_test("6. rjd3toolkit loading", {
      
      library(rjd3toolkit)
      
      cat("Version:",
          as.character(packageVersion("rjd3toolkit")),
          "\n")
      
    })
    
    run_test("7. Java classpath", {
      
      print(rJava::.jclassPath())
      
    })
    
    run_test("8. InformationExtractors class", {
      
      cls <- rJava::.jfindClass(
        "jdplus/toolkit/base/api/information/InformationExtractors"
      )
      
      print(cls)
      
    })
    
  })
}

shinyApp(ui, server)
