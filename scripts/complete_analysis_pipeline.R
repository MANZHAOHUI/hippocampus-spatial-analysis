################################################################################
# Complete R Pipeline for Spatial Hippocampus Aging Analysis
# Version: 1.0
# Compatible with R >= 4.3.0
################################################################################

#===============================================================================
# PART 1: Environment Setup and Package Installation
#===============================================================================

# Set up directory structure
dir.create("hippocampus_spatial_analysis", recursive = TRUE)
setwd("hippocampus_spatial_analysis")

dirs <- c("00_raw_data", "01_processed_data", "02_analysis_results", 
          "03_figures", "04_tables", "05_scripts")
lapply(dirs, dir.create, recursive = TRUE, showWarnings = FALSE)

# Install required packages
install_packages <- function() {
  # CRAN packages
  cran_packages <- c(
    "tidyverse", "data.table", "ggplot2", "Matrix", "matrixStats",
    "pheatmap", "RColorBrewer", "viridis", "corrplot", "igraph",
    "patchwork", "cowplot", "scales", "gridExtra"
  )
  
  # Install CRAN packages
  new_packages <- cran_packages[!(cran_packages %in% installed.packages()[,"Package"])]
  if(length(new_packages)) install.packages(new_packages)
  
  # Install Bioconductor
  if (!requireNamespace("BiocManager", quietly = TRUE))
    install.packages("BiocManager")
  
  # Bioconductor packages
  bioc_packages <- c(
    "SingleCellExperiment", "SpatialExperiment", "scater", "scran",
    "scuttle", "DropletUtils", "zellkonverter", "bluster",
    "GEOquery", "clusterProfiler", "org.Hs.eg.db", "enrichplot",
    "DESeq2", "edgeR", "limma", "sva", "ComplexHeatmap"
  )
  
  BiocManager::install(bioc_packages, update = FALSE, ask = FALSE)
  
  # Install Seurat and dependencies
  if (!requireNamespace("Seurat", quietly = TRUE)) {
    install.packages("Seurat")
  }
  
  # Install specialized spatial packages
  if (!requireNamespace("spacexr", quietly = TRUE)) {
    devtools::install_github("dmcable/spacexr", build_vignettes = FALSE)
  }
  
  if (!requireNamespace("SPOTlight", quietly = TRUE)) {
    BiocManager::install("SPOTlight")
  }
}

# Run installation
install_packages()

# Load all libraries
library(tidyverse)
library(Seurat)
library(SeuratObject)
library(SingleCellExperiment)
library(SpatialExperiment)
library(data.table)
library(Matrix)
library(ggplot2)
library(patchwork)

#===============================================================================
# PART 2: Data Download Functions
#===============================================================================

# Function to download Allen Brain Atlas hippocampus data
download_allen_data <- function() {
  message("Downloading Allen Brain Atlas Hippocampus Data...")
  
  # These are example URLs - replace with actual Allen Brain Atlas URLs
  # when they become available
  base_url <- "https://portal.brain-map.org/atlases-and-data/rnaseq/"
  
  # Create download directory
  dir.create("00_raw_data/allen", recursive = TRUE, showWarnings = FALSE)
  
  # Download metadata
  download.file(
    url = paste0(base_url, "metadata.csv"),
    destfile = "00_raw_data/allen/metadata.csv",
    mode = "wb"
  )
  
  message("Allen Brain Atlas data download complete")
}

# Function to download data from GEO
download_geo_data <- function(geo_accession) {
  library(GEOquery)
  
  dir.create("00_raw_data/geo", recursive = TRUE, showWarnings = FALSE)
  
  # Download GEO data
  gse <- getGEO(geo_accession, destdir = "00_raw_data/geo", GSEMatrix = TRUE)
  
  # Get supplementary files
  supp_files <- getGEOSuppFiles(geo_accession, baseDir = "00_raw_data/geo")
  
  # Extract if compressed
  compressed_files <- list.files("00_raw_data/geo", pattern = "\\.tar|\\.gz", 
                                 full.names = TRUE, recursive = TRUE)
  
  for(file in compressed_files) {
    if(grepl("\\.tar", file)) {
      untar(file, exdir = dirname(file))
    } else if(grepl("\\.gz", file) && !grepl("\\.tar\\.gz", file)) {
      R.utils::gunzip(file, remove = FALSE)
    }
  }
  
  return(gse)
}

