## written with Claude ##

install.packages(c("cowplot", "patchwork", "ggplot2", "magick"))

library(cowplot)
library(patchwork)
library(ggplot2)
library(magick)

base <- "C:/Users/AgeRe/Downloads/GitHub/DDRP_pest_trends/www/reports/Comparison/Trend_Maps_5sppPresent/Climate_Trend_Maps_5sppPresent"

# Folder name -> figure label
sets <- c(
  "Cold_Stress_5sppPresent_TrendMaps_81-25"          = "Cold Stress 1981-2025",
  "Cold_Stress_5sppPresent_TrendMaps_01-25"          = "Cold Stress 2001-2025",
  "Heat_Stress_5sppPresent_TrendMaps_81-25"          = "Heat Stress 1981-2025",
  "Heat_Stress_5sppPresent_TrendMaps_01-25"          = "Heat Stress 2001-2025",
  "Climatic_Suitability_5sppPresent_TrendMaps_81-25" = "Climatic Suitability 1981-2025",
  "Climatic_Suitability_5sppPresent_TrendMaps_01-25" = "Climatic Suitability 2001-2025"
)

make_panel <- function(path) {
  lab <- gsub("_", " ", tools::file_path_sans_ext(basename(path)))
  ggdraw() +
    draw_image(path) +
    ggtitle(lab) +
    theme(plot.title = element_text(size = 9, hjust = 0.5))
}

make_grid <- function(folder, set_label, ncol = 3) {
  files <- list.files(file.path(base, folder),
                      pattern = "\\.(png|jpg|jpeg|tif|tiff)$",
                      full.names = TRUE, ignore.case = TRUE)
  stopifnot(length(files) > 0)
  wrap_plots(lapply(files, make_panel), ncol = ncol) +
    plot_annotation(title = set_label,
                    theme = theme(plot.title = element_text(size = 14, face = "bold", hjust = 0.5)))
}

# 1. Build all six, in the order of `sets`
plots <- Map(make_grid, names(sets), unname(sets))
names(plots)   # check: should print the folder names in your new order

# Save first
out_dir <- file.path(base, "Climate_Trend_Maps_5sppPresent_Comparison_Plots")
dir.create(out_dir, showWarnings = FALSE)

for (i in seq_along(plots)) {
  ggsave(file.path(out_dir, sprintf("%d_%s.png", i, gsub(" ", "_", sets[[i]]))),
         plots[[i]], width = 12, height = 8, dpi = 300, bg = "white")
}

# Then view
for (p in plots) print(p)
