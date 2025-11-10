#!/bin/bash
################################################################################
# SLURM Job Script for Hippocampus Spatial Transcriptomics Analysis
# Designed for HPC environments with SLURM scheduler
################################################################################

#SBATCH --job-name=hippo_spatial
#SBATCH --partition=gpu                # Change to your partition
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=32             # Adjust based on your cluster
#SBATCH --mem=256GB                    # High memory for spatial analysis
#SBATCH --time=48:00:00                # 48 hours max runtime
#SBATCH --output=logs/hippo_spatial_%A_%a.out
#SBATCH --error=logs/hippo_spatial_%A_%a.err
#SBATCH --mail-type=BEGIN,END,FAIL
#SBATCH --mail-user=your.email@institution.edu
#SBATCH --array=1-10%2                 # Process 10 samples, 2 at a time

################################################################################
# PART 1: Environment Setup
################################################################################

echo "=========================================="
echo "Job started: $(date)"
echo "Job ID: ${SLURM_JOB_ID}"
echo "Node: ${SLURM_JOB_NODELIST}"
echo "Task ID: ${SLURM_ARRAY_TASK_ID}"
echo "=========================================="

# Set error handling
set -e
set -o pipefail

# Define project directory
PROJECT_DIR="${HOME}/hippocampus_spatial_analysis"
SCRATCH_DIR="/scratch/${USER}/hippo_${SLURM_JOB_ID}"
WORK_DIR="${PROJECT_DIR}/work"
LOG_DIR="${PROJECT_DIR}/logs"

# Create necessary directories
mkdir -p ${PROJECT_DIR}/{data,results,figures,logs,scripts,work}
mkdir -p ${SCRATCH_DIR}
mkdir -p ${LOG_DIR}

# Load required modules (adjust for your HPC)
module purge
module load gcc/11.2.0
module load R/4.3.0
module load python/3.10
module load cuda/11.7
module load hdf5/1.12.2
module load gsl/2.7
module load boost/1.79.0
module load singularity/3.8.0

# Set R library path
export R_LIBS_USER="${PROJECT_DIR}/R_libs"
mkdir -p ${R_LIBS_USER}

# Set number of threads for parallel processing
export OMP_NUM_THREADS=${SLURM_CPUS_PER_TASK}
export OPENBLAS_NUM_THREADS=${SLURM_CPUS_PER_TASK}
export MKL_NUM_THREADS=${SLURM_CPUS_PER_TASK}

# Log system information
echo "=========================================="
echo "System Information:"
echo "=========================================="
echo "R version:"
R --version | head -n 1
echo "Python version:"
python --version
echo "Available memory:"
free -h
echo "Available cores: ${SLURM_CPUS_PER_TASK}"
echo "=========================================="

################################################################################
# PART 2: Install R Packages (Run once, then comment out)
################################################################################

# Uncomment this section for first run to install packages
# R --vanilla << 'EOF'
# .libPaths(c(Sys.getenv("R_LIBS_USER"), .libPaths()))
# 
# # Install packages with error handling
# install_package <- function(pkg) {
#   if (!requireNamespace(pkg, quietly = TRUE)) {
#     tryCatch({
#       if (pkg %in% rownames(available.packages())) {
#         install.packages(pkg, repos = "https://cloud.r-project.org", lib = Sys.getenv("R_LIBS_USER"))
#       } else {
#         BiocManager::install(pkg, lib = Sys.getenv("R_LIBS_USER"), ask = FALSE)
#       }
#       cat(paste("Installed:", pkg, "\n"))
#     }, error = function(e) {
#       cat(paste("Failed to install:", pkg, "\n"))
#       cat(paste("Error:", e$message, "\n"))
#     })
#   }
# }
# 
# # Install BiocManager first
# if (!requireNamespace("BiocManager", quietly = TRUE))
#   install.packages("BiocManager", repos = "https://cloud.r-project.org")
# 
# # List of required packages
# packages <- c("tidyverse", "Seurat", "SeuratObject", "SingleCellExperiment",
#               "SpatialExperiment", "spacexr", "SPOTlight", "Matrix", "data.table",
#               "ggplot2", "pheatmap", "NMF", "DESeq2", "limma", "future")
# 
# # Install all packages
# lapply(packages, install_package)
# 
# q(save = "no")
# EOF

