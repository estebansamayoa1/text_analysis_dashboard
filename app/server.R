library(shiny)
library(bslib)
library(base64enc)
library(estebanmagictoolkit)
if (FALSE) library(pdftools)


sentiment_colors <- c(positive = "#2E7D4F", negative = "#B23A3A", neutral = "#6B7785")

function(input, output, session) {

  raw_text <- eventReactive(input$run, {
    if (input$input_type == "text") {
      validate(need(nzchar(trimws(input$text)), "Type or paste some text, then click Analyze text."))
      input$text
    } else {
      validate(need(input$pdf, "Upload a PDF, then click Analyze text."))
      read_text_file(input$pdf$datapath)
    }
  })

  cln_text <- reactive(clean_text(raw_text()))

  topics <- reactive({
    chk_text <- chunk_text(cln_text())
    tryCatch(
      extract_topics(chk_text),
      error = function(e) validate(need(FALSE,
                                        paste("Topics need a longer text. Details:", conditionMessage(e))))
    )
  })

  sentiment <- reactive({
    analyze_sentiment(cln_text(), neutral_band = input$neutral_band)
  })

  # Overall verdict
  output$overall_box <- renderUI({
    ov <- sentiment()$overall
    color <- if (ov$label %in% names(sentiment_colors)) sentiment_colors[[ov$label]] else sentiment_colors[["neutral"]]
    div(
      class = "verdict",
      style = paste0("--verdict-color: ", color, ";"),
      div(class = "verdict-label", tools::toTitleCase(ov$label)),
      div(class = "verdict-stats", HTML(sprintf(
        "Average score <strong>%.3f</strong>, standard deviation <strong>%.3f</strong>, across <strong>%d</strong> sentences",
        ov$average_sentiment, ov$sd_sentiment, ov$n_sentences
      )))
    )
  })

  # Sentences table
  output$sentences_table <- renderTable({
    s <- sentiment()$sentences
    band <- input$neutral_band
    score_color <- ifelse(s$sentiment > band, sentiment_colors[["positive"]],
                          ifelse(s$sentiment < -band, sentiment_colors[["negative"]],
                                 sentiment_colors[["neutral"]]))
    data.frame(
      `#` = s$position,
      Sentence = htmltools::htmlEscape(gsub("\\s+", " ", s$sentence)),
      Words = s$word_count,
      Score = sprintf('<span style="color:%s; font-weight:600;">%.3f</span>',
                      score_color, s$sentiment),
      check.names = FALSE
    )
  }, striped = FALSE, hover = TRUE, width = "100%",
  sanitize.text.function = function(x) x)

  # Plots
  output$topics_plot <- renderPlot(plot_topics(topics()))
  output$trend_plot  <- renderPlot(plot_sentiment_trend(sentiment()))
  output$words_plot  <- renderPlot(plot_sentiment_words(sentiment()))

  # PDF preview
  output$pdf_preview <- renderUI({
    if (input$input_type != "pdf" || is.null(input$pdf)) {
      return(p(class = "text-muted", "Upload a PDF to preview it here."))
    }
    tags$iframe(
      src = base64enc::dataURI(file = input$pdf$datapath, mime = "application/pdf"),
      style = "width: 100%; height: 700px; border: none;"
    )
  })
}
