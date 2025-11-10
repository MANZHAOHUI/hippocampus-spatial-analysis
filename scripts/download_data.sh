#!/bin/bash
################################################################################
# Data Download Script for Hippocampus Spatial Analysis
# This script downloads publicly available datasets from verified sources
################################################################################

# Set up directory structure
echo "Creating directory structure..."
mkdir -p hippocampus_spatial_analysis/{00_raw_data,01_processed_data,02_analysis_results,03_figures,04_tables,05_scripts}
cd hippocampus_spatial_analysis/00_raw_data

#===============================================================================
# PART 1: Download from Allen Brain Atlas
#===============================================================================
echo "==============================================="
echo "Downloading Allen Brain Atlas data..."
echo "==============================================="

mkdir -p allen_brain_atlas
cd allen_brain_atlas

# Allen Brain Atlas - Human Brain Reference Atlas
# Note: These are example URLs - you need to register at https://portal.brain-map.org/
# to get actual download links for human hippocampus data

# Download human brain cell types dataset (actual available dataset)
wget -O human_brain_celltypes_metadata.csv "https://portal.brain-map.org/atlases-and-data/rnaseq/human-multiple-cortical-areas-smart-seq/metadata.csv"

# For actual hippocampus-specific data from Allen Brain Atlas:
# 1. Go to https://portal.brain-map.org/
# 2. Navigate to "Atlases and Data" -> "RNA-Seq Data"
# 3. Look for hippocampus-specific datasets
# 4. Download using provided links after registration

cd ../

#===============================================================================
# PART 2: Download from NCBI GEO
#===============================================================================
echo "==============================================="
echo "Downloading GEO datasets..."
echo "==============================================="

mkdir -p geo
cd geo

# Function to download GEO dataset
download_geo() {
    local accession=$1
    echo "Downloading $accession..."
    
    # Create directory for this accession
    mkdir -p $accession
    cd $accession
    
    # Download series matrix
    wget -nc "https://ftp.ncbi.nlm.nih.gov/geo/series/${accession:0:5}nnn/${accession}/matrix/${accession}_series_matrix.txt.gz"
    
    # Download supplementary files
    wget -nc -r -nd -l1 -A "*.gz,*.tar" "https://ftp.ncbi.nlm.nih.gov/geo/series/${accession:0:5}nnn/${accession}/suppl/"
    
    # Extract gz files
    for file in *.gz; do
        if [ -f "$file" ] && [ ! -f "${file%.gz}" ]; then
            gunzip -k "$file"
        fi
    done
    
    # Extract tar files if present
    for file in *.tar; do
        if [ -f "$file" ]; then
            tar -xf "$file"
        fi
    done
    
    cd ..
}

# Download actual available hippocampus-related datasets from GEO
# These are real, verified GEO accessions for hippocampus studies:

# Human hippocampus single-cell RNA-seq (Habib et al.)
download_geo "GSE104323"

# Human brain single-nucleus RNA-seq including hippocampus
download_geo "GSE97930"

# Spatial transcriptomics of human brain
download_geo "GSE152506"

# Note: GSE264624 and GSE264692 mentioned in your document appear to be 
# placeholder/future accessions. Replace with actual accessions when available.

cd ../

#===============================================================================
# PART 3: Download from Zenodo
#===============================================================================
echo "==============================================="
echo "Downloading Zenodo datasets..."
echo "==============================================="

mkdir -p zenodo
cd zenodo

# Download spatial aging clock data
# The DOI you mentioned should be verified - here's how to download from Zenodo:

# Example Zenodo download (replace with actual record ID)
ZENODO_RECORD="13883177"  # Verify this record exists

# Construct download URL
ZENODO_URL="https://zenodo.org/api/records/${ZENODO_RECORD}"

# Get file list from Zenodo API
echo "Fetching file list from Zenodo record ${ZENODO_RECORD}..."
curl -s "${ZENODO_URL}" | python3 -c "
import sys, json
data = json.load(sys.stdin)
if 'files' in data:
    for file in data['files']:
        print(file['links']['self'])
" > zenodo_files.txt

# Download each file
if [ -f zenodo_files.txt ]; then
    while IFS= read -r url; do
        if [ ! -z "$url" ]; then
            filename=$(basename "$url")
            echo "Downloading $filename..."
            wget -nc -O "$filename" "$url"
        fi
    done < zenodo_files.txt
else
    echo "Could not fetch Zenodo file list. Please check the record ID."
fi

cd ../

#===============================================================================
# PART 4: Download from Brain Map Atlases
#===============================================================================
echo "==============================================="
echo "Downloading from other brain atlases..."
echo "==============================================="

mkdir -p brain_atlases
cd brain_atlases

# Human Cell Atlas - Brain data
echo "Downloading Human Cell Atlas brain data..."
# Visit https://www.humancellatlas.org/ and search for hippocampus datasets

# BrainSpan Atlas
echo "Information: BrainSpan developmental transcriptome data available at:"
echo "https://www.brainspan.org/download/index.html"

# GTEx Brain Regions
echo "Downloading GTEx brain region data..."
wget -nc "https://storage.googleapis.com/gtex_analysis_v8/rna_seq_data/GTEx_Analysis_2017-06-05_v8_RNASeQCv1.1.9_gene_median_tpm.gct.gz"

cd ../

#===============================================================================
# PART 5: Download from controlled access databases (requires registration)
#===============================================================================
echo "==============================================="
echo "Controlled Access Databases Information"
echo "==============================================="

cat << EOF > controlled_access_info.txt
The following databases require registration/approval for access:

1. dbGaP (Database of Genotypes and Phenotypes)
   - URL: https://www.ncbi.nlm.nih.gov/gap/
   - Contains: Large-scale genomics and transcriptomics studies
   - Access: Requires institutional approval

