# ============================================================
# Remove YAML headers and update figure paths for all species
# ============================================================

# Takes report files and removes YAML header and adds path to figures
# for each species. This is required to easily make a full report for
# all species together. 

main_dir <- "./www/reports"

# Species to do
species_list <- c("SLF", "EAB", "ALB", "LBAM", "JPB", "STB", "ASRB", "CGN",
                  "ECW", "FCM", "JPSB", "OAB", "OWBW", "PTLM", "SLI", "SLYM",
                  "SUNP", "TABS", "Comparison")

# Loop through all species and generate content files and PDFs
for (species_code in species_list) {
  
  print(species_code)
  
  # Find folder matching species code exactly
  species_folder <- file.path(main_dir, species_code)
  
  if (!dir.exists(species_folder)) {
    warning("Folder not found: ", species_folder)
    next
  }
  
  # Find QMD file within species folder
  qmd_file <- list.files(
    path = species_folder,
    pattern = "\\.qmd$",
    full.names = TRUE
  )
  
  if (length(qmd_file) == 0) {
    warning("No QMD file found in: ", species_folder)
    next
  }
  
  if (length(qmd_file) > 1) {
    warning(
      "Multiple QMD files found in: ", species_folder,
      ". Processing the first one."
    )
  }
  
  # Use the first QMD file
  qmd_file <- qmd_file[1]
  
  # Get filename
  file_name <- basename(qmd_file)
  
  message("Processing: ", file_name)
  message("Species code: ", species_code)
  
  # ----------------------------------------------------------
  # Read QMD file
  # ----------------------------------------------------------
  
  lines <- readLines(qmd_file, warn = FALSE, encoding = "UTF-8")
  
  # ----------------------------------------------------------
  # Remove YAML header
  # ----------------------------------------------------------
  
  if (length(lines) > 0 && trimws(lines[1]) == "---") {
    
    # Find closing YAML delimiter
    closing_yaml <- which(trimws(lines[-1]) == "---")[1] + 1L
    
    if (is.na(closing_yaml)) {
      warning(
        "No closing YAML delimiter found in ",
        file_name,
        ". File skipped."
      )
      next
    }
    
    # Remove YAML header, including both delimiters
    lines <- lines[-seq_len(closing_yaml)]
  }
  
  # ----------------------------------------------------------
  # Update figure paths
  # ----------------------------------------------------------
  
  # Change:
  # include_graphics("figure1.png")
  #
  # To:
  # include_graphics("./ALB/figure1.png")
  #
  # Also supports single quotes and common image extensions.
  # Paths that already include a species directory are unchanged.
  
  figure_pattern <- paste0(
    '(include_graphics\\s*\\(\\s*["\'])',
    '(?:\\./)?',
    '(figure[0-9]+\\.(?:png|jpe?g|pdf|svg))',
    '(["\'])'
  )
  
  replacement <- paste0(
    '\\1./',
    species_code,
    '/',
    '\\2\\3'
  )
  
  lines <- gsub(
    pattern = figure_pattern,
    replacement = replacement,
    x = lines,
    perl = TRUE
  )
  
  # ----------------------------------------------------------
  # Update PDF download link
  # ----------------------------------------------------------
  
  # Change:
  # [Download JPB report as PDF](JPB.pdf)
  #
  # To:
  # [Download JPB report as PDF](./JPB/JPB.pdf)
  
  pdf_link_pattern <- paste0(
    "\\]\\(",
    species_code,
    "\\.pdf\\)"
  )
  
  pdf_link_replacement <- paste0(
    "](",
    "./",
    species_code,
    "/",
    species_code,
    ".pdf)"
  )
  
  lines <- gsub(
    pattern = pdf_link_pattern,
    replacement = pdf_link_replacement,
    x = lines,
    perl = TRUE
  )
  
  # ----------------------------------------------------------
  # Save modified QMD file
  # ----------------------------------------------------------
  
  new_file_name <- paste0(species_code, "_content.qmd")
  output_file <- file.path(main_dir, new_file_name)
  
  writeLines(
    lines,
    con = output_file,
    useBytes = TRUE
  )
  
  message("Saved QMD: ", output_file)
  
  # ----------------------------------------------------------
  # Render original QMD file as PDF
  # ----------------------------------------------------------
  
  pdf_file_name <- paste0(species_code, ".pdf")
  
  tryCatch({
    
    quarto_path <- quarto::quarto_path()
    
    system2(
      command = quarto_path,
      args = c(
        "render",
        shQuote(normalizePath(qmd_file[1])),
        "--to", "pdf"
      ),
      stdout = "",
      stderr = ""
    )
    
    message(
      "Saved PDF: ",
      file.path(species_folder, pdf_file_name)
    )
    
  }, error = function(e) {
    
    warning(
      "PDF rendering failed for ", species_code, ": ",
      conditionMessage(e)
    )
    
  })
  
  message("----------------------------------------")
}

message("Processing complete.")