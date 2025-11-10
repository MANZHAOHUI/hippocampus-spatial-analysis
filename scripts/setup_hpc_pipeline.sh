#!/bin/bash
################################################################################
# Master Setup Script for Hippocampus Spatial Analysis HPC Pipeline
################################################################################

echo "=================================================================================="
echo "                  HPC PIPELINE SETUP FOR HIPPOCAMPUS SPATIAL ANALYSIS"
echo "=================================================================================="
echo ""
echo "This script will set up the complete analysis environment"
echo ""

# Get the directory where this script is located
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

# Create project structure
PROJECT_DIR="${HOME}/hippocampus_spatial_analysis"
echo "Creating project directory: $PROJECT_DIR"

# Create all necessary directories
mkdir -p ${PROJECT_DIR}/{data,results,figures,logs,scripts,work,R_libs}

echo "✓ Directory structure created"
echo ""

# Copy scripts if they exist in the current directory
if [ -f "${SCRIPT_DIR}/slurm_hippocampus_pipeline.sh" ]; then
    echo "Copying pipeline scripts..."
    cp ${SCRIPT_DIR}/*.sh ${PROJECT_DIR}/scripts/ 2>/dev/null
    cp ${SCRIPT_DIR}/*.R ${PROJECT_DIR}/scripts/ 2>/dev/null
    echo "✓ Scripts copied"
else
    echo "Note: Run this script from the scripts directory of the repository"
fi

# Make scripts executable
chmod +x ${PROJECT_DIR}/scripts/*.sh 2>/dev/null

echo ""
echo "=================================================================================="
echo "                              SETUP COMPLETE!"
echo "=================================================================================="
echo ""
echo "Project directory created at: $PROJECT_DIR"
echo ""
echo "Directory structure:"
echo "  ${PROJECT_DIR}/"
echo "  ├── data/              # Place your input data here"
echo "  ├── results/           # Analysis outputs will be stored here"
echo "  ├── figures/           # Generated figures"
echo "  ├── logs/              # Job logs and error files"
echo "  ├── scripts/           # All pipeline scripts"
echo "  ├── work/              # Temporary working directory"
echo "  └── R_libs/            # Local R package library"
echo ""
echo "=================================================================================="
echo "                              NEXT STEPS"
echo "=================================================================================="
echo ""
echo "1. Navigate to scripts directory:"
echo "   cd ${PROJECT_DIR}/scripts"
echo ""
echo "2. Install R packages (one-time, takes 1-2 hours):"
echo "   sbatch setup_environment.sh"
echo ""
echo "3. Wait for installation to complete:"
echo "   squeue -u \$USER"
echo ""
echo "4. Test the pipeline with small dataset:"
echo "   sbatch test_pipeline.sh"
echo ""
echo "5. Check test results:"
echo "   ./check_results.sh"
echo ""
echo "6. Configure your email and cluster settings:"
echo "   nano submit_pipeline.sh"
echo "   # Edit EMAIL and PARTITION variables"
echo ""
echo "7. Place your data in:"
echo "   ${PROJECT_DIR}/data/"
echo ""
echo "8. Submit the main analysis:"
echo "   ./submit_pipeline.sh --samples 10 --concurrent 2"
echo ""
echo "9. Monitor job progress:"
echo "   ./monitor_jobs.sh"
echo "   # Or for continuous monitoring:"
echo "   watch -n 10 ./monitor_jobs.sh"
echo ""
echo "=================================================================================="
echo "                              AVAILABLE COMMANDS"
echo "=================================================================================="
echo ""
echo "Setup and Configuration:"
echo "  sbatch setup_environment.sh  # Install R packages"
echo "  sbatch test_pipeline.sh      # Test with synthetic data"
echo ""
echo "Job Management:"
echo "  ./submit_pipeline.sh         # Submit analysis jobs"
echo "  ./monitor_jobs.sh            # Check job status"
echo "  scancel <JOB_ID>             # Cancel a job"
echo ""
echo "Results:"
echo "  ./check_results.sh           # Validate and summarize results"
echo ""
echo "Troubleshooting:"
echo "  tail logs/*.err              # View error logs"
echo "  scontrol show job <JOB_ID>   # Get job details"
echo ""
echo "For detailed help on any script:"
echo "  ./submit_pipeline.sh --help"
echo ""
echo "=================================================================================="
echo ""
echo "Questions or issues?"
echo "  Email: zm77@duke.edu"
echo "  GitHub: https://github.com/MANZHAOHUI/hippocampus-spatial-analysis"
echo ""
echo "=================================================================================="
