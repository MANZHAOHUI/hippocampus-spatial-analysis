# Complete Installation Steps for Duke HPC

This guide provides **step-by-step commands** to set up the Hippocampus Spatial Analysis Pipeline on Duke HPC (or any SLURM-based HPC).

## Prerequisites Checklist

Before starting, ensure you have:
- [ ] Access to Duke HPC via SSH
- [ ] GitHub account (https://github.com/MANZHAOHUI)
- [ ] Directory created: `/hpc/group/adrc/zm77/GITHUB`
- [ ] Sufficient storage quota (>100GB recommended)

## Step-by-Step Installation

### Step 1: Connect to HPC

```bash
# From your local terminal
ssh zm77@dcc-login.oit.duke.edu

# Or if using a different login node
ssh zm77@dcc-slogin-01.oit.duke.edu
```

### Step 2: Navigate to GitHub Directory

```bash
# Create directory if it doesn't exist
mkdir -p /hpc/group/adrc/zm77/GITHUB

# Navigate to the directory
cd /hpc/group/adrc/zm77/GITHUB

# Verify you're in the correct location
pwd
# Should output: /hpc/group/adrc/zm77/GITHUB
```

### Step 3: Clone the Repository

```bash
# Clone from GitHub
git clone https://github.com/MANZHAOHUI/hippocampus-spatial-analysis.git

# Navigate into the repository
cd hippocampus-spatial-analysis

# Verify the contents
ls -la
```

Expected output:
```
.git/
.gitignore
CHANGELOG.md
CONTRIBUTING.md
LICENSE
README.md
docs/
examples/
scripts/
```

### Step 4: Initial Setup

```bash
# Make sure you're in the repository root
pwd
# Should show: /hpc/group/adrc/zm77/GITHUB/hippocampus-spatial-analysis

# Run the master setup script
bash scripts/setup_hpc_pipeline.sh
```

This will create:
- `~/hippocampus_spatial_analysis/` directory structure
- All necessary subdirectories (data, results, figures, logs, etc.)

### Step 5: Configure Email Notifications

```bash
# Navigate to scripts directory
cd ~/hippocampus_spatial_analysis/scripts

# Edit submit_pipeline.sh to update your email
nano submit_pipeline.sh

# Find this line and change the email:
# EMAIL="zm77@duke.edu"

# Save and exit (Ctrl+X, then Y, then Enter)
```

### Step 6: Check Available Modules

```bash
# Check what R versions are available
module avail R

# Check GCC versions
module avail gcc

# Check Python versions
module avail python
```

### Step 7: Edit Module Names (If Needed)

If the available modules are different from defaults:

```bash
# Edit the pipeline script
nano slurm_hippocampus_pipeline.sh

# Find these lines (around line 47-55) and adjust versions:
# module load gcc/11.2.0
# module load R/4.3.0
# module load python/3.10

# Save and exit
```

Also edit `setup_environment.sh`:
```bash
nano setup_environment.sh

# Adjust modules at lines 103-107
```

### Step 8: Check Partition Names

```bash
# See available partitions
sinfo

# Common partition names on Duke HPC:
# - scavenger
# - common
# - gpu-common
# - scavenger-gpu
```

Edit partition if needed:
```bash
nano slurm_hippocampus_pipeline.sh

# Change line 8:
# #SBATCH --partition=gpu
# to your preferred partition
```

### Step 9: Install R Packages

```bash
# Make sure you're in the scripts directory
cd ~/hippocampus_spatial_analysis/scripts

# Submit the environment setup job
sbatch setup_environment.sh

# Note the job ID that's returned
# Submitted batch job 12345678
```

### Step 10: Monitor Installation

```bash
# Check job status
squeue -u $USER

# Or use the monitoring script
./monitor_jobs.sh

# Watch the output log
tail -f ../logs/setup_*.out

# To exit the tail command, press Ctrl+C
```

The installation typically takes 1-2 hours. Wait for the job to complete before proceeding.

### Step 11: Verify Installation

```bash
# Check if setup job completed
squeue -u $USER
# Should show no jobs or no setup_env job

# Check the output log for success message
tail -50 ../logs/setup_*.out

# Look for: "All packages installed successfully!"
```

### Step 12: Test the Pipeline

```bash
# Submit test job
sbatch test_pipeline.sh

# Monitor test job
watch -n 10 ./monitor_jobs.sh
# Press Ctrl+C to exit watch

# Check test results (after job completes)
./check_results.sh
```

### Step 13: Prepare Your Data

```bash
# Create a data directory
cd ~/hippocampus_spatial_analysis/data

# Option A: Copy your own data
cp /path/to/your/data/* .

# Option B: Download example data (see examples/DATA_GUIDE.md)
# Option C: Use test data (already done in test_pipeline.sh)

# Verify data files
ls -lh
```

### Step 14: Run the Full Pipeline

```bash
# Go to scripts directory
cd ~/hippocampus_spatial_analysis/scripts

# Submit with default parameters
./submit_pipeline.sh

# Or with custom parameters
./submit_pipeline.sh --samples 10 --concurrent 2 --memory 256GB --time 48:00:00

# Monitor progress
./monitor_jobs.sh

# Or continuous monitoring
watch -n 10 ./monitor_jobs.sh
```

## Verification Commands

After installation, verify everything is set up correctly:

```bash
# 1. Check directory structure
ls -la ~/hippocampus_spatial_analysis/
# Should show: data/ results/ figures/ logs/ scripts/ work/ R_libs/

# 2. Check scripts are executable
ls -la ~/hippocampus_spatial_analysis/scripts/*.sh
# Should show -rwxr-xr-x permissions

# 3. Check R packages installed
ls ~/hippocampus_spatial_analysis/R_libs/
# Should show package directories

# 4. Check GitHub repository
cd /hpc/group/adrc/zm77/GITHUB/hippocampus-spatial-analysis
git status
# Should show: On branch main, Your branch is up to date

# 5. Check you can submit jobs
squeue -u $USER
# Should work without errors
```

## Troubleshooting Common Issues

### Issue 1: Module Not Found

```bash
# Error: module not found
# Solution: Check available modules
module avail R
module avail gcc

# Update the module names in scripts accordingly
```

### Issue 2: Permission Denied

```bash
# Error: Permission denied
# Solution: Make scripts executable
cd ~/hippocampus_spatial_analysis/scripts
chmod +x *.sh
```

### Issue 3: Package Installation Fails

```bash
# Check error logs
tail -100 ~/hippocampus_spatial_analysis/logs/setup_*.err

# Try manual installation
./run_interactive.sh

# In R:
install.packages("failed_package_name")
```

### Issue 4: Git Clone Fails

```bash
# If SSH key not set up, use HTTPS
git clone https://github.com/MANZHAOHUI/hippocampus-spatial-analysis.git

# Or set up SSH key first
ssh-keygen -t ed25519 -C "zm77@duke.edu"
cat ~/.ssh/id_ed25519.pub
# Add this to GitHub: Settings > SSH keys
```

### Issue 5: No Space Left

```bash
# Check quota
quota -s

# Clean up if needed
rm -rf ~/hippocampus_spatial_analysis/work/*
rm -rf /scratch/$USER/hippo_*

# Or use cleanup script
cd ~/hippocampus_spatial_analysis/scripts
./cleanup_scratch.sh
```

## Quick Reference Card

Save this for later:

```bash
# Submit job
cd ~/hippocampus_spatial_analysis/scripts
./submit_pipeline.sh --samples 10 --concurrent 2

# Monitor
./monitor_jobs.sh

# Check results
./check_results.sh

# Cancel job
scancel <JOB_ID>

# View logs
tail -f ../logs/hippo_spatial_*.out

# Interactive R
./run_interactive.sh

# Clean up
./cleanup_scratch.sh
```

## Next Steps

After successful installation:

1. Read the [USAGE.md](docs/USAGE.md) guide for detailed usage instructions
2. Check [DATA_GUIDE.md](examples/DATA_GUIDE.md) for data preparation
3. Review [CONTRIBUTING.md](CONTRIBUTING.md) if you want to contribute
4. Report issues on GitHub: https://github.com/MANZHAOHUI/hippocampus-spatial-analysis/issues

## Getting Help

- Email: zm77@duke.edu
- Duke OIT Help: https://rc.duke.edu/
- GitHub Issues: https://github.com/MANZHAOHUI/hippocampus-spatial-analysis/issues
- SLURM Documentation: https://slurm.schedmd.com/

## Success Checklist

Installation is complete when you can check all these boxes:

- [ ] Repository cloned to `/hpc/group/adrc/zm77/GITHUB/hippocampus-spatial-analysis`
- [ ] Setup script created directory structure at `~/hippocampus_spatial_analysis`
- [ ] R packages installed successfully
- [ ] Test pipeline completed without errors
- [ ] Can submit and monitor jobs
- [ ] Can access results
- [ ] Email notifications working

Congratulations! Your pipeline is ready to use! 🎉