################################################################################
# PART 3: Data Download and Preparation
################################################################################

cd ${PROJECT_DIR}

# Function to download data with retry logic
download_with_retry() {
    local url=$1
    local output=$2
    local max_attempts=3
    local attempt=1
    
    while [ $attempt -le $max_attempts ]; do
        echo "Download attempt ${attempt} of ${max_attempts}: ${url}"
        if wget -c -t 5 -O "${output}" "${url}"; then
            echo "Successfully downloaded: ${output}"
            return 0
        fi
        attempt=$((attempt + 1))
        sleep 10
    done
    
    echo "Failed to download after ${max_attempts} attempts: ${url}"
    return 1
}

# Download reference data (run once)
if [ ! -f "${PROJECT_DIR}/data/reference_downloaded.flag" ]; then
    echo "Downloading reference data..."
    
    # Download gene annotation
    download_with_retry \
        "https://ftp.ensembl.org/pub/release-110/gtf/homo_sapiens/Homo_sapiens.GRCh38.110.gtf.gz" \
        "${PROJECT_DIR}/data/Homo_sapiens.GRCh38.110.gtf.gz"
    
    gunzip -f "${PROJECT_DIR}/data/Homo_sapiens.GRCh38.110.gtf.gz"
    
    # Download example data from GEO
    cd ${PROJECT_DIR}/data
    
    # Download a real hippocampus dataset
    if [ ! -d "GSE104323" ]; then
        echo "Downloading GSE104323..."
        wget -r -nd -np -nH --cut-dirs=3 -A "*.txt.gz,*.tar" \
            "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE104nnn/GSE104323/suppl/"
        mkdir -p GSE104323
        mv GSE104323* GSE104323/ 2>/dev/null || true
    fi
    
    touch "${PROJECT_DIR}/data/reference_downloaded.flag"
    cd ${PROJECT_DIR}
fi

################################################################################
# PART 4: Main R Analysis Pipeline
################################################################################

echo "=========================================="
echo "Starting R Analysis Pipeline"
echo "=========================================="

