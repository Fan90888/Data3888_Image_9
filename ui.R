library(shiny)
library(bslib)

ui <- page_fluid(
  theme = bs_theme(
    version = 5,
    primary = "#5b3fd8"
  ),
  
  tags$head(
    tags$style(HTML("
      body {
        margin: 0;
        background-color: #ffffff;
      }

      .top-bar {
        height: 56px;
        background-color: #5b3fd8;
        color: white;
        display: flex;
        align-items: center;
        padding-left: 70px;
        font-weight: 800;
        font-size: 20px;
        position: fixed;
        top: 0;
        left: 0;
        right: 0;
        z-index: 1001;
      }

      .side-nav {
        width: 54px;
        background-color: #ffffff;
        border-right: 1px solid #eeeeee;
        transition: width 0.25s ease;
        overflow: hidden;
        padding-top: 70px;
        position: fixed;
        left: 0;
        top: 0;
        bottom: 0;
        z-index: 1000;
      }

      .side-nav:hover {
        width: 220px;
      }

      .nav-item {
        display: flex;
        align-items: center;
        gap: 14px;
        padding: 12px 16px;
        color: #222222;
        text-decoration: none;
        font-size: 15px;
        white-space: nowrap;
        cursor: pointer;
      }

      .nav-item:hover {
        background-color: #f5f5f5;
        border-radius: 8px;
        margin: 0 8px;
      }

      .nav-item i {
        font-size: 18px;
        width: 22px;
        text-align: center;
      }

      .nav-text {
        opacity: 0;
        transition: opacity 0.2s ease;
      }

      .side-nav:hover .nav-text {
        opacity: 1;
      }

      .main-content {
        margin-left: 54px;
        padding: 95px 36px 40px 36px;
        width: calc(100% - 54px);
        min-height: 100vh;
      }

      .home-page {
        min-height: calc(100vh - 135px);
        color: #081426;
        max-width: 1080px;
        margin: 0 auto;
        text-align: left;
        display: flex;
        align-items: center;
      }

      .home-hero {
        width: 100%;
        display: grid;
        grid-template-columns: minmax(0, 1fr) 340px;
        gap: 34px;
        align-items: center;
        padding: 20px 0;
      }

      .home-eyebrow {
        color: #5b3fd8;
        font-size: 14px;
        font-weight: 900;
        text-transform: uppercase;
        letter-spacing: 0.04em;
        margin-bottom: 14px;
      }

      .home-title {
        font-weight: 900;
        font-size: clamp(38px, 5vw, 62px);
        line-height: 1.02;
        margin: 0 0 18px 0;
        max-width: 720px;
      }

      .home-subtitle {
        font-size: 19px;
        line-height: 1.6;
        color: #4b5872;
        max-width: 650px;
        margin: 0 0 24px 0;
      }

      .home-actions {
        display: flex;
        flex-wrap: wrap;
        gap: 12px;
        margin-bottom: 28px;
      }

      .home-preview {
        padding: 0;
      }

      .home-preview-kicker {
        color: #5b3fd8;
        font-size: 12px;
        font-weight: 900;
        text-transform: uppercase;
        margin-bottom: 6px;
      }

      .home-preview-title {
        color: #081426;
        font-size: 22px;
        font-weight: 900;
        line-height: 1.15;
        margin-bottom: 16px;
      }

      .preview-panel {
        padding: 0;
        margin-bottom: 12px;
      }

      .preview-panel:last-child {
        margin-bottom: 0;
      }

      .preview-label {
        color: #5d5578;
        font-size: 12px;
        font-weight: 900;
        text-transform: uppercase;
        margin-bottom: 10px;
      }

      .class-samples {
        display: grid;
        grid-template-columns: 1fr;
        gap: 10px;
      }

      .class-sample {
        display: grid;
        grid-template-columns: 58px minmax(0, 1fr);
        gap: 12px;
        align-items: center;
        padding: 4px 0;
      }

      .class-sample-img {
        width: 58px;
        height: 58px;
        object-fit: cover;
        border-radius: 7px;
      }

      .class-sample-title {
        color: #081426;
        font-size: 15px;
        font-weight: 900;
        margin-bottom: 3px;
      }

      .class-sample-note {
        color: #625b75;
        font-size: 12px;
        line-height: 1.3;
      }

      .workflow-list {
        display: grid;
        grid-template-columns: repeat(5, minmax(0, 1fr));
        gap: 10px;
        max-width: 760px;
      }

      .workflow-step {
        border-top: 3px solid #d8cff4;
        padding-top: 10px;
        min-width: 0;
      }

      .workflow-number {
        color: #5b3fd8;
        font-size: 12px;
        font-weight: 900;
        text-transform: uppercase;
        margin-bottom: 5px;
      }

      .workflow-title {
        color: #081426;
        font-size: 14px;
        font-weight: 900;
        line-height: 1.25;
        margin-bottom: 5px;
      }

      .workflow-note {
        color: #5f6980;
        font-size: 12px;
        line-height: 1.35;
      }

      .home-link-row {
        display: flex;
        flex-wrap: wrap;
        gap: 10px;
        margin-top: 18px;
      }

      .home-link-button {
        border: 0;
        background: transparent;
        color: #4b31c7;
        font-size: 13px;
        font-weight: 900;
        padding: 0;
      }

      .home-link-button:hover {
        color: #28107e;
        text-decoration: underline;
      }

      .class-dot {
        width: 10px;
        height: 10px;
        border-radius: 50%;
        display: inline-block;
        margin-right: 6px;
      }

      .class-dot.dcis {
        background: #f0bd3c;
      }

      .class-dot.invasive {
        background: #4b80ea;
      }

      .class-dot.non {
        background: #8d68df;
      }

      .start-button {
        background-color: #5b3fd8;
        border: none;
        color: white;
        font-size: 16px;
        font-weight: 800;
        padding: 12px 24px;
        border-radius: 8px;
        box-shadow: 0 8px 18px rgba(91, 63, 216, 0.24);
      }

      .start-button:hover {
        background-color: #4b31c7;
        color: white;
      }

      .home-secondary-button {
        background-color: #ffffff;
        border: 1px solid #c9bfef;
        color: #081426;
        font-size: 16px;
        font-weight: 800;
        padding: 12px 22px;
        border-radius: 8px;
      }

      .home-secondary-button:hover {
        background-color: #f2efff;
        color: #081426;
      }

      .page-title {
        font-weight: 800;
        font-size: 42px;
        margin-bottom: 14px;
        color: #081426;
      }

      .page-text {
        font-size: 20px;
        color: #666666;
      }

      .imbalance-page {
        color: #081426;
      }

      .imbalance-title {
        font-weight: 800;
        font-size: 42px;
        margin-bottom: 8px;
      }

      .imbalance-subtitle {
        font-size: 19px;
        color: #4b5872;
        margin-bottom: 18px;
      }

      .quick-guide {
        border: 1px solid #dde8f3;
        border-radius: 8px;
        background: #f7fbff;
        padding: 16px 18px;
        margin-bottom: 22px;
        color: #24324b;
        font-size: 15px;
        line-height: 1.55;
      }

      .quick-guide strong {
        color: #081426;
      }

      .imbalance-grid {
        display: grid;
        grid-template-columns: 320px minmax(620px, 1fr);
        gap: 22px;
        align-items: start;
      }

      .imbalance-left {
        display: flex;
        flex-direction: column;
        gap: 22px;
      }

      .imbalance-card {
        border: 1px solid #e2e7ef;
        border-radius: 8px;
        background: #ffffff;
        padding: 26px 24px;
      }

      .imbalance-card-title {
        color: #4625d1;
        font-size: 20px;
        font-weight: 800;
        margin-bottom: 16px;
      }

      .imbalance-info-box {
        background: #fbf9ff;
        border-radius: 8px;
        padding: 14px;
        color: #2f1db8;
        font-size: 16px;
        font-weight: 800;
        margin-top: 16px;
      }

      .imbalance-help-text {
        color: #4b5872;
        font-size: 14px;
        line-height: 1.55;
        margin-top: 12px;
      }

      .imbalance-note-box {
        background: #f4f9ff;
        border-radius: 8px;
        padding: 18px;
        color: #1a2340;
        font-size: 15px;
        line-height: 1.7;
        margin-top: 22px;
      }

      .plot-title {
        font-size: 26px;
        font-weight: 800;
        margin-bottom: 4px;
      }

      .plot-subtitle {
        font-size: 16px;
        color: #4b5872;
        margin-bottom: 18px;
      }

      .chart-note {
        margin-top: 12px;
        font-size: 15px;
        color: #4b5872;
      }

      .scenario-info-text {
        font-size: 17px;
        line-height: 1.7;
        color: #081426;
      }
      
      
    
      .performance-page {
        color: #081426;
      }

      .performance-title {
        font-weight: 800;
        font-size: 42px;
        margin-bottom: 8px;
      }

      .performance-subtitle {
        font-size: 19px;
        color: #4b5872;
        margin-bottom: 30px;
      }

      .performance-grid {
        display: grid;
        grid-template-columns: 320px minmax(650px, 1fr);
        gap: 22px;
        align-items: start;
      }

      .performance-card {
        border: 1px solid #e2e7ef;
        border-radius: 8px;
        background: #ffffff;
        padding: 26px 24px;
      }

      .performance-card-title {
        color: #4625d1;
        font-size: 20px;
        font-weight: 800;
        margin-bottom: 18px;
      }

      .control-block {
        margin-bottom: 28px;
      }

      .control-label {
        font-size: 16px;
        font-weight: 800;
        color: #081426;
        margin-bottom: 10px;
      }

      .performance-note {
        margin-top: 14px;
        font-size: 15px;
        color: #4b5872;
      }

      .metric-summary {
        border: 1px solid #dfe7f2;
        border-radius: 8px;
        background: #f8fbff;
        padding: 16px 18px;
        margin-bottom: 16px;
      }

      .metric-summary-label {
        color: #647087;
        font-size: 13px;
        font-weight: 800;
        text-transform: uppercase;
        margin-bottom: 4px;
      }

      .metric-summary-value {
        color: #35149a;
        font-size: 34px;
        font-weight: 900;
        line-height: 1.05;
      }

      .metric-summary-note {
        color: #4b5872;
        font-size: 14px;
        margin-top: 6px;
      }

      .case-page {
        color: #081426;
        width: 100%;
        max-width: 1180px;
        margin: 0 auto;
        overflow-x: hidden;
      }

      .case-title {
        font-weight: 800;
        font-size: 26px;
        margin-bottom: 8px;
        color: #35149a;
        text-align: center;
      }

      .case-subtitle {
        font-size: 19px;
        color: #4b5872;
        margin-bottom: 28px;
      }

      .case-workflow,
      .case-results-layout {
        display: grid;
        grid-template-columns: minmax(260px, 0.9fr) minmax(0, 1.3fr);
        gap: 20px;
        align-items: start;
      }

      .case-results-layout {
        grid-template-columns: minmax(0, 1fr) minmax(240px, 300px);
      }

      .case-card,
      .model-results-card,
      .side-note {
        border: 1px solid #dfe4ee;
        border-radius: 8px;
        background: #ffffff;
        box-shadow: 0 8px 26px rgba(20, 31, 55, 0.08);
        min-width: 0;
        overflow: hidden;
      }

      .case-card-inner,
      .model-results-card,
      .side-note {
        padding: 22px;
      }

      .case-step-title {
        color: #371c96;
        font-size: 21px;
        font-weight: 800;
        margin-bottom: 14px;
        overflow-wrap: anywhere;
      }

      .case-settings-note {
        color: #4b5872;
        font-size: 14px;
        line-height: 1.5;
        margin-bottom: 18px;
      }

      .upload-drop,
      .empty-library,
      .case-meta,
      .prediction-box {
        border: 1px solid #e8edf5;
        border-radius: 8px;
        background: #fbfcff;
        padding: 18px;
      }

      .upload-drop {
        border: 2px dashed #c9c1ea;
        background: #fdfcff;
        text-align: center;
        padding: 26px 18px;
      }

      .upload-drop i {
        color: #8e86bb;
        font-size: 26px;
      }

      .case-primary-button,
      .case-primary-button:hover,
      .case-primary-button:focus,
      .case-link-button {
        background: linear-gradient(180deg, #6a35c7 0%, #4d249f 100%);
        border: 0;
        color: #ffffff !important;
        font-weight: 800;
        border-radius: 6px;
        padding: 10px 14px;
      }

      .case-primary-button {
        width: 100%;
      }

      .case-table {
        width: 100%;
        border-collapse: collapse;
        font-size: 14px;
        table-layout: fixed;
      }

      .case-table th,
      .case-table td {
        border-top: 1px solid #e8edf5;
        padding: 10px 8px;
        vertical-align: middle;
        overflow-wrap: anywhere;
      }

      .case-table th {
        font-weight: 800;
        background: #f8f9fc;
        color: #111827;
      }

      .thumb-img {
        width: 70px;
        height: 52px;
        object-fit: cover;
        border-radius: 4px;
      }

      .selected-image {
        width: 100%;
        aspect-ratio: 4 / 3;
        max-height: 280px;
        object-fit: cover;
        border-radius: 6px;
        margin-bottom: 12px;
      }

      .case-settings {
        border-left: 1px solid #e8edf5;
        padding: 22px;
      }

      .explorer-grid {
        display: grid;
        grid-template-columns: minmax(260px, 0.9fr) minmax(0, 1.1fr);
        min-width: 0;
      }

      .notice-box {
        border: 1px solid #c9def8;
        border-radius: 8px;
        background: #eef7ff;
        color: #15395f;
        padding: 12px 14px;
        font-size: 14px;
        margin: 14px 0;
      }

      .model-grid {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
        gap: 14px;
        min-width: 0;
      }

      .model-card {
        border: 1px solid #dde4ef;
        border-radius: 8px;
        overflow: hidden;
        min-width: 0;
      }

      .model-card.green {
        border-color: #bfe7cf;
        background: #f3fcf6;
      }

      .model-card.orange {
        border-color: #f2d99d;
        background: #fffaf0;
      }

      .model-card.blue {
        border-color: #bad8fb;
        background: #f3f9ff;
      }

      .model-card-head {
        padding: 16px 18px;
        background: #f5f7fb;
        font-weight: 800;
        overflow-wrap: anywhere;
      }

      .model-card.green .model-card-head {
        background: #eaf8ef;
        color: #118047;
      }

      .model-card.orange .model-card-head {
        background: #fff3cf;
        color: #b15b00;
      }

      .model-card.blue .model-card-head {
        background: #e8f3ff;
        color: #075ec7;
      }

      .model-body {
        display: grid;
        grid-template-columns: 1fr;
        gap: 12px;
        padding: 16px;
        align-items: stretch;
        min-width: 0;
      }

      .prediction-label {
        color: #647087;
        font-size: 13px;
        margin-bottom: 6px;
      }

      .prediction-value {
        font-size: clamp(18px, 2.1vw, 24px);
        font-weight: 900;
        color: #4625d1;
        overflow-wrap: normal;
        word-break: keep-all;
      }

      .model-card.green .prediction-value {
        color: #12964d;
      }

      .model-card.orange .prediction-value {
        color: #e15414;
      }

      .model-card.blue .prediction-value {
        color: #0965d6;
      }

      .gradcam-img {
        width: 100%;
        aspect-ratio: 4 / 3;
        object-fit: contain;
        background: #ffffff;
        border-radius: 6px;
      }

      .case-card-inner .shiny-input-container,
      .case-settings .shiny-input-container,
      .upload-drop .shiny-input-container {
        width: 100%;
        max-width: 100%;
      }

      .case-card-inner,
      .case-settings,
      .model-results-card,
      .side-note {
        min-width: 0;
      }

      @media (max-width: 1100px) {
        .performance-grid {
          grid-template-columns: 1fr;
        }

        .case-workflow,
        .case-results-layout,
        .explorer-grid,
        .model-grid {
          grid-template-columns: 1fr;
        }

        .case-settings {
          border-left: 0;
          border-top: 1px solid #e8edf5;
        }
      }

      @media (max-width: 700px) {
        .case-title {
          font-size: 32px;
        }

        .case-subtitle {
          font-size: 16px;
        }

        .case-card-inner,
        .case-settings,
        .model-results-card,
        .side-note {
          padding: 16px;
        }

        .case-table {
          display: block;
          overflow-x: auto;
          white-space: nowrap;
          table-layout: auto;
        }

        .model-body {
          grid-template-columns: 1fr;
        }
      }

      
      @media (max-width: 1100px) {
        .imbalance-grid {
          grid-template-columns: 1fr;
        }
      }

      @media (max-width: 900px) {
        .top-bar {
          font-size: 16px;
          padding-left: 66px;
        }

        .main-content {
          padding: 88px 24px 32px 24px;
        }

        .home-title {
          font-size: 40px;
        }

        .home-subtitle {
          font-size: 18px;
        }

        .home-hero {
          grid-template-columns: 1fr;
          padding: 20px 0;
        }

        .workflow-list {
          grid-template-columns: repeat(2, minmax(0, 1fr));
        }
      }

      @media (max-width: 560px) {
        .workflow-list {
          grid-template-columns: 1fr;
        }
      }
    "))
  ),
  
  div(
    class = "top-bar",
    "Class Imbalance in Breast Tissue Image Classification"
  ),
  
  div(
    class = "side-nav",
    
    actionLink(
      inputId = "go_home",
      label = tagList(icon("house"), span(class = "nav-text", "Home")),
      class = "nav-item"
    ),
    
    actionLink(
      inputId = "go_model",
      label = tagList(icon("chart-column"), span(class = "nav-text", "Imbalance")),
      class = "nav-item"
    ),
    
    actionLink(
      inputId = "go_prediction",
      label = tagList(icon("chart-line"), span(class = "nav-text", "Performance")),
      class = "nav-item"
    ),
    
    actionLink(
      inputId = "go_cases",
      label = tagList(icon("images"), span(class = "nav-text", "Case Library")),
      class = "nav-item"
    ),
    
    actionLink(
      inputId = "go_case_settings",
      label = tagList(icon("sliders"), span(class = "nav-text", "Case Settings")),
      class = "nav-item"
    ),
    
    actionLink(
      inputId = "go_case_results",
      label = tagList(icon("square-poll-vertical"), span(class = "nav-text", "Case Results")),
      class = "nav-item"
    )
  ),
  
  div(
    class = "main-content",
    
    navset_hidden(
      id = "pages",
      
      nav_panel(
        title = "home",
        value = "home",
        
        div(
          class = "home-page",

          div(
            class = "home-hero",

            div(
              class = "home-hero-copy",

              h1(class = "home-title", "Welcome to Imbalance Explorer"),

              p(
                class = "home-subtitle",
                "Classify DCIS, invasive, and non-cancerous tissue images, construct imbalanced datasets, apply handling strategies, compare performance, and inspect predictions."
              ),

              div(
                class = "home-actions",
                actionButton(
                  inputId = "start",
                  label = tagList(icon("arrow-right"), "Start analysis"),
                  class = "start-button"
                ),
                tags$button(
                  type = "button",
                  class = "home-secondary-button",
                  onclick = "Shiny.setInputValue('go_cases', Math.random(), {priority: 'event'})",
                  tagList(icon("images"), "Open cases")
                )
              ),

              div(
                class = "workflow-list",
                div(
                  class = "workflow-step",
                  div(class = "workflow-number", "Step 1"),
                  div(class = "workflow-title", "Classify images"),
                  div(class = "workflow-note", "Use the three tissue classes as the prediction target.")
                ),
                div(
                  class = "workflow-step",
                  div(class = "workflow-number", "Step 2"),
                  div(class = "workflow-title", "Build imbalance"),
                  div(class = "workflow-note", "Select balanced or non-cancerous majority settings.")
                ),
                div(
                  class = "workflow-step",
                  div(class = "workflow-number", "Step 3"),
                  div(class = "workflow-title", "Choose strategy"),
                  div(class = "workflow-note", "Test no handling, sampling, weights, and focal loss.")
                ),
                div(
                  class = "workflow-step",
                  div(class = "workflow-number", "Step 4"),
                  div(class = "workflow-title", "Compare performance"),
                  div(class = "workflow-note", "Review Macro-F1, recall, precision, and PR-AUC.")
                ),
                div(
                  class = "workflow-step",
                  div(class = "workflow-number", "Step 5"),
                  div(class = "workflow-title", "Check prediction"),
                  div(class = "workflow-note", "Run a case and inspect the focus map explanation.")
                )
              ),

              div(
                class = "home-link-row",
                tags$button(
                  type = "button",
                  class = "home-link-button",
                  onclick = "Shiny.setInputValue('go_model', Math.random(), {priority: 'event'})",
                  "Imbalance setup"
                ),
                tags$button(
                  type = "button",
                  class = "home-link-button",
                  onclick = "Shiny.setInputValue('go_prediction', Math.random(), {priority: 'event'})",
                  "Performance"
                ),
                tags$button(
                  type = "button",
                  class = "home-link-button",
                  onclick = "Shiny.setInputValue('go_cases', Math.random(), {priority: 'event'})",
                  "Prediction cases"
                )
              )

            ),

            div(
              class = "home-preview",
              div(class = "home-preview-kicker", "Input classes"),
              div(class = "home-preview-title", "Three tissue image groups"),
              
              div(
                class = "preview-panel",
                div(class = "preview-label", "Classification targets"),
                div(
                  class = "class-samples",
                  div(
                    class = "class-sample",
                    img(src = "class_dcis.png", class = "class-sample-img"),
                    div(
                      div(class = "class-sample-title", tagList(span(class = "class-dot dcis"), "DCIS")),
                      div(class = "class-sample-note", "Ductal carcinoma in situ patch")
                    )
                  ),
                  div(
                    class = "class-sample",
                    img(src = "class_invasive.png", class = "class-sample-img"),
                    div(
                      div(class = "class-sample-title", tagList(span(class = "class-dot invasive"), "Invasive")),
                      div(class = "class-sample-note", "Invasive carcinoma patch")
                    )
                  ),
                  div(
                    class = "class-sample",
                    img(src = "class_non_cancerous.png", class = "class-sample-img"),
                    div(
                      div(class = "class-sample-title", tagList(span(class = "class-dot non"), "Non-cancerous")),
                      div(class = "class-sample-note", "Non-cancerous tissue patch")
                    )
                  )
                )
              ),

            )
          )
        )
      ),
      
      nav_panel(
        title = "Class Imbalance Explorer",
        value = "model",
        
        div(
          class = "imbalance-page",
          
          h1(class = "imbalance-title", "Class Imbalance Explorer"),
          
          p(
            class = "imbalance-subtitle",
            "Choose a class balance scenario and compare the three class sizes."
          ),
          
          div(
            class = "imbalance-grid",
            
            div(
              class = "imbalance-left",
              
              div(
                class = "imbalance-card",
                
                div(
                  class = "imbalance-card-title",
                  "Scenario"
                ),
                
                selectInput(
                  inputId = "scenario",
                  label = NULL,
                  choices = scenario_label_map,
                  selected = "Balanced Baseline"
                ),
                
                div(class = "imbalance-help-text", "Select one option to update the chart and notes.")
              ),
              
              div(
                class = "imbalance-card",
                
                div(
                  class = "imbalance-card-title",
                  "Analysis Notes"
                ),
                
                div(
                  class = "scenario-info-text",
                  uiOutput("scenario_info")
                )
              )
            ),
            
            div(
              class = "imbalance-card",
              
              h2(class = "plot-title", "Class Distribution"),
              
              p(
                class = "plot-subtitle",
                "Patch counts for each class in the selected scenario."
              ),
              
              plotOutput(
                outputId = "imbalance_plot",
                height = "500px"
              )
            )
          )
        )
      ),
      
      nav_panel(
        title = "Performance Evaluation",
        value = "prediction",
        
        div(
          class = "performance-page",
          
          h1(class = "performance-title", "Performance Evaluation"),
          
          p(
            class = "performance-subtitle",
            "Select a model, imbalance scenario, handling strategy, and metric."
          ),
          
          div(
            class = "performance-grid",
            
            div(
              class = "performance-card",
              
              div(
                class = "control-block",
                div(class = "control-label", "Model Architecture"),
                selectInput(
                  inputId = "performance_model_type",
                  label = NULL,
                  choices = c(
                    "ResNet18",
                    "ResNet18 + ABN"
                  ),
                  selected = "ResNet18"
                )
              ),
              
              div(
                class = "control-block",
                div(class = "control-label", "Metric"),
                selectInput(
                  inputId = "performance_metric",
                  label = NULL,
                  choices = c(
                    "Macro-F1",
                    "Recall",
                    "Precision",
                    "PR-AUC"
                  ),
                  selected = "Macro-F1"
                )
              ),
              
              div(
                class = "control-block",
                div(class = "control-label", "Imbalance Scenario"),
                selectInput(
                  inputId = "performance_scenario",
                  label = NULL,
                  choices = scenario_label_map,
                  selected = "Balanced"
                )
              ),
              
              div(
                class = "control-block",
                div(class = "control-label", "Imbalance-handling Strategy"),
                selectInput(
                  inputId = "performance_strategy",
                  label = NULL,
                  choices = c(
                    "No handling",
                    "Mean over/under sampling",
                    "Class weights",
                    "Focal loss"
                  ),
                  selected = "No handling"
                )
              )
            ),
            
            div(
              class = "performance-card",

              uiOutput("metric_summary"),
              
              plotOutput(
                outputId = "performance_plot",
                height = "540px"
              )
            )
          )
        )
      ),
      
      nav_panel(
        title = "interpretability",
        value = "interpretability",
        
        h2(class = "page-title", "Interpretability"),
        
        p(
          class = "page-text",
          "Open a saved case, choose the experimental condition, and inspect whether the highlighted regions align with plausible tissue morphology."
        )
      ),
      
      nav_panel(
        title = "Case Library",
        value = "cases",
        
        div(
          class = "case-page",
          h1(class = "case-title", "Upload Image & Case Library"),
          p(
            class = "case-subtitle",
            "Add H&E patch images to the case library. Open a case please."
          ),
          
          div(
            class = "case-workflow",
            div(
              class = "case-card",
              div(
                class = "case-card-inner",
                div(class = "case-step-title", "Upload Image"),
                div(
                  class = "upload-drop",
                  icon("cloud-arrow-up"),
                  div(style = "font-weight: 800; margin-top: 8px;", "Upload a H&E Patch Image"),
                  fileInput(
                    inputId = "case_upload",
                    label = NULL,
                    accept = c(".png", ".jpg", ".jpeg")
                  )
                ),
                actionButton(
                  inputId = "save_uploaded_case",
                  label = "Save Case",
                  class = "case-primary-button"
                )
              )
            ),
            
            div(
              class = "case-card",
              div(
                class = "case-card-inner",
                div(class = "case-step-title", "Case Library"),
                div(style = "color: #4b5872; margin-bottom: 14px;", textOutput("case_library_count")),
                uiOutput("case_library_ui")
              )
            )
          )
        )
      ),
      
      nav_panel(
        title = "Case Settings",
        value = "case_settings",
        
        div(
          class = "case-page",
          h1(class = "case-title", "Case Explorer: Select Image & Model Settings"),
          p(
            class = "case-subtitle",
            "Choose a saved image, then select the trained model configuration used for prediction. The imbalance scenario and handling strategy refer to the training setup, not to rebuilding a model from this single image."
          ),
          
          div(
            class = "case-card",
            div(
              class = "explorer-grid",
              div(
                class = "case-card-inner",
                div(class = "case-step-title", textOutput("selected_case_title")),
                uiOutput("selected_case_image"),
                div(class = "case-meta", uiOutput("selected_case_meta"))
              ),
              
              div(
                class = "case-settings",
                div(class = "case-step-title", "Model settings"),
                div(
                  class = "case-settings-note",
                  "These settings choose which pre-trained model pair to run on the selected image."
                ),
                div(
                  class = "control-block",
                  div(class = "control-label", "Training Imbalance Scenario"),
                  selectInput(
                    inputId = "case_scenario",
                    label = NULL,
                    choices = available_case_scenario_map,
                    selected = unname(available_case_scenario_map[1])
                  )
                ),
                
                div(
                  class = "control-block",
                  div(class = "control-label", "Training Strategy"),
                  selectInput(
                    inputId = "case_strategy",
                    label = NULL,
                    choices = available_case_strategy_map,
                    selected = unname(available_case_strategy_map[1])
                  )
                ),
                
                actionButton(
                  inputId = "run_case_comparison",
                  label = "Run Prediction",
                  class = "case-primary-button"
                )
              )
            )
          )
        )
      ),
      
      nav_panel(
        title = "Prediction Results",
        value = "case_results",
        
        div(
          class = "case-page",
          h1(class = "case-title", "Prediction Results from Selected Model Settings"),
          p(class = "case-subtitle", textOutput("results_subtitle")),
          
          div(
            class = "case-results-layout",
            div(
              class = "model-results-card",
              div(
                class = "model-grid",
                div(
                  class = "model-card green",
                  div(class = "model-card-head", "ResNet18"),
                  div(class = "model-body", div(class = "prediction-box", div(class = "prediction-label", "Prediction"), div(class = "prediction-value", textOutput("resnet_prediction"))), div(div(class = "prediction-label", "Focus Area"), uiOutput("gradcam_image_1")))
                ),
                div(
                  class = "model-card blue",
                  div(class = "model-card-head", "ResNet18 + ABN"),
                  div(class = "model-body", div(class = "prediction-box", div(class = "prediction-label", "Prediction"), div(class = "prediction-value", textOutput("abn_prediction"))), div(div(class = "prediction-label", "Attention / Focus Area"), uiOutput("gradcam_image_2")))
                )
              )
            ),
            
            div(
              class = "side-note",
              h4("Summary Interpretation"),
              uiOutput("prediction_summary"),
              actionButton(
                inputId = "back_to_library",
                label = tagList(icon("arrow-left"), "Back to Library"),
                class = "case-link-button"
              )
            )
          )
        )
      )
    )
  )
)
