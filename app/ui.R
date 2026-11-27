library(shiny)
library(bslib)
library(base64enc)
library(estebanmagictoolkit)

app_theme <- bs_theme(
  version = 5,
  bg = "#FFFFFF",
  fg = "#1E2A38",
  primary = "#2B4C7E",
  secondary = "#6B7785",
  success = "#2E7D4F",
  danger = "#B23A3A",
  base_font = font_google("Public Sans", local = FALSE),
  heading_font = font_google("Literata", local = FALSE),
  font_scale = 0.95,
  "border-radius" = "6px"
)

sentiment_colors <- c(positive = "#2E7D4F", negative = "#B23A3A", neutral = "#6B7785")


page_sidebar(
  title = "Text analysis: topics and sentiment",
  theme = app_theme,
  fillable = FALSE,

  tags$head(tags$style(HTML("
    .verdict {
      border-left: 8px solid var(--verdict-color);
      background: color-mix(in srgb, var(--verdict-color) 7%, white);
      padding: 1.25rem 1.5rem;
      margin-bottom: 1rem;
      border-radius: 6px;
    }
    .verdict-label {
      font-family: 'Literata', serif;
      font-size: 3.5rem;
      font-weight: 700;
      line-height: 1;
      color: var(--verdict-color);
    }
    .verdict-stats { color: #4A5563; margin-top: .5rem; }
    .verdict-stats strong { color: #1E2A38; }
    .sentences-table td:nth-child(2) { max-width: 60ch; }
  "))),

  sidebar = sidebar(
    width = 320,
    radioButtons(
      "input_type", "Text source",
      choices = c("Type or paste" = "text", "Upload a PDF" = "pdf")
    ),
    conditionalPanel(
      "input.input_type == 'text'",
      textAreaInput("text", NULL, rows = 10,
                    placeholder = "Paste an article or type some text")
    ),
    conditionalPanel(
      "input.input_type == 'pdf'",
      fileInput("pdf", NULL, accept = ".pdf", buttonLabel = "Choose PDF")
    ),
    sliderInput("neutral_band", "Neutral band",
                min = 0, max = 0.1, value = 0.06, step = 0.01),
    helpText("Sentences scoring within this distance of zero count as neutral."),
    actionButton("run", "Analyze text", class = "btn-primary w-100")
  ),

  uiOutput("overall_box"),

  navset_card_underline(
    nav_panel("Sentences", div(class = "sentences-table", tableOutput("sentences_table"))),
    nav_panel("Sentiment trend", plotOutput("trend_plot", height = "480px")),
    nav_panel("Sentiment words", plotOutput("words_plot", height = "480px")),
    nav_panel("Topics", plotOutput("topics_plot", height = "480px")),
    nav_panel("PDF", uiOutput("pdf_preview"))
  )
)
