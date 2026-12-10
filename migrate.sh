#!/usr/bin/env bash
# =============================================================================
# migrate.sh — Reorganiza o livro stats-book-2 em partes, com nomes semânticos,
#              correções de metadados e esqueletos dos capítulos que faltam.
#
# COMO USAR:
#   1. Coloque este arquivo na RAIZ do repositório stats-book-2 (ao lado de _quarto.yml)
#   2. Rode:  bash migrate.sh
#   3. Revise com: git status   e   quarto render
#   4. Commite quando estiver satisfeito.
#
# O script preserva o histórico do git (usa `git mv`).
# Autor: gerado para Lucas Helal — revise o ORCID antes de commitar.
# =============================================================================
set -euo pipefail

echo ">> Verificando que estamos na raiz do repositório..."
if [[ ! -f _quarto.yml ]]; then
  echo "ERRO: _quarto.yml não encontrado. Rode este script na raiz do repo." >&2
  exit 1
fi

# -----------------------------------------------------------------------------
# 1. RENOMEAR os capítulos existentes para nomes semânticos (preserva histórico)
# -----------------------------------------------------------------------------
echo ">> Renomeando capítulos existentes..."
git mv intro.qmd          01-epidemiology.qmd
git mv intro-2.qmd        02-probability-descriptive.qmd
git mv intro-3.qmd        03-inference.qmd
git mv epidemiology-1.qmd 04-designs.qmd

echo ">> Removendo o placeholder summary.qmd..."
git rm -q summary.qmd

# -----------------------------------------------------------------------------
# 2. NOVO _quarto.yml com estrutura em PARTES
# -----------------------------------------------------------------------------
echo ">> Escrevendo novo _quarto.yml..."
cat > _quarto.yml <<'YAML'
project:
  type: book

execute:
  echo: false
  warning: false
  message: false
  error: false
  freeze: auto

book:
  title: "Epidemiology and Statistical Methods for Observational Studies: Repeated Measure Analysis"
  author:
    name: "Lucas Helal, PhD"
    affiliation: "Universidade Federal do Maranhão (UFMA)"
    orcid: "0000-0002-6900-7185"   # << CONFIRA: difere do que estava no repo (0000-0002-0781-0919)
  date: "6/25/2026"
  chapters:
    - index.qmd
    - part: "Part I — Foundations"
      chapters:
        - 01-epidemiology.qmd
        - 02-probability-descriptive.qmd
        - 03-inference.qmd
    - part: "Part II — Study Designs and Causal Inference"
      chapters:
        - 04-designs.qmd
        - 05-causal-dags.qmd
    - part: "Part III — From Linear Models to GLMs"
      chapters:
        - 06-linear-models.qmd
        - 07-glm.qmd
    - part: "Part IV — Longitudinal and Repeated-Measures Analysis"
      chapters:
        - 08-longitudinal-data.qmd
        - 09-correlation-structures.qmd
        - 10-gee.qmd
        - 11-missing-data.qmd
    - part: "Part V — Practice and Case Studies"
      chapters:
        - 12-workflow.qmd
        - 13-case-studies.qmd
    - references.qmd

bibliography: references.bib

format:
  html:
    theme:
      - cosmo
      - brand
  pdf:
    documentclass: scrreprt

editor: visual
YAML

# -----------------------------------------------------------------------------
# 3. CORRIGIR index.qmd (ORCID e bloco de licença com nome de outro livro)
# -----------------------------------------------------------------------------
echo ">> Corrigindo index.qmd (ORCID + licença)..."
cat > index.qmd <<'QMD'
# Preface {.unnumbered}

This is a book I developed to help undergraduate and graduate students, researchers, professors, and the whole community in an open-science manner.

This book is kept up to date and shared on my GitHub: <https://www.github.com/lucashelal>.

## About the Author

I'm Lucas Helal, MMSc, PhD, currently an external professor and post-doctoral researcher at the Universidade Federal do Maranhão (UFMA), Programa de Pós-Graduação em Saúde Coletiva, Departamento de Saúde Coletiva. I currently work with birth cohorts — mostly at the **Consórcio RPS**, the **BRISA Cohort**, the **2026 São Luís Birth Cohort**, and the **2027 30-years anniversary of the RPS Birth Cohort**. I also have experience in data management, data analysis, and research planning.

## About the Book

