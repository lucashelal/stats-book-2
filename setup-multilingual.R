# =============================================================================
# setup-multilingual.R — Estrutura multilíngue do livro (EN -> PT, ES, FR, ZH)
#                        com babelquarto (estrutura + switcher) e babeldown
#                        (tradução automática via DeepL).
#
# RODE NA RAIZ DO REPO, DEPOIS de migrate2.sh + commit.
# Execute por blocos no RStudio (não rode tudo de uma vez na primeira vez).
# =============================================================================

# -----------------------------------------------------------------------------
# 1. Instalação (uma vez)
# -----------------------------------------------------------------------------
install.packages(
  c("babelquarto", "babeldown"),
  repos = c("https://ropensci.r-universe.dev", "https://cloud.r-project.org")
)
# Pacotes auxiliares para o fluxo com tradução:
install.packages(c("keyring", "usethis", "gert", "withr"))

# -----------------------------------------------------------------------------
# 2. Registrar idiomas  (EDITA o _quarto.yml automaticamente)
#    Faça commit do _quarto.yml ANTES, para revisar o diff depois.
#    Isto cria, para cada capítulo, uma cópia .pt.qmd / .es.qmd / .fr.qmd / .zh.qmd
#    (ainda em inglês — são cópias a serem traduzidas).
# -----------------------------------------------------------------------------
library(babelquarto)

register_main_language(main_language = "en", project_path = ".")
register_further_languages(languages = c("pt", "es", "fr", "zh"), project_path = ".")

# -----------------------------------------------------------------------------
# 3. (Opcional) Bandeiras no switcher
#    O switcher nativo é um link de texto. Para mostrar bandeiras, edite no
#    _quarto.yml, sob a chave `babelquarto: languagecodes:`, os campos `text:`
#    para incluir o emoji de bandeira, por exemplo:
#
#      babelquarto:
#        languagelinks: navbar          # ou: sidebar
#        languagecodes:
#          - name: en
#            text: "🇬🇧 English"
#          - name: pt
#            text: "🇧🇷 Português"
#          - name: es
#            text: "🇪🇸 Español"
#          - name: fr
#            text: "🇫🇷 Français"
#          - name: zh
#            text: "🇨🇳 中文"
#
#    Para bandeiras como IMAGENS (em vez de emoji), use o arquivo
#    language-flags.css incluído e adicione no _quarto.yml:
#      format:
#        html:
#          css: language-flags.css
# -----------------------------------------------------------------------------

# -----------------------------------------------------------------------------
# 4. Tradução automática com DeepL (babeldown)  —  REQUER CHAVE DE API
#    * Free tier do DeepL: ~500k caracteres/mês. Um livro inteiro x4 idiomas
#      provavelmente excede; traduza por capítulo e monitore o uso.
#    * O rascunho do DeepL PRECISA de revisão humana, sobretudo termos técnicos
#      de epidemiologia e o mandarim.
#    * babeldown protege blocos de código e fórmulas LaTeX automaticamente.
#
#    Guarde a chave uma vez (não a deixe no script):
#      keyring::key_set("deepl")
# -----------------------------------------------------------------------------
library(babeldown)

Sys.setenv("DEEPL_API_URL" = "https://api-free.deepl.com")  # use "https://api.deepl.com" no plano pago
Sys.setenv(DEEPL_API_KEY = keyring::key_get("deepl"))

# Códigos de destino do DeepL: PT-BR, ES, FR, ZH
langs <- c(pt = "PT-BR", es = "ES", fr = "FR", zh = "ZH")

# Lista de capítulos a traduzir (ajuste conforme necessário)
chapters <- c(
  "index.qmd", "01-epidemiology.qmd", "02-probability-descriptive.qmd",
  "03-inference.qmd", "04-causality.qmd", "05-dags-covariate-selection.qmd",
  "06-designs.qmd", "07-linear-models.qmd", "08-glm.qmd",
  "09-longitudinal-data.qmd", "10-correlation-structures.qmd",
  "11-gee.qmd", "12-missing-data.qmd", "13-workflow.qmd", "14-case-studies.qmd"
)

# EXEMPLO: traduzir UM capítulo para UM idioma (recomendo começar por aqui).
# O resultado vai para 04-causality.pt.qmd, sobrescrevendo a cópia em inglês.
babeldown::deepl_translate_quarto(
  book_path   = ".",
  chapter     = "04-causality.qmd",
  force       = TRUE,
  source_lang = "EN",
  target_lang = "PT-BR",
  formality   = "less"
)

# Loop completo (descomente quando estiver confiante e com orçamento de caracteres):
# for (lang_name in names(langs)) {
#   for (ch in chapters) {
#     message("Traduzindo ", ch, " -> ", lang_name)
#     babeldown::deepl_translate_quarto(
#       book_path = ".", chapter = ch, force = TRUE,
#       source_lang = "EN", target_lang = unname(langs[lang_name]),
#       formality = "less"
#     )
#   }
# }

# -----------------------------------------------------------------------------
# 5. Renderizar o livro multilíngue (NÃO use `quarto render` direto: ele só
#    publicaria o idioma principal). Use babelquarto:
# -----------------------------------------------------------------------------
babelquarto::render_book(project_path = ".")
# A saída multilíngue fica em _book/ (com subpastas por idioma e o switcher).
# Para publicar no GitHub Pages, comite a pasta _book/ inteira (todas as línguas).
