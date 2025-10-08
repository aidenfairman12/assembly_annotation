#!/usr/bin/env bash

#SBATCH --time=20:00:00
#SBATCH --mem=64G
#SBATCH --cpus-per-task=16
#SBATCH --job-name=flye_assembly
#SBATCH --partition=pibu_el8
#SBATCH --output=/data/users/afairman/assembly_annotation_course/logs/flye_%j.out
#SBATCH --error=/data/users/afairman/assembly_annotation_course/logs/flye_%j.err

WORKDIR=/data/users/afairman/assembly_annotation_course

# Create output directories
mkdir -p ${WORKDIR}/flye_results
mkdir -p ${WORKDIR}/logs

# Check if output directory was created successfully
if [ ! -d "${WORKDIR}/flye_results" ]; then
    echo "Error: Could not create output directory"
    exit 1
fi

echo "Starting Flye assembly..."
echo "Output directory: ${WORKDIR}/flye_results"
echo "Input file: ${WORKDIR}/data/Co-4/ERR11437315.fastq.gz"

# Run Flye assembly
## genom size 134, via https://pmc.ncbi.nlm.nih.gov/articles/PMC9510872/
apptainer exec \
--bind $WORKDIR \
--bind /data/courses/assembly-annotation-course/raw_data \
/containers/apptainer/flye_2.9.5.sif \
flye \
--pacbio-raw ${WORKDIR}/data/Co-4/ERR11437315.fastq.gz \
--out-dir ${WORKDIR}/flye_results \
--threads 16 \
--genome-size 134m

echo "Flye assembly completed."
echo "Results available in: ${WORKDIR}/flye_results"
echo "Main assembly file: ${WORKDIR}/flye_results/assembly.fasta"