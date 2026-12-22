## written with Claude ##

#install.packages(c("cowplot", "patchwork", "ggplot2", "magick"))

library(cowplot)
library(patchwork)
library(ggplot2)
library(magick)

img_dir <- "C:/Users/AgeRe/Downloads/GitHub/DDRP_pest_trends/www/reports/Comparison/Trend_Maps_18spp_Aggregated"

# Images in numeric order
files <- list.files(img_dir, pattern = "\\.png$", full.names = TRUE, ignore.case = TRUE)
files <- files[order(as.numeric(gsub("\\D", "", basename(files))))]
basename(files)   # check: figure1.png ... figure8.png in order

# One panel: image labeled with just its number
make_panel <- function(path) {
  ggdraw() + draw_image(path)
}

panels <- lapply(files, make_panel)

# All eight together: 2 columns x 4 rows (use ncol = 4 for 4 x 2)
grid_all <- wrap_plots(panels, ncol = 2) &
  theme(plot.margin = margin(4, 4, 4, 4))
grid_all

#Save the plot
ggsave(file.path(img_dir, "Trend_Maps_18spp_Aggregated_Comparison_Plot.png"), grid_all,
       width = 12, height = 14, dpi = 300, bg = "white")

# Then view
for (p in plots) print(p)