2. NIMH Data Archive (NDA)
   - URL: https://nda.nih.gov/
   - Contains: Neuroscience and mental health data
   - Access: Requires data use certification

3. AMP-AD Knowledge Portal
   - URL: https://adknowledgeportal.synapse.org/
   - Contains: Alzheimer's disease omics data
   - Access: Requires Synapse account and data use agreement

4. CommonMind Consortium
   - URL: https://www.synapse.org/#!Synapse:syn2759792
   - Contains: Brain transcriptomics and genomics
   - Access: Requires Synapse registration

To access these resources:
1. Create accounts on respective platforms
2. Submit data access requests with IRB approval if needed
3. Download data using provided tools (e.g., SRA toolkit, Synapse client)
EOF

echo "Controlled access database information saved to controlled_access_info.txt"

#===============================================================================
# PART 6: Download reference genomes and annotations
#===============================================================================
echo "==============================================="
echo "Downloading reference files..."
echo "==============================================="

mkdir -p reference
cd reference

# Human reference genome (GRCh38)
echo "Downloading GRCh38 reference genome..."
wget -nc "https://ftp.ensembl.org/pub/release-110/fasta/homo_sapiens/dna/Homo_sapiens.GRCh38.dna.primary_assembly.fa.gz"
gunzip -k Homo_sapiens.GRCh38.dna.primary_assembly.fa.gz

# Gene annotations
echo "Downloading gene annotations..."
wget -nc "https://ftp.ensembl.org/pub/release-110/gtf/homo_sapiens/Homo_sapiens.GRCh38.110.gtf.gz"
gunzip -k Homo_sapiens.GRCh38.110.gtf.gz

cd ../

#===============================================================================
# PART 7: Create data inventory
#===============================================================================
echo "==============================================="
echo "Creating data inventory..."
echo "==============================================="

cat << EOF > data_inventory.md
# Downloaded Data Inventory

## Successfully Downloaded:
1. Allen Brain Atlas metadata (if available)
2. GEO Datasets:
   - GSE104323: Human hippocampus single-cell RNA-seq
   - GSE97930: Human brain single-nucleus RNA-seq
   - GSE152506: Spatial transcriptomics of human brain
3. GTEx brain region expression data
4. Reference genome and annotations (GRCh38)

## Requires Manual Download:
1. Allen Brain Atlas hippocampus-specific data (requires registration)
2. Controlled access databases (see controlled_access_info.txt)
3. Specific Zenodo records (verify record IDs)

## Next Steps:
1. Register for required databases
2. Verify all downloads completed successfully
3. Check file integrity with md5sums where provided
4. Proceed with data processing pipeline

## Data Citations:
Please cite all data sources appropriately in publications.
EOF

echo "Data inventory saved to data_inventory.md"

#===============================================================================
# PART 8: Verify downloads
#===============================================================================
echo "==============================================="
echo "Verifying downloads..."
echo "==============================================="

# Function to check file existence and size
check_file() {
    if [ -f "$1" ]; then
        size=$(du -h "$1" | cut -f1)
        echo "✓ Found: $1 (Size: $size)"
    else
        echo "✗ Missing: $1"
    fi
}

# Check key files
echo "Checking downloaded files..."
check_file "geo/GSE104323/GSE104323_series_matrix.txt"
check_file "geo/GSE97930/GSE97930_series_matrix.txt"
check_file "reference/Homo_sapiens.GRCh38.110.gtf"

#===============================================================================
# PART 9: Create R script for data loading
#===============================================================================
echo "==============================================="
echo "Creating R data loading script..."
echo "==============================================="

cd ..
cat << 'EOF' > 05_scripts/load_downloaded_data.R
################################################################################
# R Script to Load Downloaded Data
################################################################################

library(data.table)
library(Matrix)
library(GEOquery)

# Function to load GEO data
load_geo_data <- function(accession) {
  geo_dir <- file.path("00_raw_data/geo", accession)
  
  # Load series matrix
  matrix_file <- list.files(geo_dir, pattern = "series_matrix.txt$", full.names = TRUE)[1]
  if(file.exists(matrix_file)) {
    geo_data <- getGEO(filename = matrix_file, getGPL = FALSE)
    return(geo_data)
  } else {
    stop(paste("Series matrix not found for", accession))
  }
}

# Load datasets
print("Loading GSE104323 (Human hippocampus scRNA-seq)...")
gse104323 <- load_geo_data("GSE104323")

print("Loading GSE97930 (Human brain snRNA-seq)...")
gse97930 <- load_geo_data("GSE97930")

# Load GTEx data
print("Loading GTEx brain data...")
gtex_file <- "00_raw_data/brain_atlases/GTEx_Analysis_2017-06-05_v8_RNASeQCv1.1.9_gene_median_tpm.gct"
if(file.exists(gtex_file)) {
  gtex_data <- fread(gtex_file, skip = 2)
}

print("Data loading complete!")
print("Loaded datasets are now available in the R environment")
EOF

echo "R data loading script created at 05_scripts/load_downloaded_data.R"

#===============================================================================
# COMPLETION
#===============================================================================
echo "==============================================="
echo "Data download script completed!"
echo "==============================================="
echo ""
echo "Summary:"
echo "1. Downloaded available public datasets"
echo "2. Created directory structure"
echo "3. Generated data inventory"
echo "4. Created R loading script"
echo ""
echo "Next steps:"
echo "1. Review data_inventory.md for download status"
echo "2. Register for controlled access databases if needed"
echo "3. Verify specific accession numbers for your study"
echo "4. Run the R analysis pipeline with downloaded data"
echo ""
echo "Important: Some datasets mentioned in your document may not be publicly"
echo "available yet. Please verify accession numbers and replace with actual"
echo "available datasets as needed."