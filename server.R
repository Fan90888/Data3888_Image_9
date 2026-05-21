library(shiny)
library(bslib)
library(ggplot2)

server <- function(input, output, session) {
  
  observeEvent(input$go_home, {
    nav_select("pages", "home")
  })
  
  observeEvent(input$go_model, {
    nav_select("pages", "model")
  })
  
  observeEvent(input$go_prediction, {
    nav_select("pages", "prediction")
  })
  
  observeEvent(input$go_cases, {
    nav_select("pages", "cases")
  })
  
  observeEvent(input$go_case_settings, {
    if (is.null(selected_case())) {
      showNotification("Please open a case from the Case Library first.", type = "message")
      nav_select("pages", "cases")
      return()
    }
    nav_select("pages", "case_settings")
  })
  
  observeEvent(input$go_case_results, {
    if (is.null(selected_case())) {
      showNotification("Please open a case from the Case Library first.", type = "message")
      nav_select("pages", "cases")
      return()
    }
    nav_select("pages", "case_results")
  })
  
  observeEvent(input$start, {
    nav_select("pages", "model")
  })
  
  upload_dir <- file.path(getwd(), "www", "uploaded_cases")
  dir.create(upload_dir, recursive = TRUE, showWarnings = FALSE)
  explanation_dir <- file.path(upload_dir, "explanations")
  dir.create(explanation_dir, recursive = TRUE, showWarnings = FALSE)
  case_index_path <- file.path(upload_dir, "cases.csv")
  
  initial_cases <- if (file.exists(case_index_path)) {
    read.csv(case_index_path, stringsAsFactors = FALSE)
  } else {
    data.frame(
      id = character(),
      image_src = character(),
      upload_time = character(),
      stringsAsFactors = FALSE
    )
  }

  if ("true_class" %in% names(initial_cases)) {
    initial_cases <- initial_cases %>% select(-true_class)
    write.csv(initial_cases, case_index_path, row.names = FALSE)
  }

  initial_cases <- initial_cases %>%
    filter(
      !is.na(id),
      nzchar(id),
      !is.na(image_src),
      nzchar(image_src)
    )
  
  case_library <- reactiveVal(initial_cases)
  
  selected_case <- reactiveVal(NULL)
  
  case_prediction <- reactiveVal(NULL)
  case_prediction_abn <- reactiveVal(NULL)

  server_env <- environment()

  ensure_predict_loaded <- local({
    loaded <- FALSE
    function() {
      if (!loaded) {
        configure_prediction_python()
        reticulate::source_python("predict.py", envir = server_env)
        loaded <<- TRUE
      }
    }
  })
  
  observeEvent(input$upload_new_case, {
    nav_select("pages", "cases")
  })
  
  observeEvent(input$save_uploaded_case, {
    req(input$case_upload)
    
    current_cases <- case_library()
    new_id <- sprintf("CASE_%03d", nrow(current_cases) + 1)
    extension <- tools::file_ext(input$case_upload$name)
    if (identical(extension, "")) {
      extension <- "png"
    }
    
    stored_name <- paste0(new_id, ".", tolower(extension))
    stored_path <- file.path(upload_dir, stored_name)
    copied <- file.copy(input$case_upload$datapath, stored_path, overwrite = TRUE)
    if (!copied || !file.exists(stored_path) || file.info(stored_path)$size < 1024) {
      if (file.exists(stored_path)) {
        unlink(stored_path)
      }
      showNotification("Could not save the uploaded image. Please try again.", type = "error")
      return()
    }
    
    new_case <- data.frame(
      id = new_id,
      image_src = file.path("uploaded_cases", stored_name),
      upload_time = format(Sys.time(), "%Y-%m-%d %H:%M"),
      stringsAsFactors = FALSE
    )
    
    updated_cases <- rbind(current_cases, new_case)
    case_library(updated_cases)
    write.csv(updated_cases, case_index_path, row.names = FALSE)
    showNotification("Case saved to library. Click Open to continue.", type = "message")
  })
  
  observeEvent(input$open_case_id, {
    selected <- case_library() %>%
      filter(id == input$open_case_id)
    
    req(nrow(selected) == 1)
    selected_case(as.list(selected[1, ]))
    case_prediction(NULL)
    case_prediction_abn(NULL)
    nav_select("pages", "case_settings")
  })
  
  observeEvent(input$run_case_comparison, {
    case <- selected_case()
    req(case)
    
    image_path <- file.path(getwd(), "www", case$image_src)
    explanation_base <- tools::file_path_sans_ext(basename(case$image_src))
    explanation_key <- paste(
      explanation_base,
      input$case_scenario,
      gsub("[^A-Za-z0-9]+", "_", input$case_strategy),
      sep = "_"
    )
    resnet_explanation_path <- file.path(
      explanation_dir,
      paste0(explanation_key, "_resnet18_explanation.png")
    )
    abn_explanation_path <- file.path(
      explanation_dir,
      paste0(explanation_key, "_abn_explanation.png")
    )
    
    prediction_error <- function(error) {
      list(
        label = "Prediction unavailable",
        confidence = NA_real_,
        error = conditionMessage(error)
      )
    }

    prediction <- withProgress(
      message = "Preparing prediction environment",
      detail = "The first cloud prediction can take a few minutes while Python and PyTorch are prepared.",
      value = 0,
      {
        tryCatch(
          {
            incProgress(0.35, detail = "Loading Python prediction code")
            ensure_predict_loaded()
            incProgress(0.35, detail = "Running ResNet18")
            predict_image(
              image_path,
              model_type = "ResNet18",
              scenario = input$case_scenario,
              strategy = input$case_strategy,
              explanation_output_path = resnet_explanation_path
            )
          },
          error = prediction_error
        )
      }
    )

    prediction_abn <- withProgress(
      message = "Running ABN prediction",
      detail = "Generating the attention-based explanation map.",
      value = 0,
      {
        tryCatch(
          {
            ensure_predict_loaded()
            incProgress(0.7, detail = "Running ResNet18 + ABN")
            predict_image(
              image_path,
              model_type = "ResNet18 + ABN",
              scenario = input$case_scenario,
              strategy = input$case_strategy,
              explanation_output_path = abn_explanation_path
            )
          },
          error = prediction_error
        )
      }
    )
    
    case_prediction(prediction)
    case_prediction_abn(prediction_abn)
    nav_select("pages", "case_results")
  })
  
  observeEvent(input$back_to_library, {
    nav_select("pages", "cases")
  })
  
  output$selected_case_title <- renderText({
    case <- selected_case()
    if (is.null(case)) {
      return("No Case Selected")
    }
    
    paste("Selected Case:", case$id)
  })
  
  output$selected_case_meta <- renderUI({
    case <- selected_case()
    if (is.null(case)) {
      return(tags$div("Please upload and save a case first."))
    }
    
    tags$div(
      tags$div(strong("Upload Time: "), case$upload_time)
    )
  })
  
  output$results_subtitle <- renderText({
    case <- selected_case()
    if (is.null(case)) {
      return("Upload and open a case before running prediction.")
    }
    
    paste(
      "Predictions and explanation maps for",
      case$id,
      "using the",
      input$case_scenario,
      "training setup with",
      input$case_strategy,
      "strategy."
    )
  })

  output$resnet_prediction <- renderText({
    prediction <- case_prediction()
    if (is.null(prediction)) {
      return("Run model")
    }
    
    prediction$label
  })
  
  output$prediction_summary <- renderUI({
    prediction <- case_prediction()
    prediction_abn <- case_prediction_abn()
    if (is.null(prediction)) {
      return(tags$p("Run the selected case to view the model output."))
    }
    
    if (!is.null(prediction$error)) {
      return(tags$p(prediction$error))
    }

    if (!is.null(prediction_abn) && !is.null(prediction_abn$error)) {
      return(tags$p(prediction_abn$error))
    }

    abn_label <- if (is.null(prediction_abn)) "not available" else prediction_abn$label
    agreement_text <- if (!is.null(prediction_abn) && identical(prediction$label, prediction_abn$label)) {
      "Both models agree, so the explanation maps are useful for checking whether they rely on similar tissue regions."
    } else if (!is.null(prediction_abn)) {
      "The models disagree, so compare the highlighted regions carefully before trusting either label."
    } else {
      "Only the ResNet18 result is available for this run."
    }

    tags$div(
      tags$p(
        "ResNet18 predicts ",
        tags$strong(prediction$label),
        ". ResNet18 + ABN predicts ",
        tags$strong(abn_label),
        "."
      ),
      tags$p(agreement_text),
      tags$p(
        tags$strong("Explanation map: "),
        "brighter or warmer areas show the image regions that contributed most to the model output. For ResNet18 this is a Grad-CAM focus map; for ResNet18 + ABN it is an attention-based focus map."
      ),
      tags$p(
        tags$strong("What to check: "),
        "the highlighted area should overlap with plausible diagnostic tissue, not blank background, staining artefact, or image border. If the focus area is not plausible, use the prediction cautiously and compare it with the other model."
      )
    )
  })

  output$abn_prediction <- renderText({
    prediction <- case_prediction_abn()
    if (is.null(prediction)) {
      return("Run model")
    }
    
    prediction$label
  })

  output$case_library_count <- renderText({
    count <- nrow(case_library())
    paste0("You have ", count, " saved case", ifelse(count == 1, ".", "s."))
  })
  
  output$case_library_ui <- renderUI({
    cases <- case_library()
    
    if (nrow(cases) == 0) {
      return(div(class = "empty-library", "No saved cases yet. Upload an image and click Save Case."))
    }
    
    rows <- lapply(seq_len(nrow(cases)), function(i) {
      case <- cases[i, ]
      tags$tr(
        tags$td(case$id),
        tags$td(img(src = case$image_src, class = "thumb-img")),
        tags$td(case$upload_time),
        tags$td(
          tags$button(
            type = "button",
            class = "case-link-button",
            onclick = sprintf("Shiny.setInputValue('open_case_id', '%s', {priority: 'event'})", case$id),
            "Open"
          )
        )
      )
    })
    
    tags$table(
      class = "case-table",
      tags$thead(
        tags$tr(
          tags$th("Case ID"),
          tags$th("Preview"),
          tags$th("Upload Time"),
          tags$th("Action")
        )
      ),
      tags$tbody(rows)
    )
  })
  
  output$selected_case_image <- renderUI({
    case <- selected_case()
    if (is.null(case)) {
      return(div(class = "empty-library", "No image selected."))
    }
    
    img(src = case$image_src, class = "selected-image")
  })
  
  gradcam_image <- function(prediction) {
    case <- selected_case()
    if (!is.null(prediction) && !is.null(prediction$explanation_path)) {
      image_src <- file.path(
        "uploaded_cases",
        "explanations",
        basename(prediction$explanation_path)
      )
    } else {
      image_src <- if (is.null(case)) "case_patch.png" else case$image_src
    }
    img(src = image_src, class = "gradcam-img")
  }
  
  output$gradcam_image_1 <- renderUI(gradcam_image(case_prediction()))
  output$gradcam_image_2 <- renderUI(gradcam_image(case_prediction_abn()))
  
  imbalance_data <- reactive({
    req(input$scenario)
    
    scenario_counts %>%
      filter(scenario == input$scenario) %>%
      mutate(
        Class = class,
        Count = count
      )
  })
  
  output$imbalance_plot <- renderPlot({
    df <- imbalance_data()
    
    y_max <- max(df$Count) * 1.15
    
    ggplot(df, aes(x = Class, y = Count, fill = Class)) +
      geom_col(width = 0.58, alpha = 0.92) +
      geom_text(
        aes(label = Count),
        vjust = -0.5,
        size = 5,
        fontface = "bold"
      ) +
      scale_fill_manual(
        values = c(
          "Non-cancerous" = "#9B82E5",
          "DCIS" = "#EF5C9E",
          "Invasive" = "#83BD5B"
        )
      ) +
      scale_y_continuous(
        limits = c(0, y_max),
        expand = expansion(mult = c(0, 0.05))
      ) +
      labs(
        x = NULL,
        y = "Number of Patches"
      ) +
      theme_minimal(base_size = 15) +
      theme(
        legend.position = "bottom",
        legend.title = element_blank(),
        panel.grid.major.x = element_blank(),
        panel.grid.minor = element_blank(),
        axis.text.x = element_text(face = "bold", color = "#081426"),
        axis.title.y = element_text(face = "bold", color = "#081426"),
        plot.margin = margin(10, 10, 10, 10)
      )
  })
  
  output$scenario_info <- renderUI({
    df <- imbalance_data()
    
    selected_class <- dplyr::case_when(
      input$scenario %in% c("NonCancerous_2x", "NonCancerous_4x", "NonCancerous_8x") ~ "Non-cancerous",
      TRUE ~ NA_character_
    )
    
    distribution_text <- paste(
      df$Class,
      df$Count,
      sep = " ",
      collapse = " | "
    )
    
    ratio_text <- if (input$scenario == "Balanced") {
      "Balanced three-class ratio: 1:1:1"
    } else {
      ratio_label <- dplyr::case_when(
        input$scenario == "NonCancerous_2x" ~ "2:1:1",
        input$scenario == "NonCancerous_4x" ~ "4:1:1",
        input$scenario == "NonCancerous_8x" ~ "8:1:1",
        TRUE ~ "imbalanced"
      )
      paste0(selected_class, " majority ratio: ", ratio_label)
    }

    note_text <- if (input$scenario == "Balanced") {
      "Balanced data is the reference point. The 2x, 4x, and 8x scenarios show increasing non-cancerous dominance."
    } else {
      "This page shows how uneven the class distribution is in the selected scenario."
    }
    
    tags$div(
      tags$div(
        style = "font-size: 18px; font-weight: 800; margin-bottom: 14px; color: #081426;",
        ratio_text
      ),
      
      tags$div(
        style = "margin-bottom: 10px;",
        note_text
      ),

      tags$div(
        style = "margin-bottom: 0; color: #4b5872;",
        tags$div(style = "font-weight: 800; color: #4625d1;", "Distribution"),
        tags$div(distribution_text)
      )
    )
  })
  
  output$imbalance_ratio <- renderText({
    df <- imbalance_data()
    counts <- df$Count
    
    ratio <- round(max(counts) / min(counts), 2)
    
    if (length(unique(counts)) == 1) {
      "Balanced three-class ratio: 1:1:1"
    } else {
      paste0("Non-cancerous majority ratio: ", ratio, ":1")
    }
  })

  strategy_label_map <- c(
    "No handling" = "no_strategy",
    "Mean over/under sampling" = "resampling_strategy",
    "Class weights" = "weights_strategy",
    "Focal loss" = "focal_strategy"
  )

  strategy_display_map <- c(
    "no_strategy" = "No handling",
    "resampling_strategy" = "Mean over/under sampling",
    "weights_strategy" = "Class weights",
    "focal_strategy" = "Focal loss"
  )

  performance_model_data <- reactive({
    req(input$performance_model_type)
    req(input$performance_scenario)

    performance_results %>%
      filter(
        condition == input$performance_scenario,
        is_abn == (input$performance_model_type == "ResNet18 + ABN")
      ) %>%
      mutate(
        Strategy = factor(
          strategy_display_map[strategy],
          levels = c("No handling", "Mean over/under sampling", "Class weights", "Focal loss")
        )
      )
  })

  selected_performance_run <- reactive({
    req(input$performance_strategy)

    selected_run <- performance_model_data() %>%
      filter(strategy == strategy_label_map[[input$performance_strategy]])

    req(nrow(selected_run) == 1)
    selected_run
  })

  output$metric_summary <- renderUI({
    req(input$performance_metric)
    selected_run <- selected_performance_run()

    if (input$performance_metric == "Macro-F1") {
      return(
        tags$div(
          class = "metric-summary",
          tags$div(class = "metric-summary-label", "Macro-F1"),
          tags$div(class = "metric-summary-value", sprintf("%.3f", selected_run$macro_f1)),
          tags$div(class = "metric-summary-note", "Average of the three class F1 scores shown below.")
        )
      )
    }

    NULL
  })
  
  output$performance_plot <- renderPlot({
    req(input$performance_model_type)
    req(input$performance_scenario)
    req(input$performance_metric)
    req(input$performance_strategy)

    selected_run <- selected_performance_run()

    metric_columns <- switch(
      input$performance_metric,
      "Macro-F1" = c("f1_class0", "f1_class1", "f1_class2"),
      "Recall" = c("recall_class0", "recall_class1", "recall_class2"),
      "Precision" = c("precision_class0", "precision_class1", "precision_class2"),
      "PR-AUC" = c("pr_auc_class0", "pr_auc_class1", "pr_auc_class2")
    )

    plot_data <- data.frame(
      Class = factor(
        c("Non-cancerous", "DCIS", "Invasive"),
        levels = c("Non-cancerous", "DCIS", "Invasive")
      ),
      Value = as.numeric(selected_run[1, metric_columns]),
      stringsAsFactors = FALSE
    )

    plot_title <- if (input$performance_metric == "Macro-F1") {
      "Class-wise F1 scores"
    } else {
      paste0(input$performance_metric, " by class")
    }
    
    ggplot(plot_data, aes(x = Class, y = Value, fill = Class)) +
      geom_col(width = 0.62) +
      geom_text(
        aes(label = sprintf("%.2f", Value)),
        vjust = -0.45,
        size = 5,
        fontface = "bold"
      ) +
      scale_fill_manual(
        values = c(
          "Non-cancerous" = "#9B82E5",
          "DCIS" = "#EF5C9E",
          "Invasive" = "#83BD5B"
        )
      ) +
      scale_y_continuous(
        limits = c(0, 1),
        breaks = seq(0, 1, 0.2)
      ) +
      labs(
        title = plot_title,
        x = NULL,
        y = ifelse(input$performance_metric == "Macro-F1", "F1 score", input$performance_metric),
        fill = NULL
      ) +
      theme_minimal(base_size = 15) +
      theme(
        legend.position = "none",
        panel.grid.major.x = element_blank(),
        panel.grid.minor = element_blank(),
        axis.text.x = element_text(face = "bold", color = "#081426"),
        axis.title.y = element_text(face = "bold", color = "#081426"),
        plot.title = element_text(face = "bold", color = "#081426", size = 18)
      )
  })
  
    
}