This book was inspired by the need to provide a comprehensive resource for those interested in the field of public health and epidemiological/statistical methods. It starts with the basics of epidemiology, probability, and statistics and moves toward the core of the book: the analysis of **longitudinal and repeated-measures data** through generalized linear models, with causal inference as the guiding framework. It is designed to be accessible to readers with varying levels of expertise, from beginners to advanced researchers, and includes practical examples, case studies, and exercises to reinforce learning and facilitate the application of concepts in real-world scenarios.

This book was also intended to be a comprehensive document encompassing the necessary concepts at the intersection of epidemiology and statistics, focused on real-world applications.

## How This Book Is Organized

The book is divided into five parts:

- **Part I — Foundations:** epidemiology, probability and descriptive statistics, and statistical inference (frequentist and Bayesian).
- **Part II — Study Designs and Causal Inference:** cross-sectional and cohort designs, and causal reasoning through directed acyclic graphs (DAGs).
- **Part III — From Linear Models to GLMs:** the linear model as estimation, the exponential family, and link functions.
- **Part IV — Longitudinal and Repeated-Measures Analysis:** the structure of longitudinal data, within-subject correlation, generalized estimating equations (GEE), and missing data / attrition.
- **Part V — Practice and Case Studies:** a reproducible R workflow and worked analyses using the São Luís and BRISA birth cohorts.

A running set of datasets — drawn from the **São Luís 1997/98 Birth Cohort**, the **BRISA Cohort**, and the **São Luís 2026 Birth Cohort (interim analysis)** — is used throughout so that methods are always shown on realistic data.

## Translation and Contributions

This book is written in English. Translated versions (Brazilian Portuguese, Spanish, French, and Mandarin Chinese) are planned.

I want to thank Prof. Carolina Abreu de Carvalho, PhD (Departamento de Saúde Pública, Programa de Pós-Graduação em Saúde Coletiva, Universidade Federal do Maranhão), for her valuable insights and feedback on the content of this book. Her expertise in epidemiology and public health has greatly enriched the material presented here. I also thank Prof. Thiago Cerqueira-Silva (London School of Hygiene and Tropical Medicine) for his valuable contributions, particularly in the areas of epidemiological methods and statistical analysis.

## License

This book is licensed under a Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International License. You are free to share and adapt the material, provided you give appropriate credit, do not use it for commercial purposes, and distribute any derivative works under the same license. Please see the full license details at <https://creativecommons.org/licenses/by-nc-sa/4.0/>, and feel free to contribute to any mistake found during development through the pull-request system at <https://github.com/lucashelal/stats-book-2>.

## Contact

