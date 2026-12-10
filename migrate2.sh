#!/usr/bin/env bash
# =============================================================================
# migrate2.sh — Reestrutura o livro para incluir a Parte "Causality and Causal
#               Inference", move o conteúdo de causalidade (Hill, tipos de
#               associação, confundimento) do cap. 01 para um novo cap. 04,
#               renumera os capítulos seguintes e completa o references.bib.
#
# PRÉ-REQUISITO: rode DEPOIS do migrate.sh (estrutura em partes já aplicada).
# COMO USAR: coloque na raiz do repo e rode:  bash migrate2.sh
# Preserva o histórico do git (usa git mv). Rode UMA vez só.
# =============================================================================
set -euo pipefail

if [[ ! -f _quarto.yml || ! -f 05-causal-dags.qmd ]]; then
  echo "ERRO: rode na raiz do repo, DEPOIS do migrate.sh (esperado: 05-causal-dags.qmd)." >&2
  exit 1
fi

echo ">> Renumerando capítulos (designs + downstream) e renomeando o de DAGs..."
git mv 05-causal-dags.qmd          05-dags-covariate-selection.qmd
git mv 04-designs.qmd              06-designs.qmd
git mv 06-linear-models.qmd        07-linear-models.qmd
git mv 07-glm.qmd                  08-glm.qmd
git mv 08-longitudinal-data.qmd    09-longitudinal-data.qmd
git mv 09-correlation-structures.qmd 10-correlation-structures.qmd
git mv 10-gee.qmd                  11-gee.qmd
git mv 11-missing-data.qmd         12-missing-data.qmd
git mv 12-workflow.qmd             13-workflow.qmd
git mv 13-case-studies.qmd         14-case-studies.qmd

echo ">> Reescrevendo 01-epidemiology.qmd (versão enxuta, sem conteúdo causal)..."
cat > 01-epidemiology.qmd <<'CHAP01_EOF'
# Introduction to Epidemiology

Epidemiology is the science that studies the distribution and determinants of health-related states/events in specified populations to foster the application of this knowledge to control health problems. Epidemiology is a cornerstone of public health, and it informs policy decisions and evidence-based practice by identifying risk factors for disease and targets for preventive healthcare [@gordis2020].

On the other hand, (bio)statistics is the science of collecting and analyzing data to make descriptive and inferential conclusions given the data. In the context of epidemiology, biostatistics provides the tools and methods to analyze health data and should therefore not be considered a separate discipline [@james2021]. It is a very common misconception that epidemiological information can only be provided through statistical methods. Recently, the use of acyclic causal diagrams popularized the notion that epidemiology is a science of causal inference [@hernan2020]. However, the use of causal diagrams is not a requirement for epidemiological research, and many epidemiological studies do not use them [@hernan2020]; and, from the very beginning of epidemiology, causal criteria have been used to assess the plausibility of causal relationships [@hill1965]. We should not forget the benchmark case of John Snow and the cholera outbreak in London, which is considered one of the founding events of modern epidemiology in the 19th century.

## John Snow and the Cholera Outbreak

During the 19th century, London faced a severe cholera outbreak that claimed thousands of lives. John Snow, a physician, is often credited with pioneering the field of epidemiology through his investigation of this outbreak. By meticulously mapping the cases of cholera and analyzing the patterns of disease spread, Snow was able to identify contaminated water sources as the primary cause of the epidemic. His work not only provided critical insights into the transmission of cholera but also laid the groundwork for modern epidemiological methods, emphasizing the importance of data collection, analysis, and evidence-based interventions in public health. **He determined the cause of the outbreak using only descriptive statistics and spatial analysis, without the use of causal diagrams.** This historical example underscores the significance of observational studies and statistical reasoning in understanding and controlling disease outbreaks.

