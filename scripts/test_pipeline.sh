#!/bin/bash
#SBATCH --job-name=test_hippo
#SBATCH --partition=short
#SBATCH --time=01:00:00
#SBATCH --mem=32GB
#SBATCH --cpus-per-task=4
#SBATCH --output=logs/test_%j.out
#SBATCH --error=logs/test_%j.err

echo "=========================================="
echo "Running pipeline test with reduced dataset"
echo "=========================================="
echo "Date: $(date)"
echo ""

# Load modules
module purge
module load R/4.3.0

# Set paths
PROJECT_DIR="${HOME}/hippocampus_spatial_analysis"
export R_LIBS_USER="${PROJECT_DIR}/R_libs"
export PROJECT_DIR

# Create necessary directories
mkdir -p ${PROJECT_DIR}/results
mkdir -p ${PROJECT_DIR}/figures

# Run minimal test
R --vanilla << 'RTEST'
.libPaths(c(Sys.getenv("R_LIBS_USER"), .libPaths()))

cat("========================================\n")
cat("Testing R Environment\n")
cat("========================================\n\n")

# Check required packages
required_packages <- c("Seurat", "Matrix", "ggplot2", "tidyverse")
missing_packages <- c()

for (pkg in required_packages) {
    if (!requireNamespace(pkg, quietly = TRUE)) {
        cat(paste("✗ Missing:", pkg, "\n"))
        missing_packages <- c(missing_packages, pkg)
    } else {
        cat(paste("✓ Found:", pkg, "\n"))
    }
}

if (length(missing_packages) > 0) {
    cat("\nERROR: Missing required packages!\n")
    cat("Please run: sbatch setup_environment.sh\n")
    quit(status = 1)
}

cat("\nAll required packages found!\n\n")

# Load essential packages
suppressPackageStartupMessages({
    library(Seurat)
    library(Matrix)
    library(ggplot2)
})

cat("========================================\n")
cat("Creating Test Dataset\n")
cat("========================================\n\n")

# Create minimal test data
set.seed(123)
n_genes <- 1000
n_cells <- 500

cat(paste("Genes:", n_genes, "\n"))
cat(paste("Cells:", n_cells, "\n\n"))

counts <- matrix(
    rpois(n_genes * n_cells, lambda = 0.5),
    nrow = n_genes,
    ncol = n_cells
)
rownames(counts) <- paste0("Gene_", 1:n_genes)
colnames(counts) <- paste0("Cell_", 1:n_cells)

cat("Running Seurat workflow...\n")

# Quick Seurat workflow
obj <- CreateSeuratObject(counts = counts, min.cells = 3, min.features = 100)
cat("  ✓ Created Seurat object\n")

obj <- NormalizeData(obj, verbose = FALSE)
cat("  ✓ Normalized data\n")

obj <- FindVariableFeatures(obj, nfeatures = 500, verbose = FALSE)
cat("  ✓ Found variable features\n")

obj <- ScaleData(obj, verbose = FALSE)
cat("  ✓ Scaled data\n")

obj <- RunPCA(obj, npcs = 10, verbose = FALSE)
cat("  ✓ Ran PCA\n")

obj <- FindNeighbors(obj, dims = 1:10, verbose = FALSE)
cat("  ✓ Found neighbors\n")

obj <- FindClusters(obj, resolution = 0.5, verbose = FALSE)
cat("  ✓ Found clusters\n")

obj <- RunUMAP(obj, dims = 1:10, verbose = FALSE)
cat("  ✓ Ran UMAP\n\n")

# Save test results
result_file <- file.path(Sys.getenv("PROJECT_DIR"), "results", "test_output.rds")
saveRDS(obj, result_file)

cat("========================================\n")
cat("Test Results\n")
cat("========================================\n\n")
cat(paste("Cells:", ncol(obj), "\n"))
cat(paste("Genes:", nrow(obj), "\n"))
cat(paste("Clusters:", length(unique(obj$seurat_clusters)), "\n"))
cat(paste("PCs computed:", ncol(obj@reductions$pca), "\n"))
cat(paste("\nResults saved to:", result_file, "\n"))

# Generate test plot
pdf(file.path(Sys.getenv("PROJECT_DIR"), "figures", "test_umap.pdf"), 
    width = 8, height = 6)
print(DimPlot(obj, reduction = "umap", label = TRUE))
dev.off()

cat("\n✓ Test plot saved to: figures/test_umap.pdf\n")

cat("\n========================================\n")
cat("TEST COMPLETED SUCCESSFULLY!\n")
cat("========================================\n\n")

cat("Next steps:\n")
cat("1. Review test results: readRDS('results/test_output.rds')\n")
cat("2. Submit main analysis: ./submit_pipeline.sh\n\n")

RTEST

echo ""
echo "=========================================="
echo "Test complete!"
echo "Date: $(date)"
echo "=========================================="
echo ""
echo "Check results:"
echo "  - Results: ${PROJECT_DIR}/results/test_output.rds"
echo "  - Figure: ${PROJECT_DIR}/figures/test_umap.pdf"
echo ""
echo "If test passed, you can now run the full pipeline:"
echo "  cd ${PROJECT_DIR}/scripts"
echo "  ./submit_pipeline.sh"
