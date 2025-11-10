# Quick Command Reference

## Essential Commands for Duke HPC

### Initial Setup (Run Once)

```bash
# 1. Connect to HPC
ssh zm77@dcc-login.oit.duke.edu

# 2. Copy repository files
cd /hpc/group/adrc/zm77/GITHUB
cp -r /home/claude/hippocampus-spatial-analysis .
cd hippocampus-spatial-analysis

# 3. Initialize Git
git init
git config --global user.name "Manzhaohui Zhao"
git config --global user.email "zm77@duke.edu"
git add .
git commit -m "Initial commit"

# 4. Create repo on GitHub.com, then:
git remote add origin https://github.com/MANZHAOHUI/hippocampus-spatial-analysis.git
git branch -M main
git push -u origin main

# 5. Run pipeline setup
bash scripts/setup_hpc_pipeline.sh
cd ~/hippocampus_spatial_analysis/scripts
sbatch setup_environment.sh
```

### Daily Usage

```bash
# Submit Analysis
cd ~/hippocampus_spatial_analysis/scripts
./submit_pipeline.sh --samples 10 --concurrent 2

# Monitor Jobs
./monitor_jobs.sh
# or continuous:
watch -n 10 ./monitor_jobs.sh

# Check Results
./check_results.sh

# Cancel Job
scancel <JOB_ID>

# View Logs
tail -f ../logs/hippo_spatial_*.out
tail -f ../logs/hippo_spatial_*.err
```

### Git Operations

```bash
# Check Status
git status

# Update Files
git add .
git commit -m "Your message"
git push

# Pull Changes
git pull origin main

# View History
git log --oneline
```

### SLURM Commands

```bash
# Check Queue
squeue -u $USER

# Job Details
scontrol show job <JOB_ID>

# Cancel Job
scancel <JOB_ID>

# Cancel All Jobs
scancel -u $USER

# Job Statistics
sstat -j <JOB_ID>

# Completed Job Info
sacct -j <JOB_ID>
```

### File Operations

```bash
# Check Quota
quota -s

# Disk Usage
du -sh ~/hippocampus_spatial_analysis/*

# Find Large Files
find . -type f -size +1G -exec ls -lh {} \;

# Clean Scratch
rm -rf /scratch/$USER/hippo_*
```

### Module Commands

```bash
# List Available
module avail

# Load Module
module load R/4.3.0

# List Loaded
module list

# Unload All
module purge
```

### R Commands

```bash
# Interactive Session
./run_interactive.sh

# In R:
.libPaths()  # Check library path
installed.packages()  # List packages
library(Seurat)  # Load package
```

### Data Operations

```bash
# Copy Data
cp /source/path/* ~/hippocampus_spatial_analysis/data/

# Download from GEO
cd ~/hippocampus_spatial_analysis/data
wget -r -nd -np -A "*.gz" "ftp://url"

# Extract
gunzip *.gz
tar -xzf file.tar.gz
```

### Results Access

```bash
# List Results
ls -lh ~/hippocampus_spatial_analysis/results/

# Copy Results Locally
scp zm77@dcc-login.oit.duke.edu:~/hippocampus_spatial_analysis/results/* .

# View in R
R
obj <- readRDS("~/hippocampus_spatial_analysis/results/task_1/seurat_object.rds")
```

### Troubleshooting

```bash
# Check Logs
tail -100 ../logs/hippo_spatial_*.err

# Test Pipeline
sbatch test_pipeline.sh

# Verify Installation
ls ~/hippocampus_spatial_analysis/R_libs/

# Check Disk Space
df -h $HOME
quota -s

# Clean Up
./cleanup_scratch.sh
rm -rf ~/hippocampus_spatial_analysis/work/*
```

### Useful Aliases (Add to ~/.bashrc)

```bash
# Add these to ~/.bashrc for convenience
alias hpcdata='cd ~/hippocampus_spatial_analysis/data'
alias hpcres='cd ~/hippocampus_spatial_analysis/results'
alias hpcscripts='cd ~/hippocampus_spatial_analysis/scripts'
alias hpclog='cd ~/hippocampus_spatial_analysis/logs'
alias myq='squeue -u $USER'
alias myjobs='watch -n 10 squeue -u $USER'
```

Then run: `source ~/.bashrc`

### Directory Structure Quick Reference

```
/hpc/group/adrc/zm77/GITHUB/hippocampus-spatial-analysis/  # Git repo
~/hippocampus_spatial_analysis/                            # Working directory
  ├── data/         # Input data
  ├── results/      # Analysis outputs
  ├── figures/      # Generated plots
  ├── logs/         # Job logs
  ├── scripts/      # Pipeline scripts
  ├── work/         # Temporary files
  └── R_libs/       # R packages
```

### Important Paths

```bash
# Repository
/hpc/group/adrc/zm77/GITHUB/hippocampus-spatial-analysis

# Working Directory
~/hippocampus_spatial_analysis

# Scripts
~/hippocampus_spatial_analysis/scripts

# Logs
~/hippocampus_spatial_analysis/logs

# Results
~/hippocampus_spatial_analysis/results
```

### Email for Help

```
zm77@duke.edu
```

### URLs

```
Repository: https://github.com/MANZHAOHUI/hippocampus-spatial-analysis
Duke HPC:   https://rc.duke.edu/
```

---

**Print this and keep it handy!**