@fig-john-snow-map is an interactive reconstruction of the cholera deaths (red dots) and the locations of water pumps (blue icons) in Soho, London, during the 1854 outbreak. This visualization illustrates how Snow's spatial analysis led to the identification of contaminated water sources as the cause of the epidemic.

```{r}
#| label: fig-john-snow-map
#| fig-cap: "John Snow's reconstruction of the 1854 Soho cholera outbreak: cholera deaths (red) and water pumps (blue). The map is interactive in the HTML version and static in the PDF/print version."

# 1. Load the original data mapped by John Snow
if (!requireNamespace("HistData", quietly = TRUE)) install.packages("HistData")
library(HistData)

data("Snow.deaths", package = "HistData")
data("Snow.pumps", package = "HistData")

# 2. Render an interactive map for HTML and a static map for PDF/Word.
#    knitr::is_html_output() is TRUE only when rendering to HTML, so the
#    HTML widget (leaflet) is never produced when targeting PDF — which is
#    what caused the "HTML output found in document targeting pdf" error.
if (knitr::is_html_output()) {

  # ---- Interactive version (HTML) ----
  if (!requireNamespace("leaflet", quietly = TRUE)) install.packages("leaflet")
  library(leaflet)

  # HistData provides coordinates relative to the original map; a simple linear
  # transformation overlays them onto real OpenStreetMap tiles near Broad Street.
  lat_center   <- 51.5132
  lon_center   <- -0.1367
  scale_factor <- 0.00015

  Snow.deaths$lat <- lat_center + (Snow.deaths$y - 12) * scale_factor
  Snow.deaths$lon <- lon_center + (Snow.deaths$x - 12) * scale_factor
  Snow.pumps$lat  <- lat_center + (Snow.pumps$y - 12) * scale_factor
  Snow.pumps$lon  <- lon_center + (Snow.pumps$x - 12) * scale_factor

  leaflet() |>
    addProviderTiles(providers$CartoDB.Positron) |>
    addCircleMarkers(
      data = Snow.deaths,
      lng = ~lon, lat = ~lat,
      radius = 3, color = "#9A1D21", fillOpacity = 0.5,
      stroke = FALSE, popup = "Death"
    ) |>
    addMarkers(
      data = Snow.pumps,
      lng = ~lon, lat = ~lat,
      popup = ~paste("Water Pump ID:", label)
    )

} else {

  # ---- Static version (PDF / Word / any non-HTML format) ----
  if (!requireNamespace("ggplot2", quietly = TRUE)) install.packages("ggplot2")
  library(ggplot2)

  ggplot() +
    geom_point(
      data = Snow.deaths, aes(x = x, y = y),
      color = "#9A1D21", alpha = 0.6, size = 1.6
    ) +
    geom_point(
      data = Snow.pumps, aes(x = x, y = y),
      shape = 24, fill = "#1F6FB2", color = "black", size = 3
    ) +
    coord_equal() +
    labs(
      x = NULL, y = NULL,
      caption = "Red points = cholera deaths; blue triangles = water pumps (Broad Street pump at the centre)."
    ) +
    theme_minimal() +
    theme(
      axis.text  = element_blank(),
      axis.ticks = element_blank(),
      panel.grid = element_blank()
    )
}
```

::: {.callout-tip}
## Take-home message 1

Epidemiology does not necessarily require statistical methods to determine **causes**, nor inferential statistics as a condition to do so. This means researchers should be parsimonious, choosing the correct tools to answer the research question given the epidemiological model.
:::


## Where This Book Goes Next

Snow's investigation raises the question that organises the rest of this book: when are we entitled to call an association *causal*? That question — and the formal tools epidemiologists use to answer it (Hill's viewpoints, the sufficient-component cause model, the counterfactual framework, and directed acyclic graphs) — is the subject of @sec-causality in the next part. From there we build toward the analytical core of the book: modelling longitudinal and repeated-measures data while keeping causal reasoning explicit.

## Conclusions on Epidemiology

