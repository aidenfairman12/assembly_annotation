#!/usr/bin/env bash

#SBATCH --time=4:00:00
#SBATCH --mem=16G
#SBATCH --cpus-per-task=8
#SBATCH --job-name=nucmer_lja_ref
#SBATCH --partition=pibu_el8
#SBATCH --output=/data/users/afairman/assembly_annotation_course/logs/nucmer/nucmer_lja_ref_%j.out
#SBATCH --error=/data/users/afairman/assembly_annotation_course/logs/nucmer/nucmer_lja_ref_%j.err

WORKDIR=/data/users/afairman/assembly_annotation_course

# Create output directories
mkdir -p ${WORKDIR}/nucmer_results/lja_vs_reference
mkdir -p ${WORKDIR}/logs

echo "Starting nucmer alignment: LJA assembly vs Reference genome..."
echo "Working directory: ${WORKDIR}"
echo "Reference: /data/courses/assembly-annotation-course/references/"
echo "Query: ${WORKDIR}/lja_results_v2/assembly/assembly.fasta"
echo "Output: ${WORKDIR}/nucmer_results/lja_vs_reference/"

# Check if assemblies exist
if [ ! -f "${WORKDIR}/lja_results_v2/assembly/assembly.fasta" ]; then
    echo "Error: LJA assembly not found at ${WORKDIR}/lja_results_v2/assembly/assembly.fasta"
    exit 1
fi

# Change to output directory
cd ${WORKDIR}/nucmer_results/lja_vs_reference

echo "Running nucmer alignment..."
echo "Command: nucmer --prefix lja_vs_ref --breaklen 1000 --mincluster 1000 [reference] [query]"

# Run nucmer alignment
apptainer exec \
--bind ${WORKDIR},${WORKDIR}/lja_results_v2 \
--bind /data/courses/assembly-annotation-course/references \
/containers/apptainer/mummer4_gnuplot.sif \
nucmer \
--prefix lja_vs_ref \
--breaklen 1000 \
--mincluster 1000 \
/data/courses/assembly-annotation-course/references/Arabidopsis_thaliana.TAIR10.dna.toplevel.fa \
${WORKDIR}/lja_results_v2/assembly/assembly.fasta

# Check if nucmer completed successfully
if [ -f "lja_vs_ref.delta" ]; then
    echo "Nucmer alignment completed successfully!"
    echo "Delta file created: lja_vs_ref.delta"
    echo "File size:"
    ls -lh lja_vs_ref.delta
    echo ""
    echo "Delta file stats:"
    wc -l lja_vs_ref.delta
else
    echo "Error: Nucmer alignment failed"
    echo "No delta file generated"
    ls -la
    exit 1
fi

echo "Nucmer alignment for LJA vs Reference completed."
echo "Delta file location: ${WORKDIR}/nucmer_results/lja_vs_reference/lja_vs_ref.delta"