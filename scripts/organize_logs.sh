#!/usr/bin/env bash

# Script to organize logs into subfolders and keep only newest logs
# Usage: ./organize_logs.sh

LOGDIR="/data/users/afairman/assembly_annotation_course/logs"
echo "Organizing logs in: ${LOGDIR}"

# Create subdirectories for different analysis types
mkdir -p ${LOGDIR}/busco
mkdir -p ${LOGDIR}/quast
mkdir -p ${LOGDIR}/merqury
mkdir -p ${LOGDIR}/nucmer
mkdir -p ${LOGDIR}/mummerplot
mkdir -p ${LOGDIR}/assembly
mkdir -p ${LOGDIR}/other

echo "Created subdirectories for log organization"

# Function to move logs and keep only the newest
organize_logs() {
    local pattern="$1"
    local target_dir="$2"
    local description="$3"
    
    echo "Processing ${description} logs..."
    
    # Find all matching log files in main directory only
    local files=($(find ${LOGDIR} -maxdepth 1 -name "${pattern}" -type f 2>/dev/null | sort))
    
    if [ ${#files[@]} -eq 0 ]; then
        echo "  No ${description} logs found in main directory"
        return
    fi
    
    # Group by base name (without job ID)
    declare -A latest_files
    declare -A all_files
    
    for file in "${files[@]}"; do
        local basename=$(basename "$file")
        # Extract base name without job ID and extension
        local base_pattern=$(echo "$basename" | sed 's/_[0-9]*\.\(out\|err\)$//')
        
        # Get job ID for comparison
        local job_id=$(echo "$basename" | grep -o '_[0-9]*\.\(out\|err\)$' | grep -o '[0-9]*')
        
        # Store all files for this pattern
        if [[ -z "${all_files[$base_pattern]}" ]]; then
            all_files[$base_pattern]="$file"
        else
            all_files[$base_pattern]="${all_files[$base_pattern]} $file"
        fi
        
        # Keep track of latest file for each base pattern
        if [[ -z "${latest_files[$base_pattern]}" ]] || [[ "$job_id" -gt "$(echo "${latest_files[$base_pattern]}" | cut -d: -f1)" ]]; then
            latest_files[$base_pattern]="$job_id:$file"
        fi
    done
    
    # Move latest files and remove older ones
    for base_pattern in "${!latest_files[@]}"; do
        local latest_info="${latest_files[$base_pattern]}"
        local latest_file="${latest_info#*:}"
        local latest_job_id="${latest_info%%:*}"
        
        echo "  ${base_pattern}: keeping job ${latest_job_id}"
        mv "$latest_file" "${target_dir}/"
        
        # Remove older files with same base pattern
        for file in ${all_files[$base_pattern]}; do
            if [[ "$file" != "$latest_file" ]] && [[ -f "$file" ]]; then
                local job_id=$(echo "$(basename "$file")" | grep -o '_[0-9]*\.\(out\|err\)$' | grep -o '[0-9]*')
                echo "    Removing older job ${job_id}: $(basename "$file")"
                rm "$file"
            fi
        done
    done
}

# Organize logs by type
organize_logs "busco_*.out" "${LOGDIR}/busco" "BUSCO"
organize_logs "busco_*.err" "${LOGDIR}/busco" "BUSCO"

organize_logs "quast_*.out" "${LOGDIR}/quast" "QUAST"  
organize_logs "quast_*.err" "${LOGDIR}/quast" "QUAST"

organize_logs "meryl_*.out" "${LOGDIR}/merqury" "Meryl"
organize_logs "meryl_*.err" "${LOGDIR}/merqury" "Meryl"
organize_logs "merqury_*.out" "${LOGDIR}/merqury" "Merqury"
organize_logs "merqury_*.err" "${LOGDIR}/merqury" "Merqury"

organize_logs "nucmer_*.out" "${LOGDIR}/nucmer" "Nucmer"
organize_logs "nucmer_*.err" "${LOGDIR}/nucmer" "Nucmer"

organize_logs "mummerplot_*.out" "${LOGDIR}/mummerplot" "Mummerplot"
organize_logs "mummerplot_*.err" "${LOGDIR}/mummerplot" "Mummerplot"

organize_logs "lja_*.out" "${LOGDIR}/assembly" "LJA Assembly"
organize_logs "lja_*.err" "${LOGDIR}/assembly" "LJA Assembly"
organize_logs "flye_*.out" "${LOGDIR}/assembly" "Flye Assembly"
organize_logs "flye_*.err" "${LOGDIR}/assembly" "Flye Assembly"
organize_logs "hifiasm_*.out" "${LOGDIR}/assembly" "Hifiasm Assembly"
organize_logs "hifiasm_*.err" "${LOGDIR}/assembly" "Hifiasm Assembly"
organize_logs "trinity_*.out" "${LOGDIR}/assembly" "Trinity Assembly"
organize_logs "trinity_*.err" "${LOGDIR}/assembly" "Trinity Assembly"

# Move any remaining logs to 'other' category
echo "Moving remaining logs to 'other' category..."
for file in ${LOGDIR}/*.out ${LOGDIR}/*.err; do
    if [[ -f "$file" ]]; then
        echo "  Moving $(basename "$file") to other/"
        mv "$file" "${LOGDIR}/other/"
    fi
done

echo ""
echo "Log organization complete!"
echo "Summary of organized logs:"
echo "=========================="
for subdir in busco quast merqury nucmer mummerplot assembly other; do
    count=$(find "${LOGDIR}/${subdir}" -name "*.out" -o -name "*.err" 2>/dev/null | wc -l)
    echo "${subdir}: ${count} log files"
done

echo ""
echo "Directory structure:"
tree "${LOGDIR}" 2>/dev/null || find "${LOGDIR}" -type d | sed 's|[^/]*/|  |g; s|^  ||'