In this chapter we introduced epidemiology and its relationship with biostatistics, and we used John Snow's investigation of the 1854 cholera outbreak to show how descriptive and spatial analysis can yield decisive public-health conclusions without any modern causal machinery. We deliberately postponed the formal treatment of causation: rather than scatter Hill's criteria, confounding, and causal diagrams across this introduction, we collect them in a dedicated part on causality (@sec-causality), where they can be compared as competing answers to the same question. This sets the stage for the methods that follow.
CHAP01_EOF

echo ">> Criando 04-causality.qmd..."
cat > 04-causality.qmd <<'CHAP04_EOF'
# Causality and Causal Models {#sec-causality}

::: {.callout-note}
## Learning objectives

By the end of this chapter, you will be able to:

- Explain why association is not causation, using the counterfactual intuition.
- Compare the four dominant ways of reasoning about cause in epidemiology: Hill's viewpoints, the sufficient-component cause model, the potential-outcomes model, and directed acyclic graphs (DAGs).
- Read a set of Rothman "causal pies" and define component, sufficient, and necessary causes.
- State the fundamental problem of causal inference and the identifiability conditions (exchangeability, positivity, consistency).
- Distinguish a confounder, a mediator, and a collider on a DAG, and explain why conditioning on a collider *introduces* bias.
- Recognise the limits of these tools for time-varying exposures, which motivates the longitudinal methods in later parts.
:::

Causation is the hardest concept in epidemiology, and almost everything else in this book hangs from it. To say that an exposure *causes* an outcome is a strong claim: it asserts that intervening on the exposure would change the outcome, and that the observed relationship is not an artefact of confounding, selection, or chance. The trouble is that we rarely get to intervene, and we never observe the same individual both exposed and unexposed at the same moment. Epidemiology has therefore developed several complementary frameworks for reasoning about cause from imperfect, mostly observational, data.

This chapter treats those frameworks not as competitors but as answers to *different questions*. Hill's viewpoints ask **when evidence should persuade us**. The sufficient-component cause model asks **how causes combine to produce disease**. The potential-outcomes model asks **what we even mean by "the effect of an exposure"**. DAGs ask **what we must adjust for, given a causal model**. A researcher who understands all four chooses the right tool for the question rather than defaulting to one habit.

## From association to causation {#sec-types-of-association}

An association between an exposure $A$ and an outcome $Y$ is simply a statistical dependence: knowing $A$ tells us something about $Y$. Causation is stronger. The cleanest way to see the gap is the **counterfactual** idea: $A$ causes $Y$ in an individual if the outcome *would have been different* had the exposure been different, with everything else held as it was. The phrase "everything else held as it was" is doing enormous work, and it is exactly what observational data cannot guarantee.

Associations therefore come in three broad flavours [@gordis2020]:

- **Causal** — changing $A$ changes $Y$.
- **Confounded** — $A$ and $Y$ share a common cause, so they move together without $A$ acting on $Y$. Classic example: in a smoking–lung-cancer study, age is associated with both smoking and lung-cancer risk; left unaddressed it distorts the apparent effect.
- **Spurious (chance)** — the association reflects sampling variability and would not reproduce.

Two further sources of non-causal association deserve early mention because they recur throughout the book: **reverse causation** (the outcome influences the measured exposure, common in cross-sectional data) and **selection bias** (the way individuals enter or remain in the study induces a dependence). We will see that DAGs make all of these visible in a single picture.

## Hill's viewpoints: the classic inductive answer {#sec-hill}

In 1965, Austin Bradford Hill proposed nine *viewpoints* (often called "criteria") to help judge whether an observed association is plausibly causal [@hill1965]. They remain widely taught and used, and they represent the classic, pre-counterfactual way of weighing evidence. They are summarised in @tbl-hill-criteria.

