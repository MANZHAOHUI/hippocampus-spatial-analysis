#!/bin/bash
################################################################################
# Monitor Jobs Script - Real-time job monitoring dashboard
################################################################################

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

clear
echo "=================================================================================="
echo "                    HIPPOCAMPUS SPATIAL ANALYSIS JOB MONITOR"
echo "=================================================================================="
echo ""
echo "User: $USER"
echo "Date: $(date)"
echo ""

# Get user's jobs
USER_JOBS=$(squeue -u $USER --format="%i|%P|%j|%t|%M|%D|%C|%m" --noheader 2>/dev/null)

if [ -z "$USER_JOBS" ]; then
    echo "No jobs currently running or pending."
    echo ""
else
    echo "Current Jobs:"
    echo "------------------------------------------------------------------------------"
    printf "%-12s %-12s %-20s %-10s %-12s %-5s %-5s %-10s\n" \
           "JOB_ID" "PARTITION" "NAME" "STATE" "TIME" "NODES" "CPUS" "MEMORY"
    echo "------------------------------------------------------------------------------"
    
    total_running=0
    total_pending=0
    
    while IFS='|' read -r jobid partition name state time nodes cpus memory; do
        # Count jobs by state
        case $state in
            R|RUNNING) 
                color=$GREEN
                ((total_running++))
                ;;
            PD|PENDING) 
                color=$YELLOW
                ((total_pending++))
                ;;
            F|FAILED|CA|CANCELLED) 
                color=$RED
                ;;
            *) 
                color=$NC
                ;;
        esac
        
        printf "${color}%-12s %-12s %-20s %-10s %-12s %-5s %-5s %-10s${NC}\n" \
               "$jobid" "$partition" "${name:0:20}" "$state" "$time" "$nodes" "$cpus" "$memory"
    done <<< "$USER_JOBS"
    
    echo "------------------------------------------------------------------------------"
    echo ""
    echo "Summary:"
    echo "  Running: ${total_running}"
    echo "  Pending: ${total_pending}"
fi

echo ""
echo "------------------------------------------------------------------------------"

# Show array job details if any
ARRAY_JOBS=$(squeue -u $USER -r -h -o "%F" 2>/dev/null | sort -u)

if [ ! -z "$ARRAY_JOBS" ]; then
    echo ""
    echo "Array Job Details:"
    echo "------------------------------------------------------------------------------"
    
    for job in $ARRAY_JOBS; do
        array_info=$(squeue -u $USER -j $job --format="%A|%t" --noheader 2>/dev/null | \
                    awk -F'|' '{state[$2]++} END {for (s in state) print s":"state[s]}' | \
                    tr '\n' ' ')
        
        if [ ! -z "$array_info" ]; then
            echo "Job ${job}: ${array_info}"
        fi
    done
fi

echo ""
echo "------------------------------------------------------------------------------"
echo ""
echo "Recent Log Files:"
LOG_DIR="${HOME}/hippocampus_spatial_analysis/logs"
if [ -d "$LOG_DIR" ]; then
    echo "Latest output logs:"
    ls -lt ${LOG_DIR}/*.out 2>/dev/null | head -n 5 | awk '{print "  "$NF" ("$6" "$7" "$8")"}'
    echo ""
    echo "Latest error logs:"
    ls -lt ${LOG_DIR}/*.err 2>/dev/null | head -n 5 | awk '{print "  "$NF" ("$6" "$7" "$8")"}'
else
    echo "  No log directory found"
fi

echo ""
echo "=================================================================================="
echo "Commands:"
echo "  Watch continuously: watch -n 10 ./monitor_jobs.sh"
echo "  Cancel job: scancel <JOB_ID>"
echo "  Job details: scontrol show job <JOB_ID>"
echo "  Check results: ./check_results.sh"
echo "=================================================================================="
