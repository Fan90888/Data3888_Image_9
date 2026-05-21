library(readr)
library(dplyr)
library(ggplot2)
library(reticulate)

base_python_requirements <- c(
  "pillow",
  "numpy",
  "matplotlib"
)

torch_python_requirements <- c(
  "torch==2.2.2",
  "torchvision==0.17.2"
)

local_venv_python <- file.path(getwd(), ".venv", "bin", "python")
use_local_venv <- identical(Sys.getenv("DATA3888_USE_LOCAL_VENV"), "true")
is_shinyapps <- identical(Sys.info()[["user"]], "shiny")
shinyapps_venv <- "data3888-image9"
shinyapps_venv_python <- file.path(
  path.expand("~"),
  ".virtualenvs",
  shinyapps_venv,
  "bin",
  "python"
)

configure_prediction_python <- local({
  configured <- FALSE

  function() {
    if (configured) {
      return(invisible(TRUE))
    }

    if (is_shinyapps) {
      if (!file.exists(shinyapps_venv_python)) {
        python_path <- install_python(version = "3.10:latest")
        virtualenv_create(
          envname = shinyapps_venv,
          python = python_path,
          packages = character()
        )
        virtualenv_install(
          envname = shinyapps_venv,
          packages = base_python_requirements,
          ignore_installed = TRUE
        )
        virtualenv_install(
          envname = shinyapps_venv,
          packages = torch_python_requirements,
          ignore_installed = TRUE
        )
      }

      use_virtualenv(shinyapps_venv, required = TRUE)
    } else if (use_local_venv && file.exists(local_venv_python)) {
      use_python(local_venv_python, required = TRUE)
    } else {
      Sys.setenv(RETICULATE_USE_MANAGED_VENV = "yes")
      py_require(
        c(base_python_requirements, torch_python_requirements),
        python_version = ">=3.10,<3.12",
        action = "set"
      )
    }

    configured <<- TRUE
    invisible(TRUE)
  }
})

scenario_counts <- read_csv("shiny_data/scenario_counts.csv", show_col_types = FALSE)

scenario_counts <- scenario_counts %>%
  mutate(
    class = recode(
      class,
      "Non-Cancerous" = "Non-cancerous"
    ),
    class = factor(
      class,
      levels = c("Non-cancerous", "DCIS", "Invasive")
    )
  )

scenario_label_map <- c(
  "Balanced (1:1:1)" = "Balanced",
  "Non-cancerous 2x (2:1:1)" = "NonCancerous_2x",
  "Non-cancerous 4x (4:1:1)" = "NonCancerous_4x",
  "Non-cancerous 8x (8:1:1)" = "NonCancerous_8x"
)

strategy_label_map <- c(
  "No handling" = "no_strategy",
  "Mean over/under sampling" = "resampling_strategy",
  "Class weights" = "weights_strategy",
  "Focal loss" = "focal_strategy"
)

model_pair_available <- function(scenario, strategy) {
  file.exists(file.path("model", "resnet-18", paste0("best_", scenario, "_", strategy, ".pth"))) &&
    file.exists(file.path("model", "resnet-18-abn", paste0("best_", scenario, "_", strategy, "_abn.pth")))
}

available_case_grid <- expand.grid(
  scenario = unname(scenario_label_map),
  strategy = unname(strategy_label_map),
  stringsAsFactors = FALSE
) %>%
  filter(mapply(model_pair_available, scenario, strategy)) %>%
  left_join(
    data.frame(
      scenario_label = names(scenario_label_map),
      scenario = unname(scenario_label_map),
      stringsAsFactors = FALSE
    ),
    by = "scenario"
  ) %>%
  left_join(
    data.frame(
      strategy_label = names(strategy_label_map),
      strategy = unname(strategy_label_map),
      stringsAsFactors = FALSE
    ),
    by = "strategy"
  )

available_case_scenario_map <- if (nrow(available_case_grid) > 0) {
  setNames(unique(available_case_grid$scenario), unique(available_case_grid$scenario_label))
} else {
  scenario_label_map
}

available_case_strategy_map <- if (nrow(available_case_grid) > 0) {
  setNames(unique(available_case_grid$strategy), unique(available_case_grid$strategy_label))
} else {
  strategy_label_map
}

scenario_label_lookup <- data.frame(
  display_label = names(scenario_label_map),
  scenario = unname(scenario_label_map),
  stringsAsFactors = FALSE
)

performance_results <- read_csv("results/results_all.csv", show_col_types = FALSE) %>%
  mutate(
    is_abn = as.logical(is_abn),
    strategy = sub("_abn$", "", model)
  )