```{r}
#| label: tbl-hill-criteria
#| tbl-cap: "Hill's viewpoints for assessing causation."

if (!requireNamespace("gt", quietly = TRUE)) install.packages("gt")
if (!requireNamespace("tibble", quietly = TRUE)) install.packages("tibble")
library(gt)
library(tibble)

table_hill <- tribble(
  ~Viewpoint, ~Description,
  "Strength", "A strong association is more likely to be causal than a weak one.",
  "Consistency", "The association is observed repeatedly in different studies and populations.",
  "Specificity", "A specific exposure leads to a specific outcome.",
  "Temporality", "The exposure precedes the outcome in time.",
  "Biological gradient", "A dose-response relationship: more exposure, more risk.",
  "Plausibility", "The association is biologically plausible given current knowledge.",
  "Coherence", "The association does not conflict with established theory.",
  "Experiment", "Experimental or interventional evidence supports the relationship.",
  "Analogy", "Similar exposures are known to cause similar outcomes."
)

table_hill |>
  gt() |>
  cols_label(Viewpoint = "Viewpoint", Description = "Description") |>
  tab_options(table.font.size = 12) |>
  tab_style(
    style = cell_text(weight = "bold"),
    locations = cells_column_labels(columns = everything())
  )
```

Consider the textbook example of **smoking and lung cancer**. The exposure is whether a person smokes; the outcome is the incidence of lung cancer. A simple model relating an outcome $y$ to an exposure $x_1$ is given in @eq-linear-model:

