library(estebanmagictoolkit)


text <- read_text_file('/Users/estebansamayoa/Downloads/news_example.pdf')

cln_text <- clean_text(text)
chk_text <- chunk_text(cln_text)

topics <- extract_topics(chk_text)
sentiment <- analyze_sentiment(cln_text, neutral_band = 0.06)


sentiment

plot_topics(topics)
plot_sentiment_trend(sentiment)
plot_sentiment_words(sentiment)
