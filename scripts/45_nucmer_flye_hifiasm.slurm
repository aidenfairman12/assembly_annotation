#!/usr/bin/env bash

#SBATCH --time=3:00:00
#SBATCH --mem=12G
#SBATCH --cpus-per-task=6
#SBATCH --job-name=nucmer_flye_hifiasm
#SBATCH --partition=pibu_el8
#SBATCH --output=/data/users/afairman/assembly_annotation_course/logs/nucmer_flye_hifiasm_%j.out
#SBATCH --error=/data/users/afairman/assembly_annotation_course/logs/nucmer_flye_hifiasm_%j.err

WORKDIR=/data/users/afairman/assembly_annotation_course

# Create output directories
mkdir -p ${WORKDIR}/nucmer_results/flye_vs_hifiasm
mkdir -p ${WORKDIR}/logs

echo "Starting nucmer alignment: Flye assembly vs Hifiasm assembly..."
echo "Working directory: ${WORKDIR}"
echo "Reference: ${WORKDIR}/flye_results/assembly.fasta"
echo "Query: ${WORKDIR}/hifiasm_results/ERR11437315.asm.bp.p_ctg.fa"
echo "Output: ${WORKDIR}/nucmer_results/flye_vs_hifiasm/"

# Check if assemblies exist
if [ ! -f "${WORKDIR}/flye_results/assembly.fasta" ]; then
    echo "Error: Flye assembly not found at ${WORKDIR}/flye_results/assembly.fasta"
    exit 1
fi

if [ ! -f "${WORKDIR}/hifiasm_results/ERR11437315.asm.bp.p_ctg.fa" ]; then
    echo "Error: Hifiasm assembly not found at ${WORKDIR}/hifiasm_results/ERR11437315.asm.bp.p_ctg.fa"
    exit 1
fi

# Change to output directory
cd ${WORKDIR}/nucmer_results/flye_vs_hifiasm

echo "Running nucmer alignment..."
echo "Command: nucmer --prefix flye_vs_hifiasm --breaklen 1000 --mincluster 1000 [flye] [hifiasm]"

# Run nucmer alignment (Flye as reference, Hifiasm as query)
apptainer exec \
--bind ${WORKDIR} \
/containers/apptainer/mummer4_gnuplot.sif \
nucmer \
--prefix flye_vs_hifiasm \
--breaklen 1000 \
--mincluster 1000 \
${WORKDIR}/flye_results/assembly.fasta \
${WORKDIR}/hifiasm_results/ERR11437315.asm.bp.p_ctg.fa

# Check if nucmer completed successfully
if [ -f "flye_vs_hifiasm.delta" ]; then
    echo "Nucmer alignment completed successfully!"
    echo "Delta file created: flye_vs_hifiasm.delta"
    echo "File size:"
    ls -lh flye_vs_hifiasm.delta
    echo ""
    echo "Delta file stats:"
    wc -l flye_vs_hifiasm.delta
else
    echo "Error: Nucmer alignment failed"
    echo "No delta file generated"
    ls -la
    exit 1
fi

echo "Nucmer alignment for Flye vs Hifiasm completed."
echo "Delta file location: ${WORKDIR}/nucmer_results/flye_vs_hifiasm/flye_vs_hifiasm.delta"