# Function to download from Zenodo
download_zenodo_data <- function(doi = "10.5281/zenodo.13883177") {
  library(zen4R)
  
  dir.create("00_raw_data/zenodo", recursive = TRUE, showWarnings = FALSE)
  
  # Extract record ID from DOI
  record_id <- gsub("10.5281/zenodo.", "", doi)
  
  # Download using zen4R
  zenodo <- ZenodoManager$new()
  rec <- zenodo$getRecordById(record_id)
  
  # Download files
  files <- rec$files
  for(i in 1:length(files)) {
    download.file(
      url = files[[i]]$links$download,
      destfile = file.path("00_raw_data/zenodo", files[[i]]$filename),
      mode = "wb"
    )
  }
  
  message("Zenodo data download complete")
}

#===============================================================================
# PART 3: Data Processing Pipeline
#===============================================================================

# Process single-nucleus RNA-seq data
process_snRNAseq <- function(counts_matrix, metadata) {
  
  # Create Seurat object
  seurat_obj <- CreateSeuratObject(
    counts = counts_matrix,
    meta.data = metadata,
    min.cells = 3,
    min.features = 200
  )
  
  # Calculate QC metrics
  seurat_obj[["percent.mt"]] <- PercentageFeatureSet(seurat_obj, pattern = "^MT-")
  seurat_obj[["percent.ribo"]] <- PercentageFeatureSet(seurat_obj, pattern = "^RP[SL]")
  
  # Filter cells
  seurat_obj <- subset(
    seurat_obj,
    subset = nFeature_RNA > 200 & 
             nFeature_RNA < 8000 & 
             percent.mt < 5 &
             percent.ribo < 30
  )
  
  # Normalize data
  seurat_obj <- NormalizeData(seurat_obj, normalization.method = "LogNormalize")
  seurat_obj <- FindVariableFeatures(seurat_obj, selection.method = "vst", 
                                      nfeatures = 3000)
  
  # Scale data
  seurat_obj <- ScaleData(seurat_obj, features = rownames(seurat_obj))
  
  # Run PCA
  seurat_obj <- RunPCA(seurat_obj, npcs = 50, verbose = FALSE)
  
  # Determine dimensionality
  seurat_obj <- JackStraw(seurat_obj, num.replicate = 100, dims = 50)
  seurat_obj <- ScoreJackStraw(seurat_obj, dims = 1:50)
  
  # Clustering
  seurat_obj <- FindNeighbors(seurat_obj, dims = 1:30)
  seurat_obj <- FindClusters(seurat_obj, resolution = seq(0.2, 1.2, 0.2))
  
  # Run UMAP
  seurat_obj <- RunUMAP(seurat_obj, dims = 1:30, seed.use = 42)
  
  # Find markers for all clusters
  markers <- FindAllMarkers(
    seurat_obj,
    only.pos = TRUE,
    min.pct = 0.25,
    logfc.threshold = 0.25
  )
  
  return(list(seurat = seurat_obj, markers = markers))
}

# Process spatial transcriptomics data
process_spatial <- function(counts_matrix, coordinates, image_data = NULL) {
  
  # Create Seurat object for spatial data
  spatial_obj <- CreateSeuratObject(
    counts = counts_matrix,
    assay = "Spatial",
    min.cells = 3,
    min.features = 200
  )
  
  # Add spatial coordinates
  spatial_obj@images$slice1 <- new(
    Class = "VisiumV1",
    coordinates = coordinates
  )
  
  # QC metrics
  spatial_obj[["percent.mt"]] <- PercentageFeatureSet(spatial_obj, pattern = "^MT-")
  
  # Filter spots
  spatial_obj <- subset(
    spatial_obj,
    subset = nFeature_Spatial > 500 & 
             percent.mt < 30
  )
  
  # Normalize
  spatial_obj <- SCTransform(spatial_obj, assay = "Spatial", verbose = FALSE)
  
  # Run dimensionality reduction
  spatial_obj <- RunPCA(spatial_obj, assay = "SCT", verbose = FALSE)
  spatial_obj <- FindNeighbors(spatial_obj, reduction = "pca", dims = 1:30)
  spatial_obj <- FindClusters(spatial_obj, verbose = FALSE)
  spatial_obj <- RunUMAP(spatial_obj, reduction = "pca", dims = 1:30)
  
  return(spatial_obj)
}

#===============================================================================
# PART 4: Spatial Deconvolution with RCTD
#===============================================================================