- **Author:** Lucas Helal, MMSc, PhD
- **Institution:** Universidade Federal do Maranhão (UFMA), Programa de Pós-Graduação em Saúde Coletiva, Departamento de Saúde Coletiva
- **Address:** Rua Barão de Itapary, Centro, São Luís, Maranhão, Brazil
- **E-mail 1:** <lucas.helal@ufma.br>
- **E-mail 2:** <lucashelal@gmail.com>
- **ORCID:** [0000-0002-6900-7185](https://orcid.org/0000-0002-6900-7185)
- **Lattes:** <http://lattes.cnpq.br/5431648099471359>
QMD

# -----------------------------------------------------------------------------
# 4. Função auxiliar para criar capítulos-esqueleto
# -----------------------------------------------------------------------------
make_stub () {
  local file="$1"; shift
  printf '%s\n' "$@" > "$file"
  git add "$file"
  echo "   + criado $file"
}

echo ">> Criando capítulos-esqueleto (Partes II–V)..."

# ---- 05 Causal inference & DAGs ----
make_stub 05-causal-dags.qmd \
'# Causal Inference and Directed Acyclic Graphs' \
'' \
'::: {.callout-note}' \
'## Learning objectives' \
'' \
'By the end of this chapter, you will be able to:' \
'' \
'- Read and draw a directed acyclic graph (DAG) for an epidemiological question.' \
'- Distinguish confounding, mediation, effect modification, and collider bias.' \
'- Use `dagitty` and `ggdag` to identify minimal sufficient adjustment sets.' \
'- Explain why conditioning on a collider can *introduce* bias.' \
':::' \
'' \
'This chapter develops the causal-inference framework that the rest of the book relies on. Building on the confounding example from @sec-types-of-association, we formalise causal structures as DAGs and use them to decide *what to adjust for* — and, just as importantly, *what not to adjust for*.' \
'' \
'## From associational to causal questions' \
'' \
'::: {.callout-important}' \
'## Status' \
'Under development for v1.0.' \
':::' \
'' \
'## Building DAGs with `dagitty` and `ggdag`' \
'' \
'## Confounding, mediation, and effect modification' \
'' \
'## Colliders and selection bias' \
'' \
'## Minimal sufficient adjustment sets' \
'' \
'## Key terms' \
'' \
'Confounder' \
': A common cause of exposure and outcome.' \
'' \
'Collider' \
': A common effect of two variables; conditioning on it opens a non-causal path.' \
'' \
'Mediator' \
': A variable on the causal path between exposure and outcome.' \
'' \
'## Exercises' \
'' \
'1. Draw a DAG for the association between maternal education and low birth weight. Mark the minimal adjustment set.' \
'2. Give an example, from birth-cohort research, where adjusting for a variable would induce collider bias.'

# ---- 06 Linear models ----
make_stub 06-linear-models.qmd \
'# The Linear Model as Estimation' \
'' \
'::: {.callout-note}' \
'## Learning objectives' \
'' \
'By the end of this chapter, you will be able to:' \
'' \
'- State the linear model and its assumptions (linearity, independence, homoscedasticity, normality of errors).' \
'- Estimate coefficients by ordinary least squares and interpret them.' \
'- Diagnose violations of assumptions using residual plots.' \
'- Recognise *why* the ordinary linear model fails for binary, count, and correlated outcomes — motivating GLMs and, later, GEE.' \
':::' \
'' \
'Before generalising, we need the linear model itself as a tool of *estimation* (not only of description). This chapter is the bridge between the inferential statistics of Part I and the generalized linear models of the next chapter.' \
'' \
'## The model and its assumptions' \
'' \
'::: {.callout-important}' \
'## Status' \
'Under development for v1.0.' \
':::' \
'' \
'## Ordinary least squares' \
'' \
'## Interpreting coefficients' \
'' \
'## Residual diagnostics' \
'' \
'## Why the linear model is not enough' \
'' \
'## Key terms' \
'' \
'Ordinary least squares (OLS)' \
': Estimation that minimises the sum of squared residuals.' \
'' \
'Homoscedasticity' \
': Constant error variance across the range of fitted values.' \
'' \
'## Exercises' \
'' \
'1. Fit a linear model to a continuous cohort outcome and interpret each coefficient.' \
'2. Produce residual-vs-fitted and Q–Q plots and comment on the assumptions.'

# ---- 07 GLM ----
make_stub 07-glm.qmd \
'# Generalized Linear Models' \
'' \
'::: {.callout-note}' \
'## Learning objectives' \
'' \
'By the end of this chapter, you will be able to:' \
'' \
'- Describe the three components of a GLM: random component, systematic component, and link function.' \
'- Place common models (linear, logistic, Poisson, log-binomial) within the exponential family.' \
'- Choose an appropriate link for binary, count, and rate outcomes.' \
'- Fit and interpret GLMs in R with `glm()`.' \
':::' \
'' \
'Generalized linear models unify the linear model with logistic, Poisson, and other regressions through the exponential family and the link function. They are the immediate ancestor of the GEE methods at the core of this book.' \
'' \
'## The exponential family' \
'' \
'::: {.callout-important}' \
'## Status' \
'Under development for v1.0.' \
':::' \
'' \
'## Random, systematic, and link components' \
'' \
'## Logistic, Poisson, and log-binomial models' \
'' \
'## Estimation and interpretation in R' \
'' \
'## Key terms' \
'' \
'Link function' \
': The function relating the linear predictor to the mean of the outcome.' \
'' \
'Exponential family' \
': The family of distributions underlying GLMs.' \
'' \
'## Exercises' \
'' \
'1. Fit a log-binomial model to estimate a prevalence ratio and compare it with the odds ratio from logistic regression.' \
'2. Explain when a Poisson model with an offset is preferable to logistic regression.'

# ---- 08 Longitudinal data structure ----
make_stub 08-longitudinal-data.qmd \
'# The Structure of Longitudinal Data' \
'' \
'::: {.callout-note}' \
'## Learning objectives' \
'' \
'By the end of this chapter, you will be able to:' \
'' \
'- Distinguish wide and long data layouts and reshape between them.' \
'- Recognise balanced vs unbalanced and complete vs incomplete designs.' \
'- Understand panel structure and the meaning of a within-subject cluster.' \
'- Visualise individual trajectories (spaghetti plots) and mean profiles.' \
':::' \
'' \
'This chapter opens Part IV, the core of the book. Before modelling repeated measures we must understand how longitudinal data are organised and why repeated observations on the same person violate the independence assumption of ordinary regression.' \
'' \
'## Wide vs long formats' \
'' \
'::: {.callout-important}' \
'## Status' \
'Under development for v1.0.' \
':::' \
'' \
'## Balanced, unbalanced, and incomplete designs' \
'' \
'## Clusters and the within-subject unit' \
'' \
'## Visualising trajectories' \
'' \
'## Key terms' \
'' \
'Long format' \
': One row per subject-by-occasion.' \
'' \
'Cluster' \
': A set of correlated observations (e.g., repeated measures on one person).' \
'' \
'## Exercises' \
'' \
'1. Reshape a wide cohort follow-up dataset to long format with `tidyr::pivot_longer()`.' \
'2. Produce a spaghetti plot of a continuous outcome across the 2005 and 2015 waves.'

# ---- 09 Correlation structures ----
make_stub 09-correlation-structures.qmd \
'# Within-Subject Correlation: Marginal vs Conditional Models' \
'' \
'::: {.callout-note}' \
'## Learning objectives' \
'' \
'By the end of this chapter, you will be able to:' \
'- Explain why ignoring within-subject correlation biases standard errors.' \
'- Distinguish marginal (population-averaged) from conditional (subject-specific) estimands.' \
'- Decide which estimand answers a given epidemiological question.' \
'- Recognise common working correlation structures (independence, exchangeable, AR-1, unstructured).' \
':::' \
'' \
'The central problem of repeated measures is that observations within a subject are correlated. This chapter frames the two dominant modelling philosophies — marginal models (Chapter on GEE) and conditional/mixed models — and clarifies that they answer *different questions*.' \
'' \
'## Why correlation matters' \
'' \
'::: {.callout-important}' \
'## Status' \
'Under development for v1.0.' \
':::' \
'' \
'## Marginal vs conditional estimands' \
'' \
'## Working correlation structures' \
'' \
'## Choosing an estimand' \
'' \
'## Key terms' \
'' \
'Marginal (population-averaged) estimand' \
': The effect of exposure averaged over the population.' \
'' \
'Conditional (subject-specific) estimand' \
': The effect of exposure within an individual.' \
'' \
'## Exercises' \
'' \
'1. For a public-health decision about a screening programme, argue whether a marginal or conditional estimand is more relevant.' \
'2. Sketch the correlation matrix implied by an exchangeable structure for three waves.'

# ---- 10 GEE ----
make_stub 10-gee.qmd \
'# Generalized Estimating Equations' \
'' \
'::: {.callout-note}' \
'## Learning objectives' \
'' \
'By the end of this chapter, you will be able to:' \
'- Describe GEE as an extension of GLMs to correlated data.' \
'- Specify a working correlation structure and understand its role.' \
'- Explain the sandwich (robust) variance estimator and why it is consistent even under a misspecified correlation.' \
'- Fit and interpret GEE models with `geepack::geeglm()`.' \
':::' \
'' \
'Generalized estimating equations are the methodological centre of this book. They extend GLMs to clustered and longitudinal data while targeting a marginal estimand, with robust inference that is valid even when the working correlation is wrong.' \
'' \
'## From GLM to GEE' \
'' \
'::: {.callout-important}' \
'## Status' \
'Under development for v1.0. This chapter builds on the GEE teaching material already drafted (marginal vs conditional estimands, working correlation, sandwich variance, simulation-based demonstrations with `geepack`).' \
':::' \
'' \
'## The working correlation structure' \
'' \
'## The sandwich variance estimator' \
'' \
'## Fitting GEE in R with `geepack`' \
'' \
'## A simulation-based demonstration' \
'' \
'## Key terms' \
'' \
'Working correlation' \
': The assumed within-cluster correlation; need not be correct for valid inference.' \
'' \
'Sandwich estimator' \
': A robust variance estimator consistent under correlation misspecification.' \
'' \
'## Exercises' \
'' \
'1. Fit a GEE logistic model across cohort waves with exchangeable and AR-1 structures; compare estimates and robust SEs.' \
'2. Through simulation, show that the sandwich SE recovers nominal coverage when the working correlation is misspecified.'

# ---- 11 Missing data ----
make_stub 11-missing-data.qmd \
'# Missing Data and Attrition' \
'' \
'::: {.callout-note}' \
'## Learning objectives' \
'' \
'By the end of this chapter, you will be able to:' \
'- Distinguish MCAR, MAR, and MNAR mechanisms.' \
'- Assess differential attrition in a longitudinal cohort.' \
'- Apply inverse-probability weighting and multiple imputation.' \
'- Understand how the missingness mechanism interacts with GEE estimation.' \
':::' \
'' \
'Attrition is the rule, not the exception, in birth cohorts. This chapter covers how missingness arises, how to characterise it (including socioeconomically patterned, non-random attrition), and how to handle it so that longitudinal estimates remain valid.' \
'' \
'## Missingness mechanisms: MCAR, MAR, MNAR' \
'' \
'::: {.callout-important}' \
'## Status' \
'Under development for v1.0.' \
':::' \
'' \
'## Characterising differential attrition' \
'' \
'## Inverse-probability weighting' \
'' \
'## Multiple imputation' \
'' \
'## Missingness and GEE' \
'' \
'## Key terms' \
'' \
'MAR (missing at random)' \
': Missingness depends on observed data only.' \
'' \
'Differential attrition' \
': Loss to follow-up that varies systematically across subgroups.' \
'' \
'## Exercises' \
'' \
'1. Compare baseline characteristics of those retained vs lost by the 2015 wave and interpret the standardized mean differences.' \
'2. Re-fit a GEE model with inverse-probability-of-attrition weights and compare with the complete-case analysis.'

# ---- 12 Workflow ----
make_stub 12-workflow.qmd \
'# A Reproducible R Workflow' \
'' \
'::: {.callout-note}' \
'## Learning objectives' \
'' \
'By the end of this chapter, you will be able to:' \
'- Organise an analysis project with `here()`, version control, and `renv`.' \
'- Build readable pipelines with the native pipe and `gtsummary`/`tableone` tables.' \
'- Export figures reproducibly (PNG and PDF).' \
'- Document a project so that students and collaborators can reproduce it.' \
':::' \
'' \
'Methods are only useful if others can run them. This chapter lays out the reproducible R workflow used in the case studies, from project structure to publication-ready tables and figures.' \
'' \
'## Project structure and `renv`' \
'' \
'::: {.callout-important}' \
'## Status' \
'Under development for v1.0.' \
':::' \
'' \
'## Pipelines, tables, and figures' \
'' \
'## Reproducibility and documentation' \
'' \
'## Exercises' \
'' \
'1. Set up a minimal reproducible project skeleton for one of the case studies.'

# ---- 13 Case studies ----
make_stub 13-case-studies.qmd \
'# Case Studies: São Luís and BRISA Cohorts' \
'' \
'::: {.callout-note}' \
'## Learning objectives' \
'' \
'By the end of this chapter, you will be able to:' \
'- Carry a longitudinal research question from design to interpretation.' \
'- Apply GEE to a real, harmonised cohort dataset.' \
'- Handle attrition and report results following STROBE.' \
':::' \
'' \
'This closing chapter brings the whole book together on real data, using variables from the **São Luís 1997/98 Birth Cohort**, the **BRISA Cohort**, and the **São Luís 2026 Birth Cohort (interim analysis)**.' \
'' \
'## Case study 1 — A continuous repeated-measures outcome' \
'' \
'::: {.callout-important}' \
'## Status' \
'Under development for v1.0.' \
':::' \
'' \
'## Case study 2 — A binary outcome with GEE' \
'' \
'## Reporting following STROBE' \
'' \
'## Exercises' \
'' \
'1. Replicate Case study 2 with a different working correlation structure and discuss the differences.'

# -----------------------------------------------------------------------------
# 5. Anchor para referência cruzada usada no novo capítulo 05
# -----------------------------------------------------------------------------
echo ">> Adicionando âncora {#sec-types-of-association} no capítulo 01 (se ainda não existe)..."
if ! grep -q 'sec-types-of-association' 01-epidemiology.qmd; then
  # adiciona o id à seção "Types of Association"
  sed -i 's/^## Types of Association$/## Types of Association {#sec-types-of-association}/' 01-epidemiology.qmd
  git add 01-epidemiology.qmd
fi

git add _quarto.yml index.qmd

echo ""
echo "============================================================"
echo " Reorganização concluída."
echo " Próximos passos:"
echo "   1. git status            # revise as mudanças"
echo "   2. quarto render         # confirme que compila"
echo "   3. CONFIRA o ORCID em _quarto.yml e index.qmd"
echo "   4. git commit -m 'Reorganize book into parts; add chapter scaffolding; fix metadata'"
echo "============================================================"
