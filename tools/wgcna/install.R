# Why Study — install WGCNA and everything it needs.
# Inside R or RStudio you can also run:
#   source("https://raw.githubusercontent.com/thekcverse/why-study/main/tools/wgcna/install.R")
options(repos = c(CRAN = "https://cloud.r-project.org"), Ncpus = max(1L, parallel::detectCores() - 1L))

# Use a personal library if the system one is not writable (no admin rights needed).
lib <- .libPaths()[1]
if (file.access(lib, 2) != 0) {
  lib <- Sys.getenv("R_LIBS_USER")
  dir.create(lib, recursive = TRUE, showWarnings = FALSE)
  .libPaths(c(lib, .libPaths()))
}

message("\n==> Installing BiocManager")
if (!requireNamespace("BiocManager", quietly = TRUE)) install.packages("BiocManager", lib = lib)

message("\n==> Installing WGCNA and its Bioconductor helpers")
BiocManager::install(c("WGCNA", "GO.db", "impute", "preprocessCore"),
                     ask = FALSE, update = FALSE, lib = lib)

suppressPackageStartupMessages(ok <- requireNamespace("WGCNA", quietly = TRUE))
if (!ok) stop("WGCNA did not install. Scroll up for the first red error and ask in the YouTube comments.")
message("\n==> Done! WGCNA ", as.character(packageVersion("WGCNA")), " is installed.")
message("    Start with:  library(WGCNA)")
message("    Guide and free data: https://thekcverse.github.io/why-study/#wgcna\n")