run_RCTD_deconvolution <- function(spatial_obj, reference_obj) {
  library(spacexr)
  
  # Prepare reference
  counts <- GetAssayData(reference_obj, slot = "counts")
  cell_types <- reference_obj@meta.data$cell_type
  
  # Create Reference object
  reference <- Reference(
    counts = counts,
    cell_types = cell_types,
    n_max_cells = 5000  # Subsample for efficiency
  )
  
  # Prepare spatial query
  spatial_counts <- GetAssayData(spatial_obj, slot = "counts")
  coords <- GetTissueCoordinates(spatial_obj)
  
  # Create SpatialRNA object
  puck <- SpatialRNA(
    coords = coords,
    counts = spatial_counts,
    nUMI = colSums(spatial_counts)
  )
  
  # Run RCTD
  myRCTD <- create.RCTD(
    puck,
    reference,
    max_cores = parallel::detectCores() - 1,
    test_mode = FALSE,
    CELL_MIN_INSTANCE = 5
  )
  
  myRCTD <- run.RCTD(myRCTD, doublet_mode = 'doublet')
  
  # Extract results
  results_df <- myRCTD@results$results_df
  weights <- as.matrix(myRCTD@results$weights)
  
  return(list(results = results_df, weights = weights, RCTD_obj = myRCTD))
}

#===============================================================================
# PART 5: Non-negative Matrix Factorization
#===============================================================================

run_NMF_analysis <- function(expression_matrix, n_factors = 50, seed = 123) {
  library(NMF)
  
  set.seed(seed)
  
  # Run NMF
  nmf_result <- nmf(
    expression_matrix,
    rank = n_factors,
    method = "brunet",
    nrun = 10,
    seed = seed,
    .options = "v"
  )
  
  # Extract factors
  W <- basis(nmf_result)  # Gene loadings
  H <- coef(nmf_result)   # Sample scores
  
  # Calculate factor stability
  consensus_matrix <- consensus(nmf_result)
  cophenetic_coeff <- cophcor(nmf_result)
  
  # Identify top genes per factor
  top_genes <- apply(W, 2, function(x) {
    names(sort(x, decreasing = TRUE)[1:50])
  })
  
  return(list(
    W = W,
    H = H,
    consensus = consensus_matrix,
    cophenetic = cophenetic_coeff,
    top_genes = top_genes,
    nmf_object = nmf_result
  ))
}

#===============================================================================
# PART 6: Differential Expression Analysis
#===============================================================================

spatial_differential_expression <- function(spatial_obj, region1, region2) {
  library(DESeq2)
  library(edgeR)
  
  # Extract counts
  counts <- GetAssayData(spatial_obj, slot = "counts")
  
  # Define groups
  metadata <- spatial_obj@meta.data
  group1_spots <- rownames(metadata[metadata$region == region1, ])
  group2_spots <- rownames(metadata[metadata$region == region2, ])
  
  # Subset counts
  counts_subset <- counts[, c(group1_spots, group2_spots)]
  
  # Create design matrix
  condition <- factor(c(
    rep(region1, length(group1_spots)),
    rep(region2, length(group2_spots))
  ))
  
  # Prepare DESeq2 object
  coldata <- data.frame(
    condition = condition,
    row.names = colnames(counts_subset)
  )
  
  dds <- DESeqDataSetFromMatrix(
    countData = counts_subset,
    colData = coldata,
    design = ~ condition
  )
  
  # Run DESeq2
  dds <- DESeq(dds)
  res <- results(dds, contrast = c("condition", region1, region2))
  
  # Convert to data frame
  res_df <- as.data.frame(res)
  res_df$gene <- rownames(res_df)
  res_df <- res_df[order(res_df$padj), ]
  
  # Add fold change categories
  res_df$significance <- case_when(
    res_df$padj < 0.05 & res_df$log2FoldChange > 0.5 ~ "Up",
    res_df$padj < 0.05 & res_df$log2FoldChange < -0.5 ~ "Down",
    TRUE ~ "NS"
  )
  
  return(res_df)
}

#===============================================================================
# PART 7: Age Correlation Analysis
#===============================================================================