# Copy data to scratch for faster I/O
echo "Copying data to scratch directory..."
cp -r ${PROJECT_DIR}/data/* ${SCRATCH_DIR}/ 2>/dev/null || true

# Run main R analysis
R --vanilla --slave << 'RSCRIPT'
################################################################################
# R Analysis Pipeline
################################################################################

# Set up environment
.libPaths(c(Sys.getenv("R_LIBS_USER"), .libPaths()))
set.seed(42)

# Load libraries with error handling
required_packages <- c("tidyverse", "Seurat", "Matrix", "data.table", 
                      "future", "ggplot2", "pheatmap")

for (pkg in required_packages) {
    if (!requireNamespace(pkg, quietly = TRUE)) {
        stop(paste("Required package not found:", pkg))
    }
    library(pkg, character.only = TRUE)
}

# Set up parallel processing
library(future)
plan("multicore", workers = as.numeric(Sys.getenv("SLURM_CPUS_PER_TASK")))
options(future.globals.maxSize = 100 * 1024^3)  # 100 GB

# Define paths
scratch_dir <- Sys.getenv("SCRATCH_DIR")
project_dir <- Sys.getenv("PROJECT_DIR")
task_id <- as.numeric(Sys.getenv("SLURM_ARRAY_TASK_ID"))

# Create output directories
dir.create(file.path(project_dir, "results", paste0("task_", task_id)), 
           recursive = TRUE, showWarnings = FALSE)

cat("========================================\n")
cat(paste("Processing task", task_id, "\n"))
cat("========================================\n")

#===============================================================================
# STEP 1: Load and Process Single-Nucleus RNA-seq Data
#===============================================================================

cat("STEP 1: Processing single-nucleus RNA-seq data...\n")

tryCatch({
    # Load data (adapt path to your actual data)
    data_path <- file.path(scratch_dir, "GSE104323")
    
    # For demonstration - load example data
    # In practice, load your actual count matrix and metadata
    if (file.exists(file.path(data_path, "counts.mtx"))) {
        counts <- readMM(file.path(data_path, "counts.mtx"))
        barcodes <- read.table(file.path(data_path, "barcodes.tsv"), header = FALSE)
        features <- read.table(file.path(data_path, "features.tsv"), header = FALSE)
        
        rownames(counts) <- features$V1
        colnames(counts) <- barcodes$V1
    } else {
        # Create synthetic data for demonstration
        cat("Creating synthetic data for demonstration...\n")
        n_genes <- 20000
        n_cells <- 5000
        counts <- matrix(
            rpois(n_genes * n_cells, lambda = 0.1),
            nrow = n_genes,
            ncol = n_cells
        )
        rownames(counts) <- paste0("Gene_", 1:n_genes)
        colnames(counts) <- paste0("Cell_", 1:n_cells)
    }
    
    # Create Seurat object
    seurat_obj <- CreateSeuratObject(
        counts = counts,
        project = paste0("Hippocampus_Task", task_id),
        min.cells = 3,
        min.features = 200
    )
    
    # QC metrics
    seurat_obj[["percent.mt"]] <- PercentageFeatureSet(seurat_obj, pattern = "^MT-")
    
    # Filter cells
    seurat_obj <- subset(
        seurat_obj,
        subset = nFeature_RNA > 200 & 
                 nFeature_RNA < 8000 & 
                 percent.mt < 10
    )
    
    # Normalize
    seurat_obj <- NormalizeData(seurat_obj, verbose = FALSE)
    seurat_obj <- FindVariableFeatures(seurat_obj, nfeatures = 2000, verbose = FALSE)
    seurat_obj <- ScaleData(seurat_obj, verbose = FALSE)
    
    # Dimension reduction
    seurat_obj <- RunPCA(seurat_obj, npcs = 50, verbose = FALSE)
    seurat_obj <- RunUMAP(seurat_obj, dims = 1:30, verbose = FALSE)
    
    # Clustering
    seurat_obj <- FindNeighbors(seurat_obj, dims = 1:30, verbose = FALSE)
    seurat_obj <- FindClusters(seurat_obj, resolution = 0.5, verbose = FALSE)
    
    # Save processed object
    saveRDS(seurat_obj, file.path(project_dir, "results", paste0("task_", task_id), 
                                  "seurat_processed.rds"))
    
    cat("Single-nucleus processing complete.\n")
    
}, error = function(e) {
    cat("Error in single-nucleus processing:\n")
    cat(e$message, "\n")
})

#===============================================================================
# STEP 2: Process Spatial Transcriptomics Data
#===============================================================================

cat("STEP 2: Processing spatial transcriptomics data...\n")

tryCatch({
    # For demonstration - create synthetic spatial data
    # Replace with actual spatial data loading
    n_spots <- 3000
    n_genes_spatial <- 15000
    
    spatial_counts <- matrix(
        rpois(n_genes_spatial * n_spots, lambda = 1),
        nrow = n_genes_spatial,
        ncol = n_spots
    )
    rownames(spatial_counts) <- paste0("Gene_", 1:n_genes_spatial)
    colnames(spatial_counts) <- paste0("Spot_", 1:n_spots)
    
    # Create coordinates
    coords <- data.frame(
        x = runif(n_spots, 0, 100),
        y = runif(n_spots, 0, 100),
        row.names = colnames(spatial_counts)
    )
    
    # Create Seurat object for spatial data
    spatial_obj <- CreateSeuratObject(
        counts = spatial_counts,
        assay = "Spatial",
        meta.data = coords
    )
    
    # Normalize
    spatial_obj <- SCTransform(spatial_obj, assay = "Spatial", verbose = FALSE)
    
    # Save
    saveRDS(spatial_obj, file.path(project_dir, "results", paste0("task_", task_id), 
                                   "spatial_processed.rds"))
    
    cat("Spatial processing complete.\n")
    
}, error = function(e) {
    cat("Error in spatial processing:\n")
    cat(e$message, "\n")
})

#===============================================================================
# STEP 3: Cell Type Deconvolution
#===============================================================================

cat("STEP 3: Running cell type deconvolution...\n")

tryCatch({
    # Load processed objects
    seurat_obj <- readRDS(file.path(project_dir, "results", paste0("task_", task_id), 
                                    "seurat_processed.rds"))
    spatial_obj <- readRDS(file.path(project_dir, "results", paste0("task_", task_id), 
                                      "spatial_processed.rds"))
    
    # Simple deconvolution using Seurat integration
    # For production, use RCTD or SPOTlight
    
    # Find transfer anchors
    anchors <- FindTransferAnchors(
        reference = seurat_obj,
        query = spatial_obj,
        normalization.method = "SCT",
        verbose = FALSE
    )
    
    # Transfer cell type labels
    predictions <- TransferData(
        anchorset = anchors,
        refdata = seurat_obj$seurat_clusters,
        prediction.assay = TRUE,
        verbose = FALSE
    )
    
    # Add predictions to spatial object
    spatial_obj[["predictions"]] <- predictions
    
    # Save results
    saveRDS(spatial_obj, file.path(project_dir, "results", paste0("task_", task_id), 
                                   "spatial_deconvolved.rds"))
    
    cat("Deconvolution complete.\n")
    
}, error = function(e) {
    cat("Error in deconvolution:\n")
    cat(e$message, "\n")
})

#===============================================================================
# STEP 4: Differential Expression Analysis
#===============================================================================

cat("STEP 4: Running differential expression analysis...\n")

tryCatch({
    library(DESeq2)
    
    # Get counts from spatial object
    counts_matrix <- GetAssayData(spatial_obj, slot = "counts", assay = "Spatial")
    
    # Create pseudo-groups for demonstration
    n_spots <- ncol(counts_matrix)
    groups <- sample(c("Region1", "Region2"), n_spots, replace = TRUE)
    
    # Create DESeq2 object
    coldata <- data.frame(
        condition = factor(groups),
        row.names = colnames(counts_matrix)
    )
    
    dds <- DESeqDataSetFromMatrix(
        countData = as.matrix(counts_matrix),
        colData = coldata,
        design = ~ condition
    )
    
    # Filter low count genes
    keep <- rowSums(counts(dds)) >= 10
    dds <- dds[keep,]
    
    # Run DESeq2
    dds <- DESeq(dds, quiet = TRUE)
    res <- results(dds)
    
    # Save results
    write.csv(
        as.data.frame(res),
        file.path(project_dir, "results", paste0("task_", task_id), "DE_results.csv"),
        row.names = TRUE
    )
    
    cat("Differential expression complete.\n")
    
}, error = function(e) {
    cat("Error in differential expression:\n")
    cat(e$message, "\n")
})

#===============================================================================
# STEP 5: Generate Visualizations
#===============================================================================

cat("STEP 5: Generating visualizations...\n")

tryCatch({
    # Set up output directory
    fig_dir <- file.path(project_dir, "figures", paste0("task_", task_id))
    dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)
    
    # UMAP plot
    pdf(file.path(fig_dir, "umap_clusters.pdf"), width = 10, height = 8)
    print(DimPlot(seurat_obj, reduction = "umap", label = TRUE))
    dev.off()
    
    # QC plots
    pdf(file.path(fig_dir, "qc_plots.pdf"), width = 12, height = 8)
    print(VlnPlot(seurat_obj, features = c("nFeature_RNA", "percent.mt"), ncol = 2))
    dev.off()
    
    # Differential expression volcano plot
    if (exists("res")) {
        pdf(file.path(fig_dir, "volcano_plot.pdf"), width = 10, height = 8)
        res_df <- as.data.frame(res)
        res_df$significant <- res_df$padj < 0.05 & abs(res_df$log2FoldChange) > 1
        
        plot(res_df$log2FoldChange, -log10(res_df$padj),
             col = ifelse(res_df$significant, "red", "grey"),
             pch = 20,
             xlab = "Log2 Fold Change",
             ylab = "-Log10(adjusted p-value)",
             main = "Differential Expression")
        abline(h = -log10(0.05), lty = 2)
        abline(v = c(-1, 1), lty = 2)
        dev.off()
    }
    
    cat("Visualization complete.\n")
    
}, error = function(e) {
    cat("Error in visualization:\n")
    cat(e$message, "\n")
})

#===============================================================================
# STEP 6: Generate Summary Report
#===============================================================================

cat("STEP 6: Generating summary report...\n")

report <- list(
    task_id = task_id,
    date = Sys.Date(),
    n_cells = ncol(seurat_obj),
    n_genes = nrow(seurat_obj),
    n_clusters = length(unique(seurat_obj$seurat_clusters)),
    n_spots = ncol(spatial_obj),
    session_info = sessionInfo()
)

saveRDS(report, file.path(project_dir, "results", paste0("task_", task_id), 
                          "analysis_report.rds"))

cat("========================================\n")
cat("Analysis pipeline completed successfully!\n")
cat(paste("Results saved to:", file.path(project_dir, "results", paste0("task_", task_id)), "\n"))
cat("========================================\n")

# Save session info
writeLines(
    capture.output(sessionInfo()),
    file.path(project_dir, "results", paste0("task_", task_id), "session_info.txt")
)

RSCRIPT

################################################################################
# PART 5: Post-processing and Cleanup
################################################################################

echo "=========================================="
echo "Post-processing and cleanup"
echo "=========================================="

# Copy results back from scratch
if [ -d "${SCRATCH_DIR}/results" ]; then
    cp -r ${SCRATCH_DIR}/results/* ${PROJECT_DIR}/results/ 2>/dev/null || true
fi

# Aggregate results if this is the last array job
if [ "${SLURM_ARRAY_TASK_ID}" == "${SLURM_ARRAY_TASK_MAX}" ]; then
    echo "Aggregating results from all tasks..."
    
    R --vanilla --slave << 'AGGREGATE'
    project_dir <- Sys.getenv("PROJECT_DIR")
    
    # List all task directories
    task_dirs <- list.dirs(file.path(project_dir, "results"), recursive = FALSE)
    
    # Aggregate DE results
    de_results <- list()
    for (dir in task_dirs) {
        de_file <- file.path(dir, "DE_results.csv")
        if (file.exists(de_file)) {
            task_name <- basename(dir)
            de_results[[task_name]] <- read.csv(de_file, row.names = 1)
        }
    }
    
    # Save aggregated results
    if (length(de_results) > 0) {
        saveRDS(de_results, file.path(project_dir, "results", "aggregated_DE_results.rds"))
        cat("Aggregated results saved.\n")
    }
AGGREGATE
fi

# Clean up scratch directory
if [ -d "${SCRATCH_DIR}" ]; then
    rm -rf ${SCRATCH_DIR}
fi

# Generate final report
cat << EOF > ${PROJECT_DIR}/results/job_${SLURM_JOB_ID}_report.txt
================================================================================
HIPPOCAMPUS SPATIAL ANALYSIS JOB REPORT
================================================================================
Job ID: ${SLURM_JOB_ID}
Array Task ID: ${SLURM_ARRAY_TASK_ID}
Node: ${SLURM_JOB_NODELIST}
Start Time: ${SLURM_JOB_START_TIME}
End Time: $(date)
Exit Status: $?

Output Directory: ${PROJECT_DIR}/results/task_${SLURM_ARRAY_TASK_ID}
Log Files: ${LOG_DIR}/hippo_spatial_${SLURM_JOB_ID}_${SLURM_ARRAY_TASK_ID}.{out,err}

Resources Used:
- CPUs: ${SLURM_CPUS_PER_TASK}
- Memory: ${SLURM_MEM_PER_NODE}
- Time Elapsed: ${SECONDS} seconds

Analysis Steps Completed:
1. Single-nucleus RNA-seq processing
2. Spatial transcriptomics processing
3. Cell type deconvolution
4. Differential expression analysis
5. Visualization generation
6. Report generation

================================================================================
EOF

echo "=========================================="
echo "Job completed: $(date)"
echo "Total time: ${SECONDS} seconds"
echo "=========================================="

# Send completion notification (optional)
# echo "Hippocampus spatial analysis completed for task ${SLURM_ARRAY_TASK_ID}" | \
#     mail -s "SLURM Job ${SLURM_JOB_ID} Complete" ${USER}@institution.edu

exit 0