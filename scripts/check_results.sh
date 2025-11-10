#!/bin/bash
################################################################################
# Check Results Script - Validate and summarize analysis results
################################################################################

PROJECT_DIR="${HOME}/hippocampus_spatial_analysis"
RESULTS_DIR="${PROJECT_DIR}/results"
FIGURES_DIR="${PROJECT_DIR}/figures"

echo "=================================================================================="
echo "                        RESULTS VALIDATION AND SUMMARY"
echo "=================================================================================="
echo ""
echo "Project Directory: $PROJECT_DIR"
echo "Results Directory: $RESULTS_DIR"
echo ""

# Check if results directory exists
if [ ! -d "$RESULTS_DIR" ]; then
    echo "ERROR: Results directory not found!"
    echo "Have you run the analysis yet?"
    exit 1
fi

# Count task directories
TASK_DIRS=$(find $RESULTS_DIR -maxdepth 1 -type d -name "task_*" | wc -l)
echo "Task Directories Found: $TASK_DIRS"
echo ""

if [ $TASK_DIRS -eq 0 ]; then
    echo "No task results found yet."
    echo "Check if jobs are still running: ./monitor_jobs.sh"
    exit 0
fi

echo "------------------------------------------------------------------------------"
echo "Checking each task..."
echo "------------------------------------------------------------------------------"

# Check each task directory
for task_dir in $(find $RESULTS_DIR -maxdepth 1 -type d -name "task_*" | sort -V); do
    task_name=$(basename $task_dir)
    echo ""
    echo "Task: $task_name"
    echo "  Directory: $task_dir"
    
    # Expected files
    seurat_file="${task_dir}/seurat_object.rds"
    spatial_file="${task_dir}/spatial_deconvolved.rds"
    de_file="${task_dir}/DE_results.csv"
    report_file="${task_dir}/analysis_report.rds"
    session_file="${task_dir}/session_info.txt"
    
    # Check for key output files
    total_files=0
    missing_files=0
    
    if [ -f "$seurat_file" ]; then
        size=$(du -h "$seurat_file" | cut -f1)
        echo "  ✓ Seurat object: $size"
        ((total_files++))
    else
        echo "  ✗ Seurat object: MISSING"
        ((missing_files++))
    fi
    
    if [ -f "$spatial_file" ]; then
        size=$(du -h "$spatial_file" | cut -f1)
        echo "  ✓ Spatial object: $size"
        ((total_files++))
    else
        echo "  ✗ Spatial object: MISSING"
        ((missing_files++))
    fi
    
    if [ -f "$de_file" ]; then
        lines=$(wc -l < "$de_file")
        echo "  ✓ DE results: $lines lines"
        ((total_files++))
    else
        echo "  ✗ DE results: MISSING"
        ((missing_files++))
    fi
    
    if [ -f "$report_file" ]; then
        echo "  ✓ Analysis report: Found"
        ((total_files++))
    else
        echo "  ✗ Analysis report: MISSING"
        ((missing_files++))
    fi
    
    # Check figures directory
    fig_dir="${FIGURES_DIR}/${task_name}"
    if [ -d "$fig_dir" ]; then
        fig_count=$(find $fig_dir -name "*.pdf" -o -name "*.png" | wc -l)
        echo "  ✓ Figures: $fig_count files"
    else
        echo "  ✗ Figures: Directory not found"
    fi
    
    # Status summary
    if [ $missing_files -eq 0 ]; then
        echo "  Status: ✓ COMPLETE"
    else
        echo "  Status: ✗ INCOMPLETE ($missing_files missing files)"
    fi
done

echo ""
echo "------------------------------------------------------------------------------"
echo "Overall Summary"
echo "------------------------------------------------------------------------------"

# Count complete vs incomplete tasks
complete_tasks=0
for task_dir in $(find $RESULTS_DIR -maxdepth 1 -type d -name "task_*"); do
    if [ -f "${task_dir}/seurat_object.rds" ] && \
       [ -f "${task_dir}/DE_results.csv" ]; then
        ((complete_tasks++))
    fi
done

echo "Total Tasks: $TASK_DIRS"
echo "Complete Tasks: $complete_tasks"
echo "Incomplete Tasks: $((TASK_DIRS - complete_tasks))"

# Check aggregated results
if [ -f "${RESULTS_DIR}/aggregated_DE_results.rds" ]; then
    echo ""
    echo "✓ Aggregated results available"
fi

# Disk usage
echo ""
echo "Disk Usage:"
echo "  Results: $(du -sh $RESULTS_DIR 2>/dev/null | cut -f1)"
if [ -d "$FIGURES_DIR" ]; then
    echo "  Figures: $(du -sh $FIGURES_DIR 2>/dev/null | cut -f1)"
fi

echo ""
echo "=================================================================================="
echo "To view detailed results, load them in R:"
echo "  obj <- readRDS('$RESULTS_DIR/task_1/seurat_object.rds')"
echo "  de_results <- read.csv('$RESULTS_DIR/task_1/DE_results.csv')"
echo ""
echo "For interactive analysis: ./run_interactive.sh"
echo "=================================================================================="
