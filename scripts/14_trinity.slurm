#!/usr/bin/env bash

#SBATCH --time=24:00:00
#SBATCH --mem=80G
#SBATCH --cpus-per-task=16
#SBATCH --job-name=trinity_assembly
#SBATCH --partition=pibu_el8
#SBATCH --output=/data/users/afairman/assembly_annotation_course/logs/trinity_%j.out
#SBATCH --error=/data/users/afairman/assembly_annotation_course/logs/trinity_%j.err

WORKDIR=/data/users/afairman/assembly_annotation_course

# Create output directories
mkdir -p ${WORKDIR}/trinity_results
mkdir -p ${WORKDIR}/logs

# Check if output directory was created successfully
if [ ! -d "${WORKDIR}/trinity_results" ]; then
    echo "Error: Could not create output directory"
    exit 1
fi

echo "Starting Trinity RNA-seq assembly..."
echo "Output directory: ${WORKDIR}/trinity_results"
echo "Input files: ${WORKDIR}/fastp_results/ERR754081_1_trimmed.fastq.gz"
echo "             ${WORKDIR}/fastp_results/ERR754081_2_trimmed.fastq.gz"

# Run Trinity assembly
apptainer exec \
--bind $WORKDIR \
--bind /data/courses/assembly-annotation-course/raw_data \
/containers/apptainer/trinity_2.15.2.sif \
Trinity \
--seqType fq \
--left ${WORKDIR}/fastp_results/ERR754081_1_trimmed.fastq.gz \
--right ${WORKDIR}/fastp_results/ERR754081_2_trimmed.fastq.gz \
--output ${WORKDIR}/trinity_results \
--CPU 16 \
--max_memory 80G

echo "Trinity assembly completed."
echo "Results available in: ${WORKDIR}/trinity_results"
echo "Main assembly file: ${WORKDIR}/trinity_results/Trinity.fasta"

# Display assembly statistics
if [ -f "${WORKDIR}/trinity_results/Trinity.fasta" ]; then
    echo ""
    echo "Assembly statistics:"
    apptainer exec \
    --bind $WORKDIR \
    /containers/apptainer/trinity_2.15.2.sif \
    ${TRINITY_HOME}/util/TrinityStats.pl ${WORKDIR}/trinity_results/Trinity.fasta
fi