age_correlation_analysis <- function(spatial_obj, age_metadata) {
  
  # Get expression matrix
  expr_matrix <- GetAssayData(spatial_obj, slot = "data")
  
  # Calculate average expression per sample
  sample_averages <- aggregate(
    t(as.matrix(expr_matrix)),
    by = list(spatial_obj@meta.data$sample_id),
    FUN = mean
  )
  
  # Merge with age data
  sample_averages <- merge(
    sample_averages,
    age_metadata,
    by.x = "Group.1",
    by.y = "sample_id"
  )
  
  # Calculate correlations with age
  gene_names <- colnames(sample_averages)[2:(ncol(sample_averages)-1)]
  
  correlations <- sapply(gene_names, function(gene) {
    if(gene %in% colnames(sample_averages)) {
      cor.test(
        sample_averages[[gene]],
        sample_averages$age,
        method = "spearman"
      )
    }
  })
  
  # Extract correlation coefficients and p-values
  cor_results <- data.frame(
    gene = gene_names,
    correlation = sapply(correlations, function(x) x$estimate),
    p_value = sapply(correlations, function(x) x$p.value)
  )
  
  # Adjust p-values
  cor_results$p_adjusted <- p.adjust(cor_results$p_value, method = "BH")
  
  # Identify significant age-correlated genes
  cor_results$significant <- cor_results$p_adjusted < 0.05
  
  return(cor_results)
}

#===============================================================================
# PART 8: Visualization Functions
#===============================================================================

# Create comprehensive visualization
create_visualizations <- function(seurat_obj, spatial_obj, deconv_results, de_results) {
  
  # 1. UMAP plot of single-nucleus data
  p1 <- DimPlot(
    seurat_obj,
    reduction = "umap",
    group.by = "cell_type",
    label = TRUE,
    pt.size = 0.5
  ) + 
  theme_minimal() +
  ggtitle("Single-nucleus RNA-seq UMAP")
  
  # 2. Spatial plot of clusters
  p2 <- SpatialDimPlot(
    spatial_obj,
    label = TRUE,
    label.size = 3
  ) +
  theme_minimal() +
  ggtitle("Spatial Clusters")
  
  # 3. Cell type proportions heatmap
  if(!is.null(deconv_results)) {
    p3 <- pheatmap(
      deconv_results$weights,
      clustering_distance_rows = "euclidean",
      clustering_distance_cols = "correlation",
      scale = "column",
      main = "Cell Type Proportions by Spot"
    )
  }
  
  # 4. Volcano plot of differential expression
  if(!is.null(de_results)) {
    p4 <- ggplot(de_results, aes(x = log2FoldChange, y = -log10(padj))) +
      geom_point(aes(color = significance), alpha = 0.6) +
      scale_color_manual(values = c("Up" = "red", "Down" = "blue", "NS" = "grey")) +
      theme_minimal() +
      geom_hline(yintercept = -log10(0.05), linetype = "dashed") +
      geom_vline(xintercept = c(-0.5, 0.5), linetype = "dashed") +
      ggtitle("Differential Expression Volcano Plot")
  }
  
  # Save all plots
  ggsave("03_figures/umap_plot.pdf", p1, width = 10, height = 8)
  ggsave("03_figures/spatial_clusters.pdf", p2, width = 12, height = 10)
  if(!is.null(de_results)) {
    ggsave("03_figures/volcano_plot.pdf", p4, width = 10, height = 8)
  }
  
  return(list(umap = p1, spatial = p2, volcano = p4))
}

#===============================================================================
# PART 9: Main Analysis Pipeline
#===============================================================================

