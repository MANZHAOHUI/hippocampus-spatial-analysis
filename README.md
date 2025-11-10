# Hippocampus Spatial Transcriptomics Analysis Pipeline

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![HPC Compatible](https://img.shields.io/badge/HPC-SLURM-blue.svg)](https://slurm.schedmd.com/)
[![R Version](https://img.shields.io/badge/R-%E2%89%A5%204.3.0-blue.svg)](https://www.r-project.org/)

A comprehensive, production-ready pipeline for spatial transcriptomics analysis of hippocampus tissue, designed for high-performance computing (HPC) environments with SLURM job scheduling.

## 🧬 Project Overview

This pipeline integrates single-cell and spatial transcriptomics approaches to analyze hippocampal neurodegeneration, aging, and disease processes. It provides end-to-end analysis from raw data to publication-quality figures.

### Key Features

- **HPC-Optimized**: Full SLURM integration with array jobs and scratch management
- **Scalable**: Process 1-100+ samples in parallel
- **Comprehensive**: Single-cell + spatial transcriptomics + cell type deconvolution
- **Production-Ready**: Extensive error handling, logging, and monitoring
- **Reproducible**: Complete documentation and version-controlled workflows

## 📋 Table of Contents

- [Installation](#installation)
- [Quick Start](#quick-start)
- [Pipeline Architecture](#pipeline-architecture)
- [Usage Guide](#usage-guide)
- [Data Requirements](#data-requirements)
- [Output Structure](#output-structure)
- [Troubleshooting](#troubleshooting)
- [Citation](#citation)

## 🚀 Installation

### Prerequisites

- **System**: Linux HPC environment with SLURM scheduler
- **Software**: 
  - R ≥ 4.3.0
  - Python ≥ 3.10
  - GCC ≥ 11.2.0
  - HDF5 ≥ 1.12.0
- **Resources**: 
  - Minimum 64GB RAM per job
  - Recommended 256GB RAM for full analysis

### Quick Setup

```bash
cd /hpc/group/adrc/zm77/GITHUB
git clone https://github.com/MANZHAOHUI/hippocampus-spatial-analysis.git
cd hippocampus-spatial-analysis

# Run setup
bash scripts/setup_hpc_pipeline.sh

# Install R packages
cd scripts
sbatch setup_environment.sh

# Test pipeline
sbatch test_pipeline.sh
```

## ⚡ Quick Start

```bash
cd ~/hippocampus_spatial_analysis/scripts

# Submit analysis
./submit_pipeline.sh --samples 10 --concurrent 2

# Monitor progress
./monitor_jobs.sh
```

## 🏗️ Pipeline Architecture

### Workflow

```
Data → QC → Normalization → Integration → Cell Type Annotation → 
Spatial Deconvolution → Differential Expression → Visualization
```

### Main Components

1. **Data Processing**: QC, normalization, batch correction
2. **Single-Cell Analysis**: Clustering, cell type identification
3. **Spatial Analysis**: Spatial patterns, deconvolution
4. **Differential Expression**: Region and cell-type specific DE
5. **Visualization**: Publication-quality figures

## 📊 Data Requirements

### Input Formats

- 10x Genomics (MTX)
- Seurat objects (RDS)
- AnnData (H5AD)
- GEO datasets

### Directory Structure

```
data/
├── counts_matrix.mtx
├── barcodes.tsv
├── features.tsv
└── metadata.csv
```

## 📁 Output Structure

```
results/
├── task_1/
│   ├── seurat_object.rds
│   ├── DE_results.csv
│   └── analysis_report.rds
figures/
├── task_1/
│   ├── umap_clusters.pdf
│   └── volcano_plot.pdf
logs/
└── hippo_spatial_*.{out,err}
```

## 🔧 Troubleshooting

### Memory Issues
```bash
./submit_pipeline.sh --memory 512GB --partition highmem
```

### Module Errors
Edit module names in `slurm_hippocampus_pipeline.sh` to match your HPC.

## 📝 Citation

```bibtex
@software{hippocampus_spatial_2025,
  author = {Zhao, Manzhaohui},
  title = {Hippocampus Spatial Transcriptomics Analysis Pipeline},
  year = {2025},
  url = {https://github.com/MANZHAOHUI/hippocampus-spatial-analysis}
}
```

## 👥 Authors

**Manzhaohui Zhao** - Duke University School of Medicine  
Email: zm77@duke.edu  
GitHub: [@MANZHAOHUI](https://github.com/MANZHAOHUI)

## 📄 License

MIT License - see [LICENSE](LICENSE) file

## 🙏 Acknowledgments

- Dr. Ornit Chiba-Falek Lab
- Division of Translational Brain Sciences
- Duke Research Computing
