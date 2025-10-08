#!/usr/bin/env bash

#SBATCH --time=3:00:00
#SBATCH --mem=12G
#SBATCH --cpus-per-task=6
#SBATCH --job-name=nucmer_flye_lja
#SBATCH --partition=pibu_el8
#SBATCH --output=/data/users/afairman/assembly_annotation_course/logs/nucmer/nucmer_flye_lja_%j.out
#SBATCH --error=/data/users/afairman/assembly_annotation_course/logs/nucmer/nucmer_flye_lja_%j.err

WORKDIR=/data/users/afairman/assembly_annotation_course

# Create output directories
mkdir -p ${WORKDIR}/nucmer_results/flye_vs_lja
mkdir -p ${WORKDIR}/logs

echo "Starting nucmer alignment: Flye assembly vs LJA assembly..."
echo "Working directory: ${WORKDIR}"
echo "Reference: ${WORKDIR}/flye_results/assembly.fasta"
echo "Query: ${WORKDIR}/lja_results_v2/assembly/assembly.fasta"
echo "Output: ${WORKDIR}/nucmer_results/flye_vs_lja/"

# Check if assemblies exist
if [ ! -f "${WORKDIR}/flye_results/assembly.fasta" ]; then
    echo "Error: Flye assembly not found at ${WORKDIR}/flye_results/assembly.fasta"
    exit 1
fi

if [ ! -f "${WORKDIR}/lja_results_v2/assembly/assembly.fasta" ]; then
    echo "Error: LJA assembly not found at ${WORKDIR}/lja_results_v2/assembly/assembly.fasta"
    exit 1
fi

# Change to output directory
cd ${WORKDIR}/nucmer_results/flye_vs_lja

echo "Running nucmer alignment..."
echo "Command: nucmer --prefix flye_vs_lja --breaklen 1000 --mincluster 1000 [flye] [lja]"

# Run nucmer alignment (Flye as reference, LJA as query)
apptainer exec \
--bind ${WORKDIR},${WORKDIR}/lja_results_v2 \
/containers/apptainer/mummer4_gnuplot.sif \
nucmer \
--prefix flye_vs_lja \
--breaklen 1000 \
--mincluster 1000 \
${WORKDIR}/flye_results/assembly.fasta \
${WORKDIR}/lja_results_v2/assembly/assembly.fasta

# Check if nucmer completed successfully
if [ -f "flye_vs_lja.delta" ]; then
    echo "Nucmer alignment completed successfully!"
    echo "Delta file created: flye_vs_lja.delta"
    echo "File size:"
    ls -lh flye_vs_lja.delta
    echo ""
    echo "Delta file stats:"
    wc -l flye_vs_lja.delta
else
    echo "Error: Nucmer alignment failed"
    echo "No delta file generated"
    ls -la
    exit 1
fi

echo "Nucmer alignment for Flye vs LJA completed."
echo "Delta file location: ${WORKDIR}/nucmer_results/flye_vs_lja/flye_vs_lja.delta"