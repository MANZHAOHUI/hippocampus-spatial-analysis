#!/bin/bash
#SBATCH --job-name=setup_env
#SBATCH --partition=short
#SBATCH --time=04:00:00
#SBATCH --mem=64GB
#SBATCH --cpus-per-task=16
#SBATCH --output=logs/setup_%j.out
#SBATCH --error=logs/setup_%j.err

echo "Setting up environment for Hippocampus Spatial Analysis"
echo "========================================================"

# Load modules (adjust for your HPC)
module purge
module load gcc/11.2.0
module load R/4.3.0
module load python/3.10
module load hdf5/1.12.2

# Create directories
PROJECT_DIR="${HOME}/hippocampus_spatial_analysis"
mkdir -p ${PROJECT_DIR}/{data,results,figures,logs,scripts,work,R_libs}

# Set R library path
export R_LIBS_USER="${PROJECT_DIR}/R_libs"

# Install R packages
echo "Installing R packages..."
R --vanilla << 'REOF'
.libPaths(c(Sys.getenv("R_LIBS_USER"), .libPaths()))

# Function to install packages
install_if_missing <- function(pkgs, bioc = FALSE) {
    for (pkg in pkgs) {
        if (!requireNamespace(pkg, quietly = TRUE)) {
            cat(paste("Installing:", pkg, "\n"))
            tryCatch({
                if (bioc) {
                    BiocManager::install(pkg, lib = Sys.getenv("R_LIBS_USER"), 
                                        ask = FALSE, update = FALSE)
                } else {
                    install.packages(pkg, repos = "https://cloud.r-project.org", 
                                   lib = Sys.getenv("R_LIBS_USER"))
                }
                cat(paste("Successfully installed:", pkg, "\n"))
            }, error = function(e) {
                cat(paste("Failed to install:", pkg, "\n"))
                cat(paste("Error:", e$message, "\n"))
            })
        } else {
            cat(paste("Already installed:", pkg, "\n"))
        }
    }
}

# Install BiocManager
if (!requireNamespace("BiocManager", quietly = TRUE))
    install.packages("BiocManager", repos = "https://cloud.r-project.org")

library(BiocManager)

# CRAN packages
cran_pkgs <- c("tidyverse", "Seurat", "SeuratObject", "Matrix", "data.table",
              "ggplot2", "pheatmap", "RColorBrewer", "viridis", "patchwork",
              "future", "future.apply", "NMF", "corrplot", "igraph")
install_if_missing(cran_pkgs, bioc = FALSE)

# Bioconductor packages
bioc_pkgs <- c("SingleCellExperiment", "SpatialExperiment", "scater", "scran",
              "DESeq2", "edgeR", "limma", "clusterProfiler", "org.Hs.eg.db")
install_if_missing(bioc_pkgs, bioc = TRUE)

# Check installations
installed_pkgs <- installed.packages()[, "Package"]
all_pkgs <- c(cran_pkgs, bioc_pkgs)
missing <- setdiff(all_pkgs, installed_pkgs)

if (length(missing) > 0) {
    cat("WARNING: The following packages failed to install:\n")
    print(missing)
} else {
    cat("\n========================================\n")
    cat("All packages installed successfully!\n")
    cat("========================================\n")
}

# Print session info
sessionInfo()
REOF

echo ""
echo "Environment setup complete!"
echo "R library location: ${R_LIBS_USER}"
echo ""
echo "Next steps:"
echo "1. Test the pipeline: sbatch test_pipeline.sh"
echo "2. Submit main analysis: ./submit_pipeline.sh"