$$
y \sim \alpha + \beta_1 x_1 + \varepsilon_i
$$ {#eq-linear-model}

which here reads $\text{lung cancer}_i \sim \text{intercept} + \text{smoking (yes/no)} + \text{error}_i$. Hill's viewpoints would ask, before any modelling: is the association strong, consistent, dose-responsive, temporally ordered, biologically plausible, and so on. For smoking and lung cancer, the answer to nearly all of them is yes — which is why the causal conclusion became compelling decades before any randomized trial.

::: {.callout-important}
## A modern caution about Hill's viewpoints

Hill never intended these as a checklist, and most are neither necessary nor sufficient. **Temporality** is the only near-necessary condition. **Strength** is especially slippery: as the next section shows, how "strong" a cause looks depends on the prevalence of the *other* causes acting alongside it — not on the biology alone. Treat the viewpoints as a structured prompt for judgement, not as a scoring rubric.
:::

## The sufficient-component cause model (Rothman's causal pies)

Where Hill's viewpoints are about *evidence*, Rothman's sufficient-component cause model is about *mechanism* — how causes physically combine to produce disease [@rothman1976]. Three definitions anchor it:

- A **component cause** is any condition or event that contributes to disease.
- A **sufficient cause** is a *complete* causal mechanism: a minimal set of component causes that inevitably produces the outcome. Once the last component is in place, disease follows.
- A **necessary cause** is a component that appears in *every* sufficient cause; without it, the disease cannot occur.

@fig-causal-pies shows the idea as "causal pies." Each pie is one sufficient cause; each slice is a component cause.

```{r}
#| label: fig-causal-pies
#| fig-cap: "The sufficient-component cause model. Each pie is a distinct sufficient cause (a complete mechanism); each slice is a component cause. Component A appears in every pie, so it is a *necessary* cause."

if (!requireNamespace("ggplot2", quietly = TRUE)) install.packages("ggplot2")
library(ggplot2)

pies <- data.frame(
  sufficient = factor(
    rep(c("Sufficient cause I", "Sufficient cause II", "Sufficient cause III"), each = 3),
    levels = c("Sufficient cause I", "Sufficient cause II", "Sufficient cause III")
  ),
  component = c("A", "B", "C",  "A", "D", "E",  "A", "F", "G"),
  share = 1
)
pies$role <- ifelse(pies$component == "A", "Necessary component (A)", "Other components")

ggplot(pies, aes(x = "", y = share, fill = role)) +
  geom_col(width = 1, color = "white") +
  coord_polar(theta = "y") +
  facet_wrap(~ sufficient) +
  geom_text(aes(label = component), position = position_stack(vjust = 0.5), size = 4.5) +
  scale_fill_manual(values = c(
    "Necessary component (A)" = "#9A1D21",
    "Other components"        = "#9FB6C9"
  )) +
  labs(fill = NULL) +
  theme_void(base_size = 12) +
  theme(legend.position = "bottom", strip.text = element_text(face = "bold"))
```

This deceptively simple picture has deep consequences:

- **Multicausality.** Most outcomes have several sufficient causes; there is rarely a single "the cause."
- **Interaction is biology, not a statistical artefact.** Two components in the *same* pie act together — this is biologic synergy. It need not coincide with statistical interaction on any particular scale.
- **Strength is contextual.** A component cause looks "strong" only when its complementary components are common in the population. The same biological cause can appear strong in one population and weak in another. This is precisely why Hill's "strength" viewpoint must be read with care.
- **Prevention.** Blocking *any single* component breaks that whole sufficient cause — you do not need to remove every cause to prevent disease.
- **Induction period.** Disease occurs only when the *last* component falls into place; the gap from the first to the last component is the induction period.

## The potential-outcomes (counterfactual) model

The potential-outcomes framework, due to Neyman and developed by Rubin, makes the counterfactual intuition formal and is the foundation of modern causal inference [@rubin1974; @hernan2020]. For a binary exposure $A \in \{0,1\}$, each individual $i$ has **two potential outcomes**:

- $Y_i^{a=1}$ — the outcome that *would* occur under exposure,
- $Y_i^{a=0}$ — the outcome that *would* occur without it.

The **individual causal effect** is $Y_i^{a=1} - Y_i^{a=0}$. The catch — the **fundamental problem of causal inference** — is that we only ever observe the potential outcome corresponding to the exposure the person actually received; the other is counterfactual and forever missing (@tbl-potential-outcomes).

```{r}
#| label: tbl-potential-outcomes
#| tbl-cap: "The fundamental problem of causal inference: only the potential outcome matching the exposure actually received is observed (the other is counterfactual, shown as '?'), so the individual causal effect is never identified directly."

if (!requireNamespace("gt", quietly = TRUE)) install.packages("gt")
if (!requireNamespace("tibble", quietly = TRUE)) install.packages("tibble")
library(gt)
library(tibble)

po <- tribble(
  ~Individual, ~`Exposure A`, ~`Y(1)`, ~`Y(0)`, ~`Effect Y(1)-Y(0)`,
  "1", "1", "1", "?", "?",
  "2", "0", "?", "1", "?",
  "3", "1", "0", "?", "?",
  "4", "0", "?", "0", "?"
)

po |>
  gt() |>
  tab_options(table.font.size = 12) |>
  tab_style(
    style = cell_text(weight = "bold"),
    locations = cells_column_labels(columns = everything())
  )
```

Because individual effects are unidentifiable, we target the **average causal effect**, $\text{ACE} = E[Y^{a=1}] - E[Y^{a=0}]$. This population quantity is *not* the same as the associational contrast $E[Y \mid A=1] - E[Y \mid A=0]$ that a naïve analysis estimates. They coincide only under three identifiability conditions:

- **Exchangeability (no unmeasured confounding):** $Y^{a} \perp\!\!\!\perp A$, possibly within levels of measured covariates. A randomized trial guarantees this by design; observational studies must argue for it.
- **Positivity:** every individual has a non-zero probability of each exposure level.
- **Consistency:** the potential outcome under the observed exposure equals the observed outcome.

These three conditions are the bridge from data to causal claims, and they reappear whenever we fit a model in later chapters and interpret a coefficient as an effect.

## Structural causal models and DAGs

A directed acyclic graph encodes the qualitative causal assumptions of a problem: nodes are variables, arrows are direct causal effects, and the absence of an arrow is itself an assumption [@pearl2009; @greenland1999]. From the graph we can read which associations are causal and which are spurious, and — crucially — which variables to adjust for to recover the effect of interest. Three building blocks govern everything (@fig-dag-triad).

```{r}
#| label: fig-dag-triad
#| fig-cap: "The three elementary causal structures. Confounder Z is a common cause of X and Y (adjust for it). Mediator M lies on the causal path (do not adjust if you want the total effect). Collider C is a common effect of X and Y (adjusting for it *introduces* bias)."

if (!requireNamespace("dagitty", quietly = TRUE)) install.packages("dagitty")
if (!requireNamespace("ggdag", quietly = TRUE)) install.packages("ggdag")
if (!requireNamespace("ggplot2", quietly = TRUE)) install.packages("ggplot2")
if (!requireNamespace("patchwork", quietly = TRUE)) install.packages("patchwork")
library(ggdag)
library(ggplot2)
library(patchwork)

conf <- dagify(Y ~ X, Y ~ Z, X ~ Z,
               coords = list(x = c(X = 0, Y = 2, Z = 1), y = c(X = 0, Y = 0, Z = 1)))
med  <- dagify(M ~ X, Y ~ M,
               coords = list(x = c(X = 0, M = 1, Y = 2), y = c(X = 0, M = 0, Y = 0)))
coll <- dagify(C ~ X, C ~ Y,
               coords = list(x = c(X = 0, C = 1, Y = 2), y = c(X = 0, C = -1, Y = 0)))

p1 <- ggdag(conf) + theme_dag() + labs(title = "Confounder (Z)")
p2 <- ggdag(med)  + theme_dag() + labs(title = "Mediator (M)")
p3 <- ggdag(coll) + theme_dag() + labs(title = "Collider (C)")

p1 | p2 | p3
```

- A **confounder** is a common cause of exposure and outcome (the $Z$ in the left panel). It opens a non-causal "backdoor" path $X \leftarrow Z \rightarrow Y$. Adjusting for $Z$ closes the path and de-biases the estimate.
- A **mediator** lies on the causal path from exposure to outcome ($X \rightarrow M \rightarrow Y$). Adjusting for it removes part of the very effect you want, so you leave it alone when targeting the *total* effect (and model it deliberately when decomposing direct and indirect effects).
- A **collider** is a common effect of two variables ($X \rightarrow C \leftarrow Y$). The path through a collider is *closed* by default; conditioning on it (by adjustment, stratification, or selection) *opens* it and **creates** a spurious association. This is the single most counter-intuitive idea in the framework, and it explains many puzzling "paradoxes" in the literature.

The formal rule that ties this together is the **backdoor criterion**: a set of covariates suffices to identify the effect of $X$ on $Y$ if it blocks every backdoor path and contains no descendants of $X$. Choosing that set is a modelling decision, not a statistical one — which is why the next chapter is devoted to using DAGs for covariate selection in practice.

## How the four models fit together

@fig-causality-timeline places the frameworks in historical order, but the more important point is conceptual: they answer different questions and are strongest in combination.

```{r}
#| label: fig-causality-timeline
#| fig-cap: "Four complementary frameworks for reasoning about cause, in historical order. They answer different questions — when to be persuaded, how causes combine, what an effect means, and what to adjust for."

if (!requireNamespace("ggplot2", quietly = TRUE)) install.packages("ggplot2")
library(ggplot2)

tl <- data.frame(
  year  = c(1854, 1965, 1974, 1976, 1999),
  label = c("Snow:\nspatial reasoning",
            "Hill:\nviewpoints",
            "Neyman-Rubin:\npotential outcomes",
            "Rothman:\nsufficient-component",
            "Greenland-Pearl-Robins:\nDAGs in epidemiology"),
  ypos  = c(1, -1, 1, -1, 1)
)

ggplot(tl, aes(x = year, y = 0)) +
  geom_hline(yintercept = 0, color = "grey60") +
  geom_point(size = 3, color = "#9A1D21") +
  geom_segment(aes(xend = year, yend = ypos * 0.15), color = "grey60") +
  geom_text(aes(y = ypos * 0.55, label = label), size = 3, lineheight = 0.9) +
  scale_x_continuous(breaks = tl$year) +
  coord_cartesian(ylim = c(-1, 1)) +
  labs(x = NULL, y = NULL) +
  theme_minimal(base_size = 11) +
  theme(
    axis.text.y = element_blank(),
    panel.grid  = element_blank(),
    axis.ticks.y = element_blank()
  )
```

A useful way to hold the four together:

- **Hill** — *epistemic*: when should a body of evidence persuade us that a relationship is causal?
- **Rothman's pies** — *mechanistic*: how do component causes combine into complete mechanisms, and what does that imply for prevention and interaction?
- **Potential outcomes** — *definitional*: what do we precisely mean by "the effect of an exposure," and under what conditions can we estimate it?
- **DAGs** — *operational*: given an explicit causal model, which variables must we adjust for, and which must we leave alone?

The rest of this book lives mostly in the last two. We use DAGs to choose adjustment sets and potential outcomes to define the estimands, then fit models — generalized linear models and, for longitudinal data, generalized estimating equations — to estimate them.

## A caution for longitudinal data

Everything above was framed for a single exposure measured once. Repeated-measures data introduce a genuinely harder problem: a **time-varying exposure** together with a **time-varying confounder that is itself affected by earlier exposure**. In that situation, the confounder is simultaneously something you must adjust for (to block confounding) *and* a mediator/collider you must not adjust for (because conditioning on it biases the estimate). Standard adjustment — including ordinary regression and the GEE models we develop later — cannot resolve this tension.

The solution is a family of methods known as **g-methods** (marginal structural models with inverse-probability weighting, and the g-formula), built directly on the potential-outcomes framework. They are beyond the scope of this book, but every reader working with longitudinal exposures should know they exist and recognise when the standard tools are not enough. We return to this warning when we reach repeated-measures modelling.

## Key terms

Counterfactual
: What would have happened to the same unit under a different exposure.

Sufficient cause
: A complete causal mechanism; a minimal set of component causes that inevitably produces the outcome.

Necessary cause
: A component cause present in every sufficient cause.

Average causal effect
: The population contrast $E[Y^{a=1}] - E[Y^{a=0}]$.

Exchangeability
: The condition that potential outcomes are independent of the exposure actually received (no unmeasured confounding).

Confounder / Mediator / Collider
: A common cause / an intermediate on the causal path / a common effect of two variables.

## Exercises

1. For the smoking–lung-cancer example, go through Hill's nine viewpoints and classify each as supporting, neutral, or not applicable. Which single viewpoint is closest to necessary?
2. Draw a set of causal pies for a disease with two sufficient causes that share one component. Mark the necessary cause (if any) and explain how the "strength" of a component would change if its complement became rarer.
3. Using @tbl-potential-outcomes, explain in your own words why randomization makes the associational contrast equal to the average causal effect.
4. Give an example, from birth-cohort research, where conditioning on a variable would open a collider path and bias the estimate.
CHAP04_EOF

echo ">> Completando references.bib (entradas que faltavam + novas)..."
cat >> references.bib <<'BIB_EOF'

@book{gordis2020,
  title     = {Gordis Epidemiology},
  author    = {Celentano, David D. and Szklo, Moyses},
  edition   = {6},
  year      = {2020},
  publisher = {Elsevier},
  address   = {Philadelphia, PA}
}

@book{james2021,
  title     = {An Introduction to Statistical Learning: with Applications in R},
  author    = {James, Gareth and Witten, Daniela and Hastie, Trevor and Tibshirani, Robert},
  edition   = {2},
  year      = {2021},
  publisher = {Springer},
  address   = {New York}
}

@book{hernan2020,
  title     = {Causal Inference: What If},
  author    = {Hern{\'a}n, Miguel A. and Robins, James M.},
  year      = {2020},
  publisher = {Chapman \& Hall/CRC},
  address   = {Boca Raton}
}

@article{hill1965,
  title     = {The Environment and Disease: Association or Causation?},
  author    = {Hill, Austin Bradford},
  journal   = {Proceedings of the Royal Society of Medicine},
  volume    = {58},
  number    = {5},
  pages     = {295--300},
  year      = {1965},
  doi       = {10.1177/003591576505800503}
}

@article{rothman1976,
  title     = {Causes},
  author    = {Rothman, Kenneth J.},
  journal   = {American Journal of Epidemiology},
  volume    = {104},
  number    = {6},
  pages     = {587--592},
  year      = {1976},
  doi       = {10.1093/oxfordjournals.aje.a112335}
}

@article{rubin1974,
  title     = {Estimating Causal Effects of Treatments in Randomized and Nonrandomized Studies},
  author    = {Rubin, Donald B.},
  journal   = {Journal of Educational Psychology},
  volume    = {66},
  number    = {5},
  pages     = {688--701},
  year      = {1974},
  doi       = {10.1037/h0037350}
}

@book{pearl2009,
  title     = {Causality: Models, Reasoning, and Inference},
  author    = {Pearl, Judea},
  edition   = {2},
  year      = {2009},
  publisher = {Cambridge University Press},
  address   = {New York}
}

@article{greenland1999,
  title     = {Causal Diagrams for Epidemiologic Research},
  author    = {Greenland, Sander and Pearl, Judea and Robins, James M.},
  journal   = {Epidemiology},
  volume    = {10},
  number    = {1},
  pages     = {37--48},
  year      = {1999},
  doi       = {10.1097/00001648-199901000-00008}
}
BIB_EOF

echo ">> Reescrevendo _quarto.yml com as seis partes..."
cat > _quarto.yml <<'YAML_EOF'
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
    orcid: "0000-0002-6900-7185"   # << CONFIRA o ORCID
  date: "6/25/2026"
  chapters:
    - index.qmd
    - part: "Part I — Foundations"
      chapters:
        - 01-epidemiology.qmd
        - 02-probability-descriptive.qmd
        - 03-inference.qmd
    - part: "Part II — Causality and Causal Inference"
      chapters:
        - 04-causality.qmd
        - 05-dags-covariate-selection.qmd
    - part: "Part III — Study Designs"
      chapters:
        - 06-designs.qmd
    - part: "Part IV — From Linear Models to GLMs"
      chapters:
        - 07-linear-models.qmd
        - 08-glm.qmd
    - part: "Part V — Longitudinal and Repeated-Measures Analysis"
      chapters:
        - 09-longitudinal-data.qmd
        - 10-correlation-structures.qmd
        - 11-gee.qmd
        - 12-missing-data.qmd
    - part: "Part VI — Practice and Case Studies"
      chapters:
        - 13-workflow.qmd
        - 14-case-studies.qmd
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
YAML_EOF


git add 01-epidemiology.qmd 04-causality.qmd references.bib _quarto.yml
git add -A

echo ""
echo "============================================================"
echo " Reestruturação concluída. Nova ordem:"
echo "   Part I   Foundations            01,02,03"
echo "   Part II  Causality              04-causality, 05-dags-covariate-selection"
echo "   Part III Study Designs          06-designs"
echo "   Part IV  Linear -> GLMs         07,08"
echo "   Part V   Longitudinal/Repeated  09,10,11,12"
echo "   Part VI  Practice & Cases       13,14"
echo ""
echo " Próximos passos:"
echo "   1. git status        # revise"
echo "   2. quarto render     # confirme que compila"
echo "   3. git commit -m 'Add Causality part; new causality chapter; renumber chapters; fix bibliography'"
echo "============================================================"
