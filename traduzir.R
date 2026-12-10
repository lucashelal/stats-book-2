for (arquivo in capitulos) { message('Traduzindo: ', arquivo); babeldown::deepl_translate_quarto(book_path='.', chapter=arquivo, render=TRUE, source_lang='EN', target_lang='PT-BR', formality='less'); babeldown::deepl_translate_quarto(book_path='.', chapter=arquivo, render=TRUE, source_lang='EN', target_lang='ES', formality='less') }

for (arquivo in capitulos) {
  message('Traduzindo: ', arquivo)
  babeldown::deepl_translate_quarto(book_path='.', chapter=arquivo, render=TRUE, source_lang='EN', target_lang='PT-BR', formality='less', force=TRUE)
  babeldown::deepl_translate_quarto(book_path='.', chapter=arquivo, render=TRUE, source_lang='EN', target_lang='ES', formality='less', force=TRUE)
}
