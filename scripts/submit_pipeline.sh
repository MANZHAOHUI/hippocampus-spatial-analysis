#!/bin/bash
################################################################################
# Submit Pipeline Script - Main job submission interface
################################################################################

# Configuration
PROJECT_NAME="hippocampus_spatial"
EMAIL="zm77@duke.edu"
PARTITION="gpu"
ACCOUNT=""

# Parse command line arguments
SAMPLES=10
CONCURRENT=2
MEMORY="256GB"
TIME="48:00:00"
CPUS=32

while [[ $# -gt 0 ]]; do
    case $1 in
        --samples) SAMPLES="$2"; shift; shift ;;
        --concurrent) CONCURRENT="$2"; shift; shift ;;
        --memory) MEMORY="$2"; shift; shift ;;
        --time) TIME="$2"; shift; shift ;;
        --cpus) CPUS="$2"; shift; shift ;;
        --email) EMAIL="$2"; shift; shift ;;
        --partition) PARTITION="$2"; shift; shift ;;
        --help) 
            echo "Usage: $0 [OPTIONS]"
            echo "Options:"
            echo "  --samples N      Number of samples to process (default: 10)"
            echo "  --concurrent N   Max concurrent jobs (default: 2)"
            echo "  --memory SIZE    Memory per job (default: 256GB)"
            echo "  --time HH:MM:SS  Max runtime (default: 48:00:00)"
            echo "  --cpus N         CPUs per job (default: 32)"
            echo "  --email EMAIL    Email for notifications"
            echo "  --partition NAME Cluster partition"
            exit 0
            ;;
        *) echo "Unknown option: $1"; exit 1 ;;
    esac
done

# Create logs directory
mkdir -p ../logs

# Submit the main pipeline job
echo "Submitting HPC job with following parameters:"
echo "  Samples: ${SAMPLES}"
echo "  Concurrent: ${CONCURRENT}"
echo "  Memory: ${MEMORY}"
echo "  Time: ${TIME}"
echo "  CPUs: ${CPUS}"
echo "  Partition: ${PARTITION}"
echo ""

# Modify the SLURM parameters in the main script and submit
sed -e "s|#SBATCH --array=.*|#SBATCH --array=1-${SAMPLES}%${CONCURRENT}|" \
    -e "s|#SBATCH --mem=.*|#SBATCH --mem=${MEMORY}|" \
    -e "s|#SBATCH --time=.*|#SBATCH --time=${TIME}|" \
    -e "s|#SBATCH --cpus-per-task=.*|#SBATCH --cpus-per-task=${CPUS}|" \
    -e "s|#SBATCH --partition=.*|#SBATCH --partition=${PARTITION}|" \
    -e "s|#SBATCH --mail-user=.*|#SBATCH --mail-user=${EMAIL}|" \
    slurm_hippocampus_pipeline.sh > temp_job_${USER}.sh

sbatch temp_job_${USER}.sh

# Clean up
rm temp_job_${USER}.sh
