
# ============================================================
# Remove YAML headers and generate PDFs from original QMD files
# ============================================================

library(quarto)

# Species codes
species_list <- c(
  "SLF", "EAB", "ALB", "LBAM", "JPB", "STB",
  "ASRB", "CGN", "ECW", "FCM", "JPSB", "OAB",
  "OWBW", "PTLM", "SLI", "SLYM", "SUNP", "TABS"
)

# Directory containing the original QMD files
qmd_dir <- "."

# Output directory
output_dir <- "./www/reports"

# Create output directory if necessary
if (!dir.exists(output_dir)) {
  dir.create(output_dir, recursive = TRUE)
}

# Locate original QMD files
for (species in species_list) {
  
  message("\nProcessing: ", species)
  
  qmd_file <- file.path(qmd_dir, paste0(species, ".qmd"))
  
  # Check that original QMD exists
  if (!file.exists(qmd_file)) {
    warning("QMD file not found: ", qmd_file)
    next
  }
  
  # Read original QMD
  qmd_content <- readLines(qmd_file, warn = FALSE)
  
  # ----------------------------------------------------------
  # 1. Remove YAML header
  # ----------------------------------------------------------
  
  if (length(qmd_content) > 0 &&
      trimws(qmd_content[1]) == "---") {
    
    yaml_end <- which(
      trimws(qmd_content[-1]) %in% c("---", "...")
    )[1] + 1
    
    if (!is.na(yaml_end)) {
      qmd_content <- qmd_content[-seq_len(yaml_end)]
    }
  }
  
  # ----------------------------------------------------------
  # 2. Update figure paths
  # ----------------------------------------------------------
  
  # Add species folder to relative figure paths
  # Example:
  # figures/plot.png -> SLF/figures/plot.png
  
  qmd_content <- gsub(
    '(include_graphics\\(["\'])(?![A-Z]+/)([^"\']+)',
    paste0("\\1", species, "/\\2"),
    qmd_content,
    perl = TRUE
  )
  
  # ----------------------------------------------------------
  # 3. Write new content QMD
  # ----------------------------------------------------------
  
  output_file <- file.path(
    output_dir,
    paste0(species, "_content.qmd")
  )
  
  writeLines(qmd_content, output_file)
  
  message("Created: ", output_file)
  
  # ----------------------------------------------------------
  # 4. Render PDF
  # ----------------------------------------------------------
  
  pdf_file <- file.path(
    output_dir,
    paste0(species, "_content.pdf")
  )
  
  # Render from the output directory so relative figure paths
  # resolve correctly.
  
  old_wd <- getwd()
  setwd(output_dir)
  
  render_result <- tryCatch({
    
    result <- system2(
      quarto::quarto_path(),
      args = c(
        "render",
        shQuote(basename(output_file)),
        "--to",
        "pdf",
        "--output",
        shQuote(basename(pdf_file))
      ),
      stdout = TRUE,
      stderr = TRUE
    )
    
    status <- attr(result, "status")
    
    if (is.null(status)) status <- 0
    
    if (status != 0) {
      stop(paste(result, collapse = "\n"))
    }
    
    result
    
  }, error = function(e) {
    
    warning(
      "PDF rendering failed for ", species, ": ",
      conditionMessage(e)
    )
    
    NULL
    
  }, finally = {
    
    setwd(old_wd)
    
  })
  
  if (!is.null(render_result) && file.exists(pdf_file)) {
    message("PDF created: ", pdf_file)
  }
  
}

message("\nProcessing complete.")
