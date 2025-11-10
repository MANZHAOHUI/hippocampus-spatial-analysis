# Usage Guide

Complete guide for using the Hippocampus Spatial Analysis Pipeline.

## Table of Contents
- [Installation](#installation)
- [Configuration](#configuration)
- [Running the Pipeline](#running-the-pipeline)
- [Monitoring Jobs](#monitoring-jobs)
- [Working with Results](#working-with-results)
- [Troubleshooting](#troubleshooting)

## Installation

### First-Time Setup

```bash
# 1. Clone the repository
cd /hpc/group/adrc/zm77/GITHUB
git clone https://github.com/MANZHAOHUI/hippocampus-spatial-analysis.git
cd hippocampus-spatial-analysis

# 2. Run setup script
bash scripts/setup_hpc_pipeline.sh

# 3. Install R packages
cd ~/hippocampus_spatial_analysis/scripts
sbatch setup_environment.sh

# 4. Monitor installation
squeue -u $USER
# Wait for job to complete (~1-2 hours)

# 5. Test installation
sbatch test_pipeline.sh
```

## Configuration

### Email Notifications

Edit `scripts/submit_pipeline.sh`:
```bash
EMAIL="your.email@duke.edu"  # Change this
```

### Cluster-Specific Settings

Edit `scripts/slurm_hippocampus_pipeline.sh`:

```bash
# Adjust modules for your HPC
module load gcc/11.2.0    # Your GCC version
module load R/4.3.0       # Your R version
module load python/3.10   # Your Python version

# Adjust partition
#SBATCH --partition=gpu   # Your partition name

# Adjust scratch directory
SCRATCH_DIR="/scratch/${USER}/hippo_${SLURM_JOB_ID}"
```

### Resource Requirements

Default resources (adjust based on your data):
```bash
--cpus-per-task=32     # CPU cores
--mem=256GB            # Memory
--time=48:00:00        # Max runtime
```

## Running the Pipeline

### Basic Usage

```bash
cd ~/hippocampus_spatial_analysis/scripts

# Default: 10 samples, 2 concurrent
./submit_pipeline.sh

# Custom parameters
./submit_pipeline.sh --samples 20 --concurrent 4 --memory 512GB
```

### Parameter Options

```bash
./submit_pipeline.sh \
  --samples 20 \           # Number of samples
  --concurrent 4 \         # Concurrent jobs
  --memory 512GB \         # Memory per job
  --time 72:00:00 \        # Max runtime
  --cpus 32 \              # CPUs per job
  --partition highmem \    # Cluster partition
  --email your@email.edu   # Email for notifications
```

### Common Configurations

#### Small Dataset (Quick Test)
```bash
./submit_pipeline.sh --samples 2 --memory 64GB --time 02:00:00
```

#### Medium Dataset
```bash
./submit_pipeline.sh --samples 10 --concurrent 2 --memory 256GB
```

#### Large Dataset
```bash
./submit_pipeline.sh --samples 50 --concurrent 5 --memory 512GB --time 72:00:00
```

#### High-Memory Analysis
```bash
./submit_pipeline.sh --partition highmem --memory 1TB
```

## Monitoring Jobs

### Real-Time Monitoring

```bash
# Single check
./monitor_jobs.sh

# Continuous monitoring (updates every 10 seconds)
watch -n 10 ./monitor_jobs.sh
```

### Check Specific Job

```bash
# Detailed job information
scontrol show job <JOB_ID>

# Job statistics
sstat -j <JOB_ID>

# Check queue position
squeue -u $USER
```

### View Logs

```bash
# Latest output log
tail -f logs/hippo_spatial_*.out

# Latest error log
tail -f logs/hippo_spatial_*.err

# Specific task log
tail -f logs/hippo_spatial_12345_1.out
```

## Working with Results

### Check Results

```bash
# Validate all results
./check_results.sh

# This will show:
# - Completed tasks
# - Missing files
# - Disk usage
# - File sizes
```

### Access Results in R

```bash
# Start interactive R session
./run_interactive.sh
```

In R:
```r
# Load results
seurat_obj <- readRDS("~/hippocampus_spatial_analysis/results/task_1/seurat_object.rds")
spatial_obj <- readRDS("~/hippocampus_spatial_analysis/results/task_1/spatial_deconvolved.rds")
de_results <- read.csv("~/hippocampus_spatial_analysis/results/task_1/DE_results.csv")

# View summary
seurat_obj
summary(de_results)

# Create plots
DimPlot(seurat_obj, reduction = "umap", label = TRUE)
FeaturePlot(seurat_obj, features = c("Gene1", "Gene2"))
```

### Results Structure

```
results/
├── task_1/
│   ├── seurat_object.rds          # Processed single-cell object
│   ├── spatial_deconvolved.rds    # Spatial analysis results
│   ├── DE_results.csv             # Differential expression
│   ├── analysis_report.rds        # Summary report
│   └── session_info.txt           # R session information
├── task_2/
│   └── ...
└── aggregated_DE_results.rds      # Combined results

figures/
├── task_1/
│   ├── umap_clusters.pdf          # UMAP visualization
│   ├── qc_plots.pdf               # Quality control plots
│   ├── volcano_plot.pdf           # DE volcano plot
│   └── spatial_plots.pdf          # Spatial features
└── task_2/
    └── ...
```

## Data Preparation

### Input Data Format

Place your data in `~/hippocampus_spatial_analysis/data/`:

```
data/
├── counts_matrix.mtx        # Expression counts (Market Matrix format)
├── barcodes.tsv            # Cell/spot identifiers
├── features.tsv            # Gene names
├── metadata.csv            # Sample metadata
└── spatial/                # Optional: spatial coordinates
    ├── tissue_positions.csv
    └── spatial_image.png
```

### Metadata Format

`metadata.csv` should include:
```csv
sample_id,condition,age,sex,batch,region
Sample1,Control,45,M,Batch1,CA1
Sample2,AD,72,F,Batch1,CA3
Sample3,Control,50,F,Batch2,DG
```

### 10x Genomics Data

If you have 10x Genomics output:
```bash
# Your data is already in the correct format
# Just copy to data directory
cp -r /path/to/filtered_feature_bc_matrix/* ~/hippocampus_spatial_analysis/data/
```

## Troubleshooting

### Job Fails Immediately

```bash
# Check error log
tail -100 logs/hippo_spatial_*.err

# Common issues:
# 1. Module not found -> Edit module names
# 2. Out of memory -> Increase --memory
# 3. R package missing -> Rerun setup_environment.sh
```

### Out of Memory

```bash
# Increase memory
./submit_pipeline.sh --memory 512GB

# Or use high-memory partition
./submit_pipeline.sh --partition highmem --memory 1TB
```

### Job Pending for Long Time

```bash
# Check queue
squeue -u $USER

# Check partition availability
sinfo -p gpu

# Try different partition
./submit_pipeline.sh --partition short --time 04:00:00
```

### Package Installation Fails

```bash
# Interactive installation
./run_interactive.sh

# In R:
.libPaths(c("~/hippocampus_spatial_analysis/R_libs", .libPaths()))
install.packages("package_name")

# Or from Bioconductor:
BiocManager::install("package_name")
```

### Scratch Space Full

```bash
# Clean old job directories
./cleanup_scratch.sh

# Or manually:
rm -rf /scratch/$USER/hippo_*
```

### Results Missing

```bash
# Check if jobs completed
squeue -u $USER

# Check error logs
tail logs/hippo_spatial_*.err

# Validate results
./check_results.sh

# Resubmit specific task
sbatch --array=5 slurm_hippocampus_pipeline.sh
```

## Advanced Usage

### Running Specific Analysis Steps

You can run individual steps by editing the R code in `slurm_hippocampus_pipeline.sh`.

### Custom Analysis

Create custom R scripts in `scripts/` directory:

```r
# custom_analysis.R
library(Seurat)

# Load your results
obj <- readRDS("~/hippocampus_spatial_analysis/results/task_1/seurat_object.rds")

# Your custom analysis
# ...

# Save results
saveRDS(obj, "~/hippocampus_spatial_analysis/results/custom_output.rds")
```

Run custom script:
```bash
R --vanilla < scripts/custom_analysis.R
```

### Batch Processing Multiple Datasets

```bash
# Process different datasets sequentially
for dataset in dataset1 dataset2 dataset3; do
    # Update data directory
    ln -sf data/${dataset} ~/hippocampus_spatial_analysis/data/current
    
    # Submit job
    ./submit_pipeline.sh --samples 5
    
    # Wait for completion
    while squeue -u $USER | grep -q hippo_spatial; do
        sleep 60
    done
done
```

## Performance Tips

1. **Use scratch space**: Faster I/O than home directory
2. **Adjust concurrent jobs**: Balance speed vs queue congestion
3. **Profile memory usage**: Test with small data first
4. **Use array jobs**: More efficient than individual jobs
5. **Monitor resource usage**: Use `sstat` to check actual usage

## Getting Help

1. Check logs: `tail logs/*.err`
2. Run test pipeline: `sbatch test_pipeline.sh`
3. Email support: zm77@duke.edu
4. GitHub issues: [Report an issue](https://github.com/MANZHAOHUI/hippocampus-spatial-analysis/issues)

## Additional Resources

- [Seurat Documentation](https://satijalab.org/seurat/)
- [SLURM Documentation](https://slurm.schedmd.com/)
- [Duke HPC Documentation](https://rc.duke.edu/)
