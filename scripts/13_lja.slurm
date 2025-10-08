#!/usr/bin/env bash

#SBATCH --time=96:00:00
#SBATCH --mem=256G
#SBATCH --cpus-per-task=16
#SBATCH --job-name=lja_assembly
#SBATCH --partition=pibu_el8
#SBATCH --output=/data/users/afairman/assembly_annotation_course/logs/lja_%j.out
#SBATCH --error=/data/users/afairman/assembly_annotation_course/logs/lja_%j.err

WORKDIR=/data/users/afairman/assembly_annotation_course

# Create new output directories with timestamp
mkdir -p ${WORKDIR}/lja_results_v2
mkdir -p ${WORKDIR}/logs

# Check if output directory was created successfully
if [ ! -d "${WORKDIR}/lja_results_v2" ]; then
    echo "Error: Could not create output directory"
    exit 1
fi

echo "Starting LJA assembly..."
echo "Output directory: ${WORKDIR}/lja_results_v2"
echo "Input file: ${WORKDIR}/data/Co-4/ERR11437315.fastq.gz"

# Check input file size and available memory
echo "Checking input file size..."
ls -lh ${WORKDIR}/data/Co-4/ERR11437315.fastq.gz

echo "Available memory:"
free -h

# Change to output directory as LJA creates files in current directory
cd ${WORKDIR}/lja_results_v2

# Run LJA assembly
apptainer exec \
--bind $WORKDIR \
--bind /data/courses/assembly-annotation-course/raw_data \
/containers/apptainer/lja-0.2.sif \
lja \
-o assembly \
--reads ${WORKDIR}/data/Co-4/ERR11437315.fastq.gz \
--threads 16

echo "LJA assembly completed."
echo "Results available in: ${WORKDIR}/lja_results_v2"

# Check for output files and provide summary
if [ -f "${WORKDIR}/lja_results_v2/assembly.fasta" ]; then
    echo "Main assembly file: ${WORKDIR}/lja_results_v2/assembly.fasta"
    echo "Assembly stats:"
    grep -c ">" ${WORKDIR}/lja_results_v2/assembly.fasta
elif [ -f "${WORKDIR}/lja_results_v2/assembly.fa" ]; then
    echo "Main assembly file: ${WORKDIR}/lja_results_v2/assembly.fa"
    echo "Assembly stats:"
    grep -c ">" ${WORKDIR}/lja_results_v2/assembly.fa
else
    echo "Looking for assembly output files..."
    ls -la ${WORKDIR}/lja_results_v2/
fi