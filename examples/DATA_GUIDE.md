# Example Data

This directory contains example data and scripts for testing the pipeline.

## Quick Start with Example Data

### Option 1: Use Synthetic Data (Fastest)

The test pipeline (`test_pipeline.sh`) automatically generates synthetic data:

```bash
cd ~/hippocampus_spatial_analysis/scripts
sbatch test_pipeline.sh
```

### Option 2: Download Public Data

Download real hippocampus datasets from public repositories:

```bash
cd ~/hippocampus_spatial_analysis/data

# Download from GEO
wget -r -nd -np -A "*.gz" \
  "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE104nnn/GSE104323/suppl/"

# Extract files
gunzip *.gz
```

## Example Datasets

### Recommended Public Datasets

1. **GSE104323**: Human hippocampus single-cell RNA-seq
   - Source: NCBI GEO
   - Cells: ~14,000
   - Coverage: All hippocampal subregions

2. **GSE97930**: Human brain single-nucleus RNA-seq
   - Source: NCBI GEO
   - Includes hippocampus samples
   - Good for multi-region analysis

3. **GSE152506**: Spatial transcriptomics human brain
   - Source: NCBI GEO
   - Spatial data available
   - Published in Nature Neuroscience

### Allen Brain Atlas

Register and download from: https://portal.brain-map.org/
- High-quality reference data
- Multiple brain regions including hippocampus
- Well-annotated cell types

## Data Format Requirements

### 10x Genomics Format

```
data/
├── matrix.mtx.gz
├── barcodes.tsv.gz
├── features.tsv.gz
└── metadata.csv
```

### Seurat Object

```r
# If you have an existing Seurat object
seurat_obj <- readRDS("your_data.rds")
saveRDS(seurat_obj, "~/hippocampus_spatial_analysis/data/input_seurat.rds")
```

### AnnData (H5AD)

Convert to Seurat in R:
```r
library(Seurat)
library(SeuratDisk)

# Convert h5ad to Seurat
Convert("data.h5ad", dest = "h5seurat", overwrite = TRUE)
seurat_obj <- LoadH5Seurat("data.h5seurat")
```

## Example Metadata

Create `metadata.csv`:

```csv
sample_id,condition,age,sex,batch,region,diagnosis
S001,Control,45,M,B1,CA1,Normal
S002,Control,48,F,B1,CA3,Normal
S003,AD,72,M,B2,CA1,AD_Braak5
S004,AD,75,F,B2,CA3,AD_Braak6
S005,Control,50,F,B3,DG,Normal
S006,AD,68,M,B3,DG,AD_Braak4
```

## Testing with Example Data

### Minimal Test (5 minutes)

```bash
sbatch test_pipeline.sh
```

### Small Real Data Test (1 hour)

```bash
# Use 1,000 cells subset
./submit_pipeline.sh --samples 1 --memory 64GB --time 01:00:00
```

### Medium Test (4 hours)

```bash
# Use 10,000 cells
./submit_pipeline.sh --samples 5 --memory 128GB --time 04:00:00
```

## Download Scripts

### Download from GEO

```bash
#!/bin/bash
# download_geo_data.sh

ACCESSION="GSE104323"
OUTPUT_DIR="~/hippocampus_spatial_analysis/data"

mkdir -p $OUTPUT_DIR
cd $OUTPUT_DIR

# Download supplementary files
wget -r -nd -np -nH --cut-dirs=3 -A "*.gz,*.tar" \
  "https://ftp.ncbi.nlm.nih.gov/geo/series/${ACCESSION:0:5}nnn/${ACCESSION}/suppl/"

# Extract
for file in *.gz; do
    gunzip -k $file
done

echo "Download complete: $OUTPUT_DIR"
```

### Download from SRA

```bash
#!/bin/bash
# download_sra_data.sh

# Requires SRA Toolkit
module load sratoolkit

# Download and convert to FASTQ
prefetch SRR12345678
fastq-dump --split-files SRR12345678
```

## Data Preprocessing

If your data needs preprocessing:

```r
# preprocess_data.R
library(Seurat)

# Load raw data
counts <- Read10X(data.dir = "raw_data/")

# Create Seurat object with filtering
seurat_obj <- CreateSeuratObject(
    counts = counts,
    min.cells = 3,
    min.features = 200
)

# Save
saveRDS(seurat_obj, "data/preprocessed_seurat.rds")
```

## Troubleshooting Data Issues

### File Format Errors

```bash
# Check file integrity
gunzip -t data/*.gz

# Check file format
head data/barcodes.tsv
head data/features.tsv
```

### Memory Issues with Large Files

```bash
# Work with subset first
head -n 10000 large_file.csv > subset.csv
```

### Missing Metadata

Create minimal metadata:
```r
# In R
barcodes <- read.table("data/barcodes.tsv")
metadata <- data.frame(
    barcode = barcodes$V1,
    sample = "Sample1",
    batch = "Batch1"
)
write.csv(metadata, "data/metadata.csv", row.names = FALSE)
```

## Citations

If you use public data, please cite the original sources:

- GSE104323: Habib et al., Nature Methods (2017)
- GSE97930: Lake et al., Nature Biotechnology (2018)
- Allen Brain Atlas: © Allen Institute for Brain Science

## Questions?

For data-related questions:
- Email: zm77@duke.edu
- GitHub Issues: https://github.com/MANZHAOHUI/hippocampus-spatial-analysis/issues