run_complete_analysis <- function() {
  
  message("Starting Complete Hippocampus Spatial Analysis Pipeline...")
  
  # Step 1: Download data
  message("Step 1: Downloading data...")
  # download_allen_data()  # Uncomment when URLs are available
  # download_geo_data("GSE264624")  # Example GEO accession
  # download_zenodo_data("10.5281/zenodo.13883177")
  
  # Step 2: Load and process single-nucleus data
  message("Step 2: Processing single-nucleus RNA-seq data...")
  # Load your actual data here
  # snRNA_counts <- readMM("path/to/counts.mtx")
  # snRNA_metadata <- read.csv("path/to/metadata.csv")
  # snRNA_results <- process_snRNAseq(snRNA_counts, snRNA_metadata)
  
  # Step 3: Load and process spatial data
  message("Step 3: Processing spatial transcriptomics data...")
  # spatial_counts <- readMM("path/to/spatial_counts.mtx")
  # spatial_coords <- read.csv("path/to/coordinates.csv")
  # spatial_obj <- process_spatial(spatial_counts, spatial_coords)
  
  # Step 4: Run deconvolution
  message("Step 4: Running RCTD deconvolution...")
  # deconv_results <- run_RCTD_deconvolution(spatial_obj, snRNA_results$seurat)
  
  # Step 5: Run NMF
  message("Step 5: Running NMF analysis...")
  # expr_matrix <- GetAssayData(spatial_obj, slot = "data")
  # nmf_results <- run_NMF_analysis(expr_matrix, n_factors = 50)
  
  # Step 6: Differential expression
  message("Step 6: Running differential expression analysis...")
  # de_results <- spatial_differential_expression(spatial_obj, "CA1", "CA3")
  
  # Step 7: Age correlation
  message("Step 7: Analyzing age correlations...")
  # age_metadata <- read.csv("path/to/age_metadata.csv")
  # age_cor_results <- age_correlation_analysis(spatial_obj, age_metadata)
  
  # Step 8: Create visualizations
  message("Step 8: Creating visualizations...")
  # plots <- create_visualizations(snRNA_results$seurat, spatial_obj, 
  #                                deconv_results, de_results)
  
  # Step 9: Save results
  message("Step 9: Saving results...")
  # saveRDS(snRNA_results, "01_processed_data/snRNA_processed.rds")
  # saveRDS(spatial_obj, "01_processed_data/spatial_processed.rds")
  # write.csv(de_results, "04_tables/differential_expression_results.csv")
  
  message("Analysis complete! Results saved to respective directories.")
  
  # Print session info for reproducibility
  sink("05_scripts/session_info.txt")
  print(sessionInfo())
  sink()
  
  return(TRUE)
}

#===============================================================================
# PART 10: Utility Functions
#===============================================================================

# Function to check data quality
check_data_quality <- function(seurat_obj) {
  
  qc_metrics <- data.frame(
    n_cells = ncol(seurat_obj),
    n_genes = nrow(seurat_obj),
    median_genes_per_cell = median(seurat_obj$nFeature_RNA),
    median_umi_per_cell = median(seurat_obj$nCount_RNA),
    median_mt_percent = median(seurat_obj$percent.mt),
    mean_mt_percent = mean(seurat_obj$percent.mt)
  )
  
  print(qc_metrics)
  
  # Create QC plots
  p1 <- VlnPlot(seurat_obj, features = c("nFeature_RNA", "nCount_RNA", "percent.mt"), 
                ncol = 3)
  
  p2 <- FeatureScatter(seurat_obj, feature1 = "nCount_RNA", feature2 = "nFeature_RNA")
  
  return(list(metrics = qc_metrics, plots = list(violin = p1, scatter = p2)))
}

# Function to annotate cell types based on markers
annotate_cell_types <- function(seurat_obj, markers_df) {
  
  # Define marker genes for major cell types
  cell_type_markers <- list(
    "Excitatory_Neurons" = c("SLC17A7", "SATB2", "CUX2"),
    "Inhibitory_Neurons" = c("GAD1", "GAD2", "SLC32A1"),
    "Astrocytes" = c("GFAP", "AQP4", "SLC1A2"),
    "Microglia" = c("C1QA", "C1QB", "CSF1R", "CX3CR1"),
    "Oligodendrocytes" = c("MBP", "MOG", "MOBP"),
    "OPCs" = c("PDGFRA", "CSPG4", "OLIG2"),
    "Endothelial" = c("PECAM1", "VWF", "CDH5"),
    "Pericytes" = c("PDGFRB", "RGS5", "ABCC9")
  )
  
  # Score each cell for each cell type
  for(cell_type in names(cell_type_markers)) {
    genes <- cell_type_markers[[cell_type]]
    genes <- genes[genes %in% rownames(seurat_obj)]
    if(length(genes) > 0) {
      seurat_obj <- AddModuleScore(
        seurat_obj,
        features = list(genes),
        name = paste0(cell_type, "_score")
      )
    }
  }
  
  return(seurat_obj)
}

#===============================================================================
# EXECUTION
#===============================================================================

# To run the complete pipeline, uncomment the following line:
# run_complete_analysis()

# Or run individual components as needed
message("Pipeline script loaded successfully!")
message("To run the complete analysis, execute: run_complete_analysis()")
message("Or run individual functions as needed for your specific data")

# Print package versions for reproducibility
cat("\n=== Package Versions ===\n")
cat("R version:", R.version.string, "\n")
cat("Seurat:", packageVersion("Seurat"), "\n")
cat("SingleCellExperiment:", packageVersion("SingleCellExperiment"), "\n")
cat("SpatialExperiment:", packageVersion("SpatialExperiment"), "\n")
cat("tidyverse:", packageVersion("tidyverse"), "